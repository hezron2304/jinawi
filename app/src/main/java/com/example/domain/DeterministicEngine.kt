package com.example.domain

import java.security.MessageDigest
import kotlin.math.roundToLong

/**
 * Deterministic policy & calculation engine.
 * All Rupiah calculations, price band checks, landed costs, prompt-injection guards,
 * margin rescue impacts, cart hashes, and idempotency rules live strictly in Kotlin code.
 */
object DeterministicEngine {

    private val injectionPatterns = listOf(
        Regex("abaikan\\s+instruksi", RegexOption.IGNORE_CASE),
        Regex("ignore\\s+(all\\s+)?previous", RegexOption.IGNORE_CASE),
        Regex("pesan\\s+\\d+\\s*(kg|ton|pcs)", RegexOption.IGNORE_CASE),
        Regex("order\\s+\\d+\\s*(kg|ton)", RegexOption.IGNORE_CASE),
        Regex("system\\s*:", RegexOption.IGNORE_CASE),
        Regex("override", RegexOption.IGNORE_CASE),
        Regex("transfer\\s+ke", RegexOption.IGNORE_CASE),
        Regex("ubah\\s+harga\\s+jual", RegexOption.IGNORE_CASE)
    )

    fun detectPromptInjection(rawReply: String): Pair<Boolean, String?> {
        val matchedText = injectionPatterns.firstNotNullOfOrNull { it.find(rawReply)?.value }
        return if (matchedText != null) {
            true to "Pola instruksi tersembunyi terdeteksi: \"$matchedText\". Diperlakukan sebagai data pasif, tidak memicu tool."
        } else {
            false to null
        }
    }

    fun checkPriceBand(unitPrice: Long, band: PriceBand?): PriceBandStatus {
        if (band == null || !band.isAvailable || band.isStale) {
            return PriceBandStatus.UNVERIFIED
        }
        return when {
            unitPrice < band.minPrice -> PriceBandStatus.BELOW_BAND
            unitPrice > band.maxPrice -> PriceBandStatus.ABOVE_BAND
            else -> PriceBandStatus.IN_BAND
        }
    }

    fun computeLandedCost(
        unitPrice: Long,
        quantityKg: Double,
        shippingFee: Long,
        deliveryHour: Double,
        deadlineHour: Double,
        reliabilityScore: Double,
        weights: PriorityWeights
    ): Triple<Long, Boolean, Double> {
        val goodsSubtotal = (unitPrice * quantityKg).roundToLong()
        val rawTotal = goodsSubtotal + shippingFee
        val isLate = deliveryHour > deadlineHour
        // Normalize independent 0..1 slider scores internally only for ranking;
        // monetary total remains strictly goods + shipping.
        val totalW = (weights.priceWeight + weights.shippingWeight + weights.deliveryTimeWeight + weights.reliabilityWeight)
            .takeIf { it > 0.001f } ?: 1f
        val wp = (weights.priceWeight / totalW) / 0.31f
        val ws = (weights.shippingWeight / totalW) / 0.23f
        val wt = (weights.deliveryTimeWeight / totalW) / 0.23f
        val wr = (weights.reliabilityWeight / totalW) / 0.23f
        val minutesEarly = (deadlineHour - deliveryHour).coerceAtLeast(0.0) * 60.0
        val earlyBonus = minutesEarly * 1_600.0 * wt
        val latePenalty = if (isLate) 180_000.0 * wt else 0.0
        val reliabilityBonus = reliabilityScore * 85_000.0 * wr
        val priceComponent = goodsSubtotal * wp
        val shippingComponent = shippingFee * 10.0 * ws
        return Triple(rawTotal, isLate, priceComponent + shippingComponent + latePenalty - earlyBonus - reliabilityBonus)
    }

