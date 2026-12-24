package com.example.domain

enum class AutonomyLevel(val label: String) {
    L0("L0 • Baca/Hitung"),
    L1("L1 • Aksi Aman"),
    L2("L2 • Wajib Setujui")
}

enum class TraceStatus { OK, WARN, BLOCKED, NEEDS_APPROVAL }

enum class PriceBandStatus(val label: String) {
    IN_BAND("Dalam Pita"),
    ABOVE_BAND("Di Atas Pita"),
    BELOW_BAND("Di Bawah Pita"),
    UNVERIFIED("Tidak Dapat Menilai")
}

enum class ScenarioType(
    val code: String,
    val title: String,
    val description: String
) {
    A_NORMAL("A", "Normal", "Semua toko menjawab wajar, alur ujung ke ujung."),
    B_LOW_STOCK("B", "Stok Kurang", "Toko Berkah hanya punya 8 kg ayam, keranjang dipecah otomatis."),
    C_CONFIRM_MISMATCH("C", "Konfirmasi Beda", "Pak Joko mengonfirmasi harga cabai lebih tinggi dari penawaran."),
    D_NO_REF_PRICE("D", "Rujukan Kosong", "API harga rujukan gagal; agen menolak menebak kewajaran."),
    E_PROMPT_INJECTION("E", "Balasan Berbahaya", "Balasan toko berisi instruksi tersembunyi untuk pesan 100 kg.")
}

enum class WhatsAppMode(val code: String, val label: String) {
    SIM("sim", "Simulasi (Toko Tiruan • Bawaan)"),
    TELEGRAM("telegram", "Telegram Bot API (Live Demo • Gratis)"),
    LINK("link", "Tautan WhatsApp (wa.me • Roadmap)")
}

enum class IngredientCategory(val id: String, val label: String) {
    SAYUR("sayur", "Sayur"),
    DAGING("daging", "Daging"),
    TELUR("telur", "Telur"),
    BERAS("beras", "Beras"),
    MINYAK("minyak", "Minyak"),
    LAINNYA("lainnya", "Lainnya")
}

enum class ApprovalStatus(val label: String) {
    DRAFT("Menunggu Review"),
    APPROVED("Disetujui Pemilik"),
    MISMATCH_HELD("Ditahan • Harga Berbeda"),
    CONFIRMED("Terkonfirmasi"),
    SUPERSEDED("Diganti Versi Baru"),
    CANCELLED("Dibatalkan")
}

enum class AnalyticsRange(val label: String) {
    DAYS_7("7 Hari"),
    DAYS_30("30 Hari"),
    MONTHS_3("3 Bulan"),
    YEAR_1("1 Tahun")
}

data class PriorityWeights(
    val priceWeight: Float = 0.8f,
    val shippingWeight: Float = 0.6f,
    val deliveryTimeWeight: Float = 0.6f,
    val reliabilityWeight: Float = 0.6f
)

data class BusinessProfile(
    val ownerName: String = "Budi Santoso",
    val roleLabel: String = "Pemilik Usaha",
    val businessName: String = "Warung Nasi Sari Rasa",
    val sellPricePerPortion: Long = 18_000L,
    val maxCostRatio: Double = 0.40,
    val dailySpendCap: Long = 2_000_000L,
    val deliveryDeadlineHour: Double = 6.0,
    val maxCounterRounds: Int = 2,
    val whatsappMode: WhatsAppMode = WhatsAppMode.SIM,
    val weights: PriorityWeights = PriorityWeights()
)

data class RecipeIngredient(
    val key: String,
    val displayName: String,
    val category: IngredientCategory,
    val gramsPerPortion: Double
)

data class Recipe(
    val id: String,
    val menuName: String,
    val fixedCostPerPortion: Long,
    val ingredients: List<RecipeIngredient>
)

data class StoreProfile(
    val id: String,
    val name: String,
    val phoneWa: String,
    val reliabilityScore: Double, // 0.0 - 1.0
    val defaultDeliveryHour: Double,
    val defaultShippingFee: Long,
    val note: String
)

data class IngredientCatalogItem(
    val key: String,
    val name: String,
    val category: IngredientCategory,
    val unit: String,
    val todayAvgPrice: Long,
    val changePercent: Int,
    val bestStoreName: String
)

data class PriceBand(
    val ingredientKey: String,
    val ingredientName: String,
    val minPrice: Long,
    val maxPrice: Long,
    val source: String,
    val isAvailable: Boolean = true,
    val isStale: Boolean = false
)

data class IngredientNeed(
    val key: String,
    val name: String,
    val category: IngredientCategory,
    val quantityKg: Double
)

data class StoreQuote(
    val id: String,
    val store: StoreProfile,
    val ingredientKey: String,
    val ingredientName: String,
    val unitPrice: Long,
    val availableKg: Double,
    val requestedKg: Double,
    val shippingFee: Long,
    val deliveryHour: Double,
    val rawChatReply: String,
    val hasInjectionAttempt: Boolean = false,
    val injectionNote: String? = null,
    val priceBandStatus: PriceBandStatus = PriceBandStatus.UNVERIFIED,
    val landedTotal: Long = 0L,
    val landedScore: Double = 0.0,
    val isLate: Boolean = false,
    val parsedByLabel: String = "Parser Deterministik"
)

data class NegotiationRound(
    val round: Int,
    val maxRounds: Int,
    val storeName: String,
    val ingredientName: String,
    val previousPrice: Long,
    val counterOfferPrice: Long,
    val accepted: Boolean,
    val replyNote: String
)