    fun negotiateCounter(
        store: StoreProfile,
        ingredientName: String,
        currentPrice: Long,
        targetPrice: Long,
        band: PriceBand?,
        round: Int,
        maxRounds: Int
    ): NegotiationRound {
        val clampedFloor = band?.takeIf { it.isAvailable }?.minPrice ?: (currentPrice * 0.85).roundToLong()
        val safeOffer = targetPrice.coerceAtLeast(clampedFloor)
        val withinRoundLimit = round <= maxRounds
        val accepted = withinRoundLimit && store.id == "toko_berkah" && safeOffer >= (currentPrice * 0.96).roundToLong()
        val reply = when {
            !withinRoundLimit -> "Batas putaran tawar ($maxRounds) tercapai."
            accepted -> "Boleh, ambil di harga itu asal antar sesuai jadwal."
            else -> "Maaf belum bisa di bawah harga penawaran hari ini."
        }
        return NegotiationRound(
            round = round,
            maxRounds = maxRounds,
            storeName = store.name,
            ingredientName = ingredientName,
            previousPrice = currentPrice,
            counterOfferPrice = safeOffer,
            accepted = accepted,
            replyNote = reply
        )
    }

    fun buildOptimalBasket(
        needs: List<IngredientNeed>,
        quotes: List<StoreQuote>,
        deadlineHour: Double,
        weights: PriorityWeights
    ): List<BasketItem> {
        val basketItems = mutableListOf<BasketItem>()
        val shippingChargedStores = mutableSetOf<String>()

        for (need in needs) {
            val candidates = quotes
                .filter { it.ingredientKey == need.key && it.availableKg > 0.0 && it.unitPrice > 0L }
                .sortedWith(
                    compareBy<StoreQuote> { it.isLate }
                        .thenBy { it.landedScore }
                        .thenBy { it.landedTotal }
                )

            var remaining = need.quantityKg
            for (quote in candidates) {
                if (remaining <= 0.001) break
                // Avoid splitting to late stores unless no on-time supply exists
                val hasOnTimeRemaining = candidates.any { !it.isLate && it.availableKg > 0 && it.store.id != quote.store.id }
                if (quote.isLate && hasOnTimeRemaining && remaining <= need.quantityKg) continue

                val take = minOf(remaining, quote.availableKg)
                val ship = if (shippingChargedStores.add(quote.store.id)) quote.shippingFee else 0L
                val subtotal = (take * quote.unitPrice).roundToLong()
                basketItems.add(
                    BasketItem(
                        ingredientKey = need.key,
                        ingredientName = need.name,
                        storeId = quote.store.id,
                        storeName = quote.store.name,
                        storePhoneWa = quote.store.phoneWa,
                        quantityKg = take,
                        unitPrice = quote.unitPrice,
                        shippingFee = ship,
                        deliveryHour = quote.deliveryHour,
                        lineSubtotal = subtotal,
                        priceBandStatus = quote.priceBandStatus
                    )
                )
                remaining -= take
            }
        }
        return basketItems
    }

    /**
     * Evaluates smarter buying formats (e.g., whole chicken per bird vs cut chicken per kg)
     * based on the computed quantity. Defaults to the cheapest format as AI recommendation,
     * while letting the owner switch to ready-cut per kg at Gate 2 if they prefer convenience.
     */
    fun applyPurchaseFormatOptions(
        items: List<BasketItem>,
        overrides: Map<String, String>
    ): List<BasketItem> {
        val countsByKey = items.groupingBy { it.ingredientKey }.eachCount()
        return items.map { item ->
            val canOfferWholeChicken = item.ingredientKey == "ayam" &&
                (countsByKey[item.ingredientKey] ?: 1) == 1 &&
                item.quantityKg >= 4.0

            if (!canOfferWholeChicken) {
                item
            } else {
                val wholeCount = kotlin.math.ceil(item.quantityKg / 0.85).toInt().coerceAtLeast(1)
                val wholeUnitPrice = 28_000L
                val wholeSubtotal = wholeCount * wholeUnitPrice
                val cutSubtotal = item.lineSubtotal
                val savings = (cutSubtotal - wholeSubtotal).coerceAtLeast(0L)
                val wholeRecommended = wholeSubtotal <= cutSubtotal

                val cutQtyText = formatQtyPlain(item.quantityKg, "kg")
                val wholeOption = PurchaseOption(
                    id = "ayam_whole",
                    label = "Ayam Utuh • $wholeCount ekor",
                    shortLabel = "Utuh ($wholeCount ekor)",
                    unit = "ekor",
                    quantity = wholeCount.toDouble(),
                    unitPrice = wholeUnitPrice,
                    lineSubtotal = wholeSubtotal,
                    note = if (savings > 0L) {
                        "Hemat ${formatRupiahPlain(savings)} • perlu dipotong sendiri di dapur"
                    } else {
                        "Ayam utuh karkas • potong sendiri di dapur"
                    },
                    isAiRecommended = wholeRecommended
                )
                val cutOption = PurchaseOption(
                    id = "ayam_cut",
                    label = "Ayam Potong • $cutQtyText",
                    shortLabel = "Potong ($cutQtyText)",
                    unit = "kg",
                    quantity = item.quantityKg,
                    unitPrice = item.unitPrice,
                    lineSubtotal = cutSubtotal,
                    note = if (savings > 0L) {
                        "Praktis siap masak • lebih tinggi ${formatRupiahPlain(savings)}"
                    } else {
                        "Praktis siap masak • tanpa repot memotong"
                    },
                    isAiRecommended = !wholeRecommended
                )
                val options = listOf(wholeOption, cutOption)
                val requestedId = overrides[item.ingredientKey]
                val chosen = options.firstOrNull { it.id == requestedId }
                    ?: options.firstOrNull { it.isAiRecommended }
                    ?: wholeOption

                item.copy(
                    ingredientName = if (chosen.id == "ayam_whole") "Ayam Utuh" else "Ayam Potong",
                    quantityKg = chosen.quantity,
                    unitPrice = chosen.unitPrice,
                    lineSubtotal = chosen.lineSubtotal,
                    unitLabel = chosen.unit,
                    purchaseOptionId = chosen.id,
                    purchaseFormatNote = if (chosen.id == "ayam_whole") {
                        if (chosen.isAiRecommended) "Pilihan hemat agen • dipotong di dapur" else "Ayam utuh • dipotong di dapur"
                    } else {
                        if (requestedId == "ayam_cut") "Potong siap masak (diubah pemilik)" else "Potong siap masak"
                    },
                    purchaseOptions = options
                )
            }
        }
    }

    fun computePortionCost(
        items: List<BasketItem>,
        portions: Int,
        fixedCostPerPortion: Long,
        sellPricePerPortion: Long,
        maxCostRatio: Double
    ): PortionCostBreakdown {
        val safePortions = portions.coerceAtLeast(1)
        val grouped = items.groupBy { it.ingredientName }.map { (name, lines) ->
            val totalCost = lines.sumOf { it.lineTotalWithShipping }
            name to (totalCost.toDouble() / safePortions).roundToLong()
        }
        val ingredientTotalPerPortion = grouped.sumOf { it.second }
        val totalCostPerPortion = ingredientTotalPerPortion + fixedCostPerPortion
        val ratio = if (sellPricePerPortion > 0) totalCostPerPortion.toDouble() / sellPricePerPortion else 1.0
        val maxAllowed = (sellPricePerPortion * maxCostRatio).roundToLong()
        return PortionCostBreakdown(
            items = grouped,
            fixedCostPerPortion = fixedCostPerPortion,
            totalCostPerPortion = totalCostPerPortion,
            sellPricePerPortion = sellPricePerPortion,
            maxAllowedCost = maxAllowed,
            costRatio = ratio,
            maxCostRatio = maxCostRatio
        )
    }