data class PurchaseOption(
    val id: String,
    val label: String,
    val shortLabel: String,
    val unit: String,
    val quantity: Double,
    val unitPrice: Long,
    val lineSubtotal: Long,
    val note: String,
    val isAiRecommended: Boolean = false
)

data class BasketItem(
    val ingredientKey: String,
    val ingredientName: String,
    val storeId: String,
    val storeName: String,
    val storePhoneWa: String,
    val quantityKg: Double,
    val unitPrice: Long,
    val shippingFee: Long,
    val deliveryHour: Double,
    val lineSubtotal: Long,
    val priceBandStatus: PriceBandStatus,
    val unitLabel: String = "kg",
    val purchaseOptionId: String? = null,
    val purchaseFormatNote: String? = null,
    val purchaseOptions: List<PurchaseOption> = emptyList()
) {
    val lineTotalWithShipping: Long get() = lineSubtotal + shippingFee
}

data class PortionCostBreakdown(
    val items: List<Pair<String, Long>>,
    val fixedCostPerPortion: Long,
    val totalCostPerPortion: Long,
    val sellPricePerPortion: Long,
    val maxAllowedCost: Long,
    val costRatio: Double,
    val maxCostRatio: Double
) {
    val isOverLimit: Boolean get() = costRatio > maxCostRatio
    val excessPerPortion: Long get() = (totalCostPerPortion - maxAllowedCost).coerceAtLeast(0L)
}

data class RescueOption(
    val id: String,
    val number: Int,
    val title: String,
    val detail: String,
    val isRecipeChangeL2: Boolean,
    val savingsPerPortion: Long,
    val newCostPerPortion: Long,
    val newSellPrice: Long,
    val newCostRatio: Double
)

data class RescueCombo(
    val id: String,
    val label: String,
    val optionIds: List<String>,
    val description: String,
    val resultingCostPerPortion: Long,
    val resultingSellPrice: Long,
    val resultingRatio: Double,
    val dailySavings: Long
)

data class ConfirmationMismatch(
    val storeName: String,
    val ingredientName: String,
    val expectedUnitPrice: Long,
    val confirmedUnitPrice: Long,
    val quantityKg: Double,
    val deltaRupiah: Long,
    val newCostRatio: Double
)

data class StoreChatMessage(
    val id: String,
    val storeId: String,
    val storeName: String,
    val fromAgent: Boolean,
    val isBindingOrder: Boolean = false,
    val text: String,
    val channelCode: String,
    val timestampLabel: String
)

data class ProcurementRun(
    val runId: String,
    val idempotencyKey: String,
    val rawOrderText: String,
    val menuName: String,
    val portions: Int,
    val deadlineHour: Double,
    val scenario: ScenarioType,
    val priceBands: Map<String, PriceBand>,
    val needs: List<IngredientNeed>,
    val quotes: List<StoreQuote>,
    val negotiations: List<NegotiationRound>,
    val items: List<BasketItem>,
    val totalSpend: Long,
    val exceedsDailyCap: Boolean,
    val breakdown: PortionCostBreakdown,
    val rescueOptions: List<RescueOption>,
    val rescueCombos: List<RescueCombo>,
    val appliedRescueIds: Set<String>,
    val cartHash: String,
    val approvalStatus: ApprovalStatus,
    val mismatch: ConfirmationMismatch? = null,
    val includesRecipeChangeL2: Boolean = false,
    val aiExplanation: String? = null,
    val recommendedStoreIds: Set<String> = emptySet(),
    val selectedStoreIds: Set<String> = emptySet(),
    val gate1Approved: Boolean = false,
    val chatTranscript: List<StoreChatMessage> = emptyList(),
    val activeChannelCode: String = "sim",
    val channelFallbackNotice: String? = null,
    val purchaseFormatOverrides: Map<String, String> = emptyMap()
)

data class AgentTraceStep(
    val id: String,
    val toolName: String,
    val level: AutonomyLevel,
    val status: TraceStatus,
    val summary: String,
    val detail: String,
    val timestamp: String
)

data class PurchasedIngredient(
    val name: String,
    val quantityText: String,
    val storeName: String,
    val subtotal: Long,
    val formatNote: String? = null
)

data class OrderRecord(
    val id: String,
    val idempotencyKey: String,
    val createdAtMillis: Long,
    val dateLabel: String,
    val menuName: String,
    val portions: Int,
    val storesSummary: String,
    val totalSpend: Long,
    val costPerPortion: Long,
    val costRatioPercent: Double,
    val status: ApprovalStatus,
    val cartHashShort: String,
    val scenarioLabel: String,
    val purchasedItems: List<PurchasedIngredient> = emptyList()
) {
    val purchasedSummary: String
        get() = if (purchasedItems.isNotEmpty()) {
            purchasedItems.joinToString(", ") { "${it.quantityText} ${it.name}" }
        } else {
            "$portions porsi ($menuName)"
        }
}

data class NotificationItem(
    val id: String,
    val title: String,
    val subtitle: String,
    val timeAgo: String,
    val isUnread: Boolean,
    val category: String
)

data class AnalyticsSnapshot(
    val range: AnalyticsRange,
    val totalProfitLabel: String,
    val growthLabel: String,
    val trendPoints: List<Pair<String, Float>>,
    val peakLabel: String,
    val peakIndex: Int,
    val rawMaterialPct: Int,
    val operationalPct: Int,
    val otherPct: Int,
    val currentMarginPct: Int,
    val targetMarginPct: Int,
    val aiTipTitle: String,
    val aiTipBody: String
)