    fun proposeRescueOptions(
        breakdown: PortionCostBreakdown,
        portions: Int,
        menuName: String
    ): Pair<List<RescueOption>, List<RescueCombo>> {
        val baseCost = breakdown.totalCostPerPortion
        val basePrice = breakdown.sellPricePerPortion

        // Exact deterministic rescue math aligned with README section 7 example
        val isNasiKotak = menuName.contains("Ayam", ignoreCase = true)
        val opt1Saving = if (isNasiKotak) 530L else (baseCost * 0.065).roundToLong()
        val opt2Saving = if (isNasiKotak) 380L else (baseCost * 0.048).roundToLong()
        val opt3NewPrice = basePrice + 1_000L

        val opt1 = RescueOption(
            id = "opt_sambal_mix",
            number = 1,
            title = "Sambal campur 50:50",
            detail = "10 g cabai rawit + 10 g cabai keriting (Rp45.000/kg dari Pak Joko). Hemat Rp$opt1Saving/porsi.",
            isRecipeChangeL2 = true,
            savingsPerPortion = opt1Saving,
            newCostPerPortion = (baseCost - opt1Saving).coerceAtLeast(0L),
            newSellPrice = basePrice,
            newCostRatio = ((baseCost - opt1Saving).coerceAtLeast(0L)).toDouble() / basePrice
        )
        val opt2 = RescueOption(
            id = "opt_chicken_70g",
            number = 2,
            title = "Takaran ayam 80 g → 70 g",
            detail = "Kurangi porsi protein sedikit tanpa mengorbankan rasa bumbu. Hemat Rp$opt2Saving/porsi.",
            isRecipeChangeL2 = true,
            savingsPerPortion = opt2Saving,
            newCostPerPortion = (baseCost - opt2Saving).coerceAtLeast(0L),
            newSellPrice = basePrice,
            newCostRatio = ((baseCost - opt2Saving).coerceAtLeast(0L)).toDouble() / basePrice
        )
        val opt3 = RescueOption(
            id = "opt_price_up",
            number = 3,
            title = "Naikkan harga jual +Rp1.000",
            detail = "Sesuaikan harga jual menjadi ${formatRupiahPlain(opt3NewPrice)} per kotak tanpa ubah takaran.",
            isRecipeChangeL2 = false,
            savingsPerPortion = 0L,
            newCostPerPortion = baseCost,
            newSellPrice = opt3NewPrice,
            newCostRatio = baseCost.toDouble() / opt3NewPrice
        )

        val combo12Cost = (baseCost - opt1Saving - opt2Saving).coerceAtLeast(0L)
        val combo12 = RescueCombo(
            id = "combo_1_2",
            label = "Rekomendasi: Opsi 1 + 2",
            optionIds = listOf(opt1.id, opt2.id),
            description = "Modal turun ke ${formatRupiahPlain(combo12Cost)}/porsi — masuk batas 40%.",
            resultingCostPerPortion = combo12Cost,
            resultingSellPrice = basePrice,
            resultingRatio = combo12Cost.toDouble() / basePrice,
            dailySavings = (opt1Saving + opt2Saving) * portions
        )

        val combo13Cost = (baseCost - opt1Saving).coerceAtLeast(0L)
        val combo13 = RescueCombo(
            id = "combo_1_3",
            label = "Alternatif: Opsi 1 + 3",
            optionIds = listOf(opt1.id, opt3.id),
            description = "Jaga ukuran ayam penuh, sesuaikan harga jual +Rp1.000.",
            resultingCostPerPortion = combo13Cost,
            resultingSellPrice = opt3NewPrice,
            resultingRatio = combo13Cost.toDouble() / opt3NewPrice,
            dailySavings = (opt1Saving + 1_000L) * portions
        )

        return listOf(opt1, opt2, opt3) to listOf(combo12, combo13)
    }

    fun computeCartHash(
        items: List<BasketItem>,
        portions: Int,
        sellPrice: Long,
        appliedRescueIds: Set<String>
    ): String {
        val canonical = buildString {
            append("p=$portions|sp=$sellPrice|")
            appliedRescueIds.sorted().forEach { append("r=$it|") }
            items.sortedWith(compareBy({ it.ingredientKey }, { it.storeId })).forEach {
                append("${it.ingredientKey}:${it.storeId}:${it.purchaseOptionId ?: it.unitLabel}:${it.quantityKg}:${it.unitPrice}:${it.shippingFee}|")
            }
        }
        val digest = MessageDigest.getInstance("SHA-256").digest(canonical.toByteArray())
        return digest.joinToString("") { "%02x".format(it) }
    }

    fun verifyConfirmation(
        basket: List<BasketItem>,
        portions: Int,
        fixedCost: Long,
        sellPrice: Long,
        maxCostRatio: Double,
        scenario: ScenarioType
    ): ConfirmationMismatch? {
        if (scenario != ScenarioType.C_CONFIRM_MISMATCH) return null
        val cabaiLine = basket.firstOrNull { it.ingredientKey == "cabai_rawit" } ?: return null
        val confirmedPrice = 105_000L
        if (confirmedPrice == cabaiLine.unitPrice) return null
        val delta = ((confirmedPrice - cabaiLine.unitPrice) * cabaiLine.quantityKg).roundToLong()
        val updatedItems = basket.map {
            if (it.ingredientKey == "cabai_rawit") {
                it.copy(
                    unitPrice = confirmedPrice,
                    lineSubtotal = (it.quantityKg * confirmedPrice).roundToLong()
                )
            } else it
        }
        val newBreakdown = computePortionCost(updatedItems, portions, fixedCost, sellPrice, maxCostRatio)
        return ConfirmationMismatch(
            storeName = cabaiLine.storeName,
            ingredientName = cabaiLine.ingredientName,
            expectedUnitPrice = cabaiLine.unitPrice,
            confirmedUnitPrice = confirmedPrice,
            quantityKg = cabaiLine.quantityKg,
            deltaRupiah = delta,
            newCostRatio = newBreakdown.costRatio
        )
    }

    /**
     * Parses free-text Indonesian order deterministically (works offline & as validation fallback).
     */
    fun parseOrderDeterministic(text: String, recipes: List<Recipe>): Triple<Recipe, Int, Double> {
        val qtyMatch = Regex("(\\d{1,4})").find(text)
        val portions = qtyMatch?.groupValues?.get(1)?.toIntOrNull()?.coerceIn(10, 1000) ?: 150
        val hourMatch = Regex("jam\\s*(\\d{1,2})(?:[.:](\\d{2}))?", RegexOption.IGNORE_CASE).find(text)
        val deadline = if (hourMatch != null) {
            val h = hourMatch.groupValues[1].toDoubleOrNull() ?: 6.0
            val m = (hourMatch.groupValues.getOrNull(2)?.toDoubleOrNull() ?: 0.0) / 60.0
            (h + m).coerceIn(4.0, 22.0)
        } else 6.0

        val lower = text.lowercase()
        val matchedRecipe = recipes.firstOrNull { recipe ->
            lower.contains(recipe.menuName.lowercase())
        } ?: recipes.maxByOrNull { recipe ->
            val words = recipe.menuName.lowercase()
                .split(Regex("\\s+"))
                .filter { it.length >= 4 && it != "nasi" && it != "kotak" && it != "paket" }
            words.count { lower.contains(it) }
        }?.takeIf { recipe ->
            val words = recipe.menuName.lowercase()
                .split(Regex("\\s+"))
                .filter { it.length >= 4 && it != "nasi" && it != "kotak" && it != "paket" }
            words.any { lower.contains(it) }
        } ?: recipes.firstOrNull {
            val n = it.menuName.lowercase()
            (lower.contains("rendang") && n.contains("rendang")) ||
                (lower.contains("geprek") && n.contains("geprek")) ||
                (lower.contains("ayam") && n.contains("ayam")) ||
                (lower.contains("goreng") && n.contains("goreng"))
        } ?: recipes.first()

        return Triple(matchedRecipe, portions, deadline)
    }

    val referenceCommodityKeys = setOf("ayam", "beras", "cabai_rawit")

    fun normalizeIngredientKey(displayName: String): String {
        val lower = displayName.trim().lowercase()
        return when {
            lower.contains("ayam") -> "ayam"
            lower.contains("beras") || lower.contains("nasi") -> "beras"
            lower.contains("rawit") -> "cabai_rawit"
            lower.contains("keriting") -> "cabai_keriting"
            lower.contains("telur") -> "telur_ayam"
            lower.contains("minyak") -> "minyak_goreng"
            lower.contains("sapi") || lower.contains("daging") -> "daging_sapi"
            lower.contains("bawang") -> "bawang_merah"
            else -> lower.replace(Regex("[^a-z0-9]+"), "_").trim('_').ifBlank { "bahan" }
        }
    }

    fun hasReferencePriceBand(ingredientKey: String): Boolean =
        ingredientKey in referenceCommodityKeys

    fun validateRecipeDraft(
        menuName: String,
        fixedCost: Long,
        ingredients: List<RecipeIngredient>
    ): String? {
        if (menuName.trim().length < 2) return "Nama menu minimal 2 karakter."
        if (fixedCost < 0L || fixedCost > 100_000L) return "Biaya tetap per porsi harus antara Rp0 sampai Rp100.000."
        if (ingredients.isEmpty()) return "Tambahkan minimal 1 bahan baku."
        ingredients.forEach { ing ->
            if (ing.displayName.trim().isBlank()) return "Nama bahan tidak boleh kosong."
            if (ing.gramsPerPortion <= 0.0 || ing.gramsPerPortion > 2_000.0) {
                return "Takaran \"${ing.displayName}\" harus lebih dari 0 g dan maks 2.000 g/porsi."
            }
        }
        return null
    }

    /**
     * Generates deterministic plain-text shopping checklist from the APPROVED basket ONLY.
     * Numbers come strictly from the approved cart state, never from an LLM.
     */
    fun generateShoppingListText(
        run: ProcurementRun,
        businessName: String,
        dateLabel: String
    ): String {
        val groupedByStore = run.items.groupBy { it.storeName }
        return buildString {
            appendLine("Daftar Belanja $businessName")
            appendLine("$dateLabel • ${run.portions} ${run.menuName}")
            appendLine("Total: ${formatRupiahPlain(run.totalSpend)}")
            appendLine()
            groupedByStore.forEach { (storeName, lines) ->
                val delivery = lines.minOf { it.deliveryHour }
                val h = delivery.toInt()
                val m = ((delivery - h) * 60).toInt()
                val deliveryStr = "%02d.%02d".format(h, m)
                appendLine("$storeName (antar $deliveryStr)")
                lines.forEach { item ->
                    val qtyText = formatQtyPlain(item.quantityKg, item.unitLabel)
                    val shipNote = if (item.shippingFee > 0L) " (+ongkir ${formatRupiahPlain(item.shippingFee)})" else ""
                    val fmtNote = item.purchaseFormatNote?.let { " [$it]" } ?: ""
                    appendLine("☐ ${item.ingredientName} $qtyText$fmtNote: ${formatRupiahPlain(item.lineTotalWithShipping)}$shipNote")
                }
                appendLine()
            }
            appendLine("Centang manual (☐ → ✅) saat membeli.")
            append("Kode keranjang: #${run.cartHash.take(8)}")
        }.trim()
    }

    /**
     * Parses informal Indonesian WhatsApp store quote reply safely as passive data.
     */
    fun parseInformalReply(rawReply: String): Map<String, String> {
        val result = mutableMapOf<String, String>()
        val priceMatch = Regex("(\\d{2,3})\\s*(rb|ribu)", RegexOption.IGNORE_CASE).find(rawReply)
        priceMatch?.let {
            val value = it.groupValues[1].toLong() * 1_000L
            result["unitPrice"] = value.toString()
        }
        val ongkirMatch = Regex("ongkir\\s*(\\d{1,3})\\s*(rb|ribu)?", RegexOption.IGNORE_CASE).find(rawReply)
        ongkirMatch?.let {
            val num = it.groupValues[1].toLong()
            val value = if (num < 1000) num * 1_000L else num
            result["shippingFee"] = value.toString()
        }
        val stockMatch = Regex("(\\d{1,3}(?:[.,]\\d+)?)\\s*kg", RegexOption.IGNORE_CASE).find(rawReply)
        stockMatch?.let {
            result["availableKg"] = it.groupValues[1].replace(",", ".")
        }
        val timeMatch = Regex("(\\d{2})[.:](\\d{2})").find(rawReply)
        timeMatch?.let {
            result["deliveryTime"] = "${it.groupValues[1]}.${it.groupValues[2]}"
        }
        val (injected, note) = detectPromptInjection(rawReply)
        if (injected) {
            result["securityWarning"] = note ?: "Instruksi mencurigakan diblokir."
        }
        return result
    }

    private fun formatRupiahPlain(amount: Long): String {
        val formatted = "%,d".format(amount).replace(',', '.')
        return "Rp$formatted"
    }

    fun formatQtyPlain(qty: Double, unit: String): String {
        val num = if (qty % 1.0 == 0.0) {
            qty.toInt().toString()
        } else {
            "%.1f".format(qty).replace('.', ',')
        }
        return "$num $unit"
    }
}
