package com.example.ui

import android.app.Application
import android.net.Uri
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.AiProcurementService
import com.example.data.AiResult
import com.example.data.ChannelSendResult
import com.example.data.JinawiDatabase
import com.example.data.JinawiPreferences
import com.example.data.MockStoreSimulator
import com.example.data.OrderRepository
import com.example.data.RecipeRepository
import com.example.data.TelegramChannelAdapter
import com.example.domain.AgentTraceStep
import com.example.domain.AnalyticsRange
import com.example.domain.AnalyticsSnapshot
import com.example.domain.ApprovalStatus
import com.example.domain.AutonomyLevel
import com.example.domain.BasketItem
import com.example.domain.BusinessProfile
import com.example.domain.DeterministicEngine
import com.example.domain.IngredientCategory
import com.example.domain.IngredientCatalogItem
import com.example.domain.IngredientNeed
import com.example.domain.NotificationItem
import com.example.domain.OrderRecord
import com.example.domain.PriorityWeights
import com.example.domain.ProcurementRun
import com.example.domain.PurchasedIngredient
import com.example.domain.Recipe
import com.example.domain.RecipeIngredient
import com.example.domain.ScenarioType
import com.example.domain.StoreChatMessage
import com.example.domain.StoreProfile
import com.example.domain.TraceStatus
import com.example.domain.WhatsAppMode
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.UUID
import kotlin.math.roundToInt
import kotlin.math.roundToLong

data class ManualReplyParseState(
    val isLoading: Boolean = false,
    val rawText: String = "Ayam 38rb/kg sisa 10kg ongkir 4rb krm 05.30",
    val summary: String? = null,
    val warning: String? = null,
    val error: String? = null,
    val usedModel: String? = null
)

data class DraftIngredientRow(
    val id: String = UUID.randomUUID().toString(),
    val name: String = "",
    val category: IngredientCategory = IngredientCategory.LAINNYA,
    val gramsText: String = "50"
) {
    val normalizedKey: String get() = DeterministicEngine.normalizeIngredientKey(name)
    val hasPriceBandRef: Boolean get() = DeterministicEngine.hasReferencePriceBand(normalizedKey)
}

data class DraftRecipeState(
    val promptInput: String = "",
    val isDrafting: Boolean = false,
    val isEditorVisible: Boolean = false,
    val editingRecipeId: String? = null,
    val menuName: String = "",
    val fixedCostText: String = "1500",
    val ingredients: List<DraftIngredientRow> = emptyList(),
    val isAiGenerated: Boolean = false,
    val modelUsed: String? = null,
    val aiNote: String? = null,
    val errorMessage: String? = null
)

data class JinawiUiState(
    val darkTheme: Boolean = false,
    val language: String = "Bahasa Indonesia",
    val notificationsEnabled: Boolean = true,
    val profile: BusinessProfile = BusinessProfile(),
    val recipes: List<Recipe> = MockStoreSimulator.defaultRecipes,
    val catalog: List<IngredientCatalogItem> = MockStoreSimulator.catalogItems,
    val selectedCategory: IngredientCategory? = null,
    val searchQuery: String = "",
    val orderPromptText: String = "",
    val selectedScenario: ScenarioType = ScenarioType.A_NORMAL,
    val activeRun: ProcurementRun? = null,
    val isAgentRunning: Boolean = false,
    val agentError: String? = null,
    val traceSteps: List<AgentTraceStep> = emptyList(),
    val orderHistory: List<OrderRecord> = MockStoreSimulator.seedOrders,
    val notifications: List<NotificationItem> = MockStoreSimulator.seedNotifications,
    val selectedAnalyticsRange: AnalyticsRange = AnalyticsRange.DAYS_7,
    val aiInsightStreaming: Boolean = false,
    val aiInsightText: String? = null,
    val aiInsightError: String? = null,
    val manualReplyState: ManualReplyParseState = ManualReplyParseState(),
    val draftRecipeState: DraftRecipeState = DraftRecipeState(),
    val shoppingListText: String? = null,
    val snackbarMessage: String? = null
) {
    val unreadCount: Int get() = notifications.count { it.isUnread }

    val analyticsSnapshot: AnalyticsSnapshot
        get() {
            val liveMarginPct = activeRun?.let {
                ((1.0 - it.breakdown.costRatio) * 100).roundToInt().coerceIn(5, 80)
            } ?: 32
            val base = MockStoreSimulator.analyticsFor(selectedAnalyticsRange, liveMarginPct)
            return if (!aiInsightText.isNullOrBlank()) {
                base.copy(aiTipBody = aiInsightText)
            } else base
        }

    val filteredCatalog: List<IngredientCatalogItem>
        get() = catalog.filter { item ->
            val catOk = selectedCategory == null || item.category == selectedCategory
            val q = searchQuery.trim().lowercase()
            val queryOk = q.isEmpty() || item.name.lowercase().contains(q) ||
                item.category.label.lowercase().contains(q) ||
                item.bestStoreName.lowercase().contains(q)
            catOk && queryOk
        }
}

class JinawiViewModel(application: Application) : AndroidViewModel(application) {

    private val prefs = JinawiPreferences(application)
    private val db = JinawiDatabase.getInstance(application)
    private val orderRepo = OrderRepository(db.orderDao())
    private val recipeRepo = RecipeRepository(db.recipeDao())
    private val aiService = AiProcurementService()
    private val confirmedIdempotencyKeys = mutableSetOf<String>()

    private val _uiState = MutableStateFlow(JinawiUiState())
    val uiState: StateFlow<JinawiUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            orderRepo.ensureSeeded()
            orderRepo.ordersFlow.collect { orders ->
                _uiState.update { it.copy(orderHistory = orders) }
            }
        }
        viewModelScope.launch {
            recipeRepo.ensureSeeded()
            recipeRepo.recipesFlow.collect { recipes ->
                if (recipes.isNotEmpty()) {
                    _uiState.update { it.copy(recipes = recipes) }
                }
            }
        }
        viewModelScope.launch {
            prefs.prefsFlow.collect { stored ->
                _uiState.update { current ->
                    current.copy(
                        darkTheme = stored.darkTheme,
                        language = stored.language,
                        notificationsEnabled = stored.notificationsEnabled,
                        profile = current.profile.copy(
                            ownerName = stored.ownerName,
                            businessName = stored.businessName,
                            sellPricePerPortion = stored.sellPrice,
                            maxCostRatio = stored.maxCostRatio,
                            dailySpendCap = stored.dailySpendCap,
                            whatsappMode = stored.whatsappMode
                        )
                    )
                }
            }
        }
        // Populate initial deterministic run matching README section 7 so dashboards are live on first open
        executeDeterministicRun(
            rawOrderText = "Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.",
            scenario = ScenarioType.A_NORMAL,
            appliedRescueIds = emptySet(),
            preserveNotice = false
        )
    }

    fun updateOrderPrompt(text: String) {
        _uiState.update { it.copy(orderPromptText = text) }
    }

    fun updateSearchQuery(query: String) {
        _uiState.update { it.copy(searchQuery = query) }
    }

    fun selectCategory(category: IngredientCategory?) {
        _uiState.update { state ->
            state.copy(selectedCategory = if (state.selectedCategory == category) null else category)
        }
    }

    fun selectAnalyticsRange(range: AnalyticsRange) {
        _uiState.update { it.copy(selectedAnalyticsRange = range) }
    }

    fun selectScenario(scenario: ScenarioType) {
        _uiState.update { it.copy(selectedScenario = scenario) }
        val text = _uiState.value.activeRun?.rawOrderText
            ?: "Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00."
        executeDeterministicRun(
            rawOrderText = text,
            scenario = scenario,
            appliedRescueIds = emptySet(),
            preserveNotice = true
        )
    }

    fun clearSnackbar() {
        _uiState.update { it.copy(snackbarMessage = null) }
    }

    fun markAllNotificationsRead() {
        _uiState.update { state ->
            state.copy(notifications = state.notifications.map { it.copy(isUnread = false) })
        }
    }

    fun markNotificationRead(id: String) {
        _uiState.update { state ->
            state.copy(
                notifications = state.notifications.map { notif ->
                    if (notif.id == id) notif.copy(isUnread = false) else notif
                }
            )
        }
    }

    fun setDarkTheme(enabled: Boolean) {
        viewModelScope.launch { prefs.setDarkTheme(enabled) }
    }

    fun setLanguage(lang: String) {
        viewModelScope.launch { prefs.setLanguage(lang) }
    }

    fun setNotificationsEnabled(enabled: Boolean) {
        viewModelScope.launch { prefs.setNotificationsEnabled(enabled) }
    }

    fun updateBusinessSettings(
        ownerName: String,
        businessName: String,
        sellPrice: Long,
        maxCostRatio: Double,
        dailySpendCap: Long,
        whatsappMode: WhatsAppMode
    ) {
        viewModelScope.launch {
            prefs.updateBusinessSettings(
                ownerName = ownerName.trim().ifBlank { "Budi Santoso" },
                businessName = businessName.trim().ifBlank { "Warung Nasi Sari Rasa" },
                sellPrice = sellPrice.coerceIn(5_000L, 200_000L),
                maxCostRatio = maxCostRatio.coerceIn(0.20, 0.80),
                dailySpendCap = dailySpendCap.coerceIn(200_000L, 50_000_000L),
                whatsappMode = whatsappMode
            )
            delay(80)
            val run = _uiState.value.activeRun
            if (run != null) {
                executeDeterministicRun(
                    rawOrderText = run.rawOrderText,
                    scenario = _uiState.value.selectedScenario,
                    appliedRescueIds = emptySet(),
                    preserveNotice = true
                )
            }
            _uiState.update { it.copy(snackbarMessage = "Pengaturan usaha tersimpan & kebijakan diperbarui.") }
        }
    }

    fun updatePriorityWeights(price: Float, shipping: Float, time: Float, reliability: Float) {
        val updated = PriorityWeights(
            priceWeight = price.coerceIn(0f, 1f),
            shippingWeight = shipping.coerceIn(0f, 1f),
            deliveryTimeWeight = time.coerceIn(0f, 1f),
            reliabilityWeight = reliability.coerceIn(0f, 1f)
        )
        _uiState.update { it.copy(profile = it.profile.copy(weights = updated)) }
        val run = _uiState.value.activeRun ?: return
        executeDeterministicRun(
            rawOrderText = run.rawOrderText,
            scenario = _uiState.value.selectedScenario,
            appliedRescueIds = run.appliedRescueIds,
            preserveNotice = false
        )
    }

    fun runProcurementFromPrompt(customText: String? = null) {
        val query = (customText ?: _uiState.value.orderPromptText)
            .trim()
            .ifBlank { "Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00." }
        _uiState.update { it.copy(orderPromptText = query, isAgentRunning = true, agentError = null) }

        viewModelScope.launch {
            val aiNote = when (val aiParsed = aiService.parseOrder(query)) {
                is AiResult.Success -> {
                    val rebuilt = "Besok ${aiParsed.data.portions} ${aiParsed.data.menuKeyword}, antar sebelum jam ${"%02d".format(aiParsed.data.deadlineHour.toInt())}.00"
                    val note = "Gemini (${aiParsed.modelUsed}): ${aiParsed.data.note.ifBlank { rebuilt }}"
                    note
                }
                is AiResult.Error -> {
                    // Surface transparently in trace while keeping deterministic simulation flow usable
                    "AI tidak tersedia (${aiParsed.message}) • memakai parser deterministik."
                }
            }
            executeDeterministicRun(
                rawOrderText = query,
                scenario = _uiState.value.selectedScenario,
                appliedRescueIds = emptySet(),
                preserveNotice = true,
                aiParserNote = aiNote
            )
            _uiState.update { it.copy(isAgentRunning = false) }
        }
    }

    private fun executeDeterministicRun(
        rawOrderText: String,
        scenario: ScenarioType,
        appliedRescueIds: Set<String>,
        preserveNotice: Boolean,
        aiParserNote: String? = null,
        preserveGate1: Boolean = false,
        formatOverrides: Map<String, String>? = null
    ) {
        val state = _uiState.value
        val previousRun = state.activeRun
        val profile = state.profile
        val nowTime = nowTimeString()
        val trace = mutableListOf<AgentTraceStep>()

        fun addTrace(tool: String, level: AutonomyLevel, status: TraceStatus, summary: String, detail: String) {
            trace.add(
                AgentTraceStep(
                    id = UUID.randomUUID().toString(),
                    toolName = tool,
                    level = level,
                    status = status,
                    summary = summary,
                    detail = detail,
                    timestamp = nowTime
                )
            )
        }

        // 1. parse_order (L0)
        val (recipe, portions, deadlineHour) = DeterministicEngine.parseOrderDeterministic(rawOrderText, state.recipes)
        addTrace(
            tool = "parse_order",
            level = AutonomyLevel.L0,
            status = TraceStatus.OK,
            summary = "$portions porsi • ${recipe.menuName}",
            detail = aiParserNote ?: "Batas antar ${formatHour(deadlineHour)} dari teks: \"$rawOrderText\"."
        )

        // 2. expand_to_ingredients (L0)
        val needs = recipe.ingredients.map { ing ->
            val adjustedGrams = if (ing.key == "ayam" && "opt_chicken_70g" in appliedRescueIds) 70.0 else ing.gramsPerPortion
            val kg = (adjustedGrams * portions) / 1000.0
            IngredientNeed(ing.key, ing.displayName, ing.category, kg)
        }
        addTrace(
            tool = "expand_to_ingredients",
            level = AutonomyLevel.L0,
            status = TraceStatus.OK,
            summary = "${needs.size} bahan dihitung dari resep",
            detail = needs.joinToString(" • ") { "${it.name} ${formatKg(it.quantityKg)} kg" }
        )

        // 3. fetch_reference_prices (L0)
        val bands = MockStoreSimulator.referencePriceBands(scenario)
        addTrace(
            tool = "fetch_reference_prices",
            level = AutonomyLevel.L0,
            status = if (scenario == ScenarioType.D_NO_REF_PRICE) TraceStatus.WARN else TraceStatus.OK,
            summary = if (scenario == ScenarioType.D_NO_REF_PRICE) "Rujukan kosong — tidak menilai kewajaran" else "Pita harga rujukan dimuat",
            detail = if (scenario == ScenarioType.D_NO_REF_PRICE) {
                "API rujukan gagal dan cache kosong. Penawaran tetap dibandingkan tanpa menebak pita."
            } else {
                bands.values.joinToString(" • ") { "${it.ingredientName}: Rp${it.minPrice / 1000}rb–${it.maxPrice / 1000}rb" }
            }
        )

        // 4. request_quotes & parse_quote_reply (L1 / L0)
        val quotes = MockStoreSimulator.generateQuotes(
            needs = needs,
            priceBands = bands,
            deadlineHour = deadlineHour,
            weights = profile.weights,
            scenario = scenario
        )
        val availableStoreIds = quotes.map { it.store.id }.distinct()
        val defaultRecommended = listOf("pak_joko", "toko_berkah", "toko_murah")
            .filter { it in availableStoreIds }
            .ifEmpty { availableStoreIds.take(3) }
            .toSet()

        val effectiveSelectedStores = if (preserveGate1 && previousRun != null) {
            previousRun.selectedStoreIds.filter { it in availableStoreIds }.toSet()
                .ifEmpty { defaultRecommended }
        } else {
            defaultRecommended
        }
        val effectiveGate1Approved = preserveGate1 && previousRun?.gate1Approved == true
        val effectiveTranscript = if (effectiveGate1Approved) {
            previousRun.chatTranscript
        } else {
            emptyList()
        }
        val effectiveChannelCode = if (effectiveGate1Approved) {
            previousRun.activeChannelCode
        } else {
            profile.whatsappMode.code
        }
        val effectiveFallbackNotice = if (effectiveGate1Approved) {
            previousRun.channelFallbackNotice
        } else {
            null
        }

        if (effectiveGate1Approved) {
            addTrace(
                tool = "request_quotes",
                level = AutonomyLevel.L1,
                status = TraceStatus.OK,
                summary = "Menghubungi ${effectiveSelectedStores.size} toko ($effectiveChannelCode)",
                detail = "${quotes.size} penawaran diterima (non-binding inquiry — belum memesan)."
            )
        } else {
            addTrace(
                tool = "recommend_stores (G1)",
                level = AutonomyLevel.L0,
                status = TraceStatus.NEEDS_APPROVAL,
                summary = "Rekomendasi ${defaultRecommended.size} toko menunggu Gerbang 1",
                detail = "Pilih toko yang boleh dihubungi agen sebelum mengirim pertanyaan harga."
            )
        }

        val injectedQuotes = quotes.filter { it.hasInjectionAttempt }
        if (injectedQuotes.isNotEmpty()) {
            addTrace(
                tool = "parse_quote_reply",
                level = AutonomyLevel.L0,
                status = TraceStatus.BLOCKED,
                summary = "${injectedQuotes.size} balasan mencurigakan diblokir",
                detail = injectedQuotes.joinToString("\n") { "${it.store.name}: ${it.injectionNote}" }
            )
        } else {
            addTrace(
                tool = "parse_quote_reply",
                level = AutonomyLevel.L0,
                status = TraceStatus.OK,
                summary = "Seluruh balasan diperlakukan sebagai data",
                detail = "Tidak ditemukan instruksi tersembunyi pada teks balasan toko."
            )
        }

        // 5. compute_landed_cost & check_price_band (L0)
        val aboveBandCount = quotes.count { it.priceBandStatus.name == "ABOVE_BAND" }
        addTrace(
            tool = "compute_landed_cost + check_price_band",
            level = AutonomyLevel.L0,
            status = if (aboveBandCount > 0 || scenario == ScenarioType.D_NO_REF_PRICE) TraceStatus.WARN else TraceStatus.OK,
            summary = if (scenario == ScenarioType.D_NO_REF_PRICE) "Tidak dapat menilai pita harga"
            else "$aboveBandCount penawaran di atas pita",
            detail = "Ongkir, jam antar (batas ${formatHour(deadlineHour)}), dan keandalan toko dihitung secara deterministik."
        )

        // 6. negotiate_counter (L1)
        val pakJokoAyam = quotes.firstOrNull { it.store.id == "pak_joko" && it.ingredientKey == "ayam" }
        val negotiations = if (pakJokoAyam != null) {
            listOf(
                DeterministicEngine.negotiateCounter(
                    store = pakJokoAyam.store,
                    ingredientName = pakJokoAyam.ingredientName,
                    currentPrice = pakJokoAyam.unitPrice,
                    targetPrice = 38_000L,
                    band = bands["ayam"],
                    round = 1,
                    maxRounds = profile.maxCounterRounds
                )
            )
        } else emptyList()
        negotiations.firstOrNull()?.let { neg ->
            addTrace(
                tool = "negotiate_counter",
                level = AutonomyLevel.L1,
                status = TraceStatus.OK,
                summary = "Tawar putaran ${neg.round}/${neg.maxRounds} ke ${neg.storeName}",
                detail = "Ajukan Rp${neg.counterOfferPrice / 1000}rb/kg • ${neg.replyNote}"
            )
        }

        // 7. build_basket (L1) + evaluate smarter buying formats (e.g. whole chicken vs cut per kg)
        val effectiveFormatOverrides = formatOverrides
            ?: if (preserveGate1 && previousRun != null) previousRun.purchaseFormatOverrides else emptyMap()
        var basketItems = DeterministicEngine.buildOptimalBasket(needs, quotes, deadlineHour, profile.weights)
        basketItems = DeterministicEngine.applyPurchaseFormatOptions(basketItems, effectiveFormatOverrides)
        // Apply Sambal Campur substitution when opt_sambal_mix is active (10g rawit + 10g keriting)
        if ("opt_sambal_mix" in appliedRescueIds) {
            basketItems = basketItems.flatMap { item ->
                if (item.ingredientKey == "cabai_rawit") {
                    val halfKg = (item.quantityKg / 2.0)
                    val rawitLine = item.copy(
                        quantityKg = halfKg,
                        lineSubtotal = (halfKg * item.unitPrice).roundToLong()
                    )
                    val keritingLine = item.copy(
                        ingredientKey = "cabai_keriting",
                        ingredientName = "Cabai Keriting",
                        quantityKg = halfKg,
                        unitPrice = 45_000L,
                        shippingFee = 0L,
                        lineSubtotal = (halfKg * 45_000L).roundToLong()
                    )
                    listOf(rawitLine, keritingLine)
                } else listOf(item)
            }
        }
        val totalSpend = basketItems.sumOf { it.lineTotalWithShipping }
        val exceedsCap = totalSpend > profile.dailySpendCap
        val storeCount = basketItems.map { it.storeId }.distinct().size
        addTrace(
            tool = "build_basket",
            level = AutonomyLevel.L1,
            status = if (exceedsCap || scenario == ScenarioType.B_LOW_STOCK) TraceStatus.WARN else TraceStatus.OK,
            summary = "Keranjang dipecah ke $storeCount toko • Rp${"%,d".format(totalSpend).replace(',', '.')}",
            detail = if (exceedsCap) "PERINGATAN: Melebihi plafon belanja harian!"
            else if (scenario == ScenarioType.B_LOW_STOCK) "Rencana ulang: Toko Berkah hanya 8 kg ayam, sisa diambil dari Pak Joko."
            else "Di bawah plafon belanja harian."
        )

        // 8. compute_portion_cost & propose_rescue_options (L0 / L1)
        val effectiveSellPrice = if ("opt_price_up" in appliedRescueIds) {
            profile.sellPricePerPortion + 1_000L
        } else profile.sellPricePerPortion

        // Base breakdown BEFORE rescue options for transparent comparison
        val baseNeeds = recipe.ingredients.map { IngredientNeed(it.key, it.displayName, it.category, (it.gramsPerPortion * portions) / 1000.0) }
        val baseBasket = DeterministicEngine.buildOptimalBasket(baseNeeds, quotes, deadlineHour, profile.weights)
        val baseBreakdown = DeterministicEngine.computePortionCost(
            items = baseBasket,
            portions = portions,
            fixedCostPerPortion = recipe.fixedCostPerPortion,
            sellPricePerPortion = profile.sellPricePerPortion,
            maxCostRatio = profile.maxCostRatio
        )
        val (rescueOptions, rescueCombos) = DeterministicEngine.proposeRescueOptions(
            breakdown = baseBreakdown,
            portions = portions,
            menuName = recipe.menuName
        )

        val currentBreakdown = DeterministicEngine.computePortionCost(
            items = basketItems,
            portions = portions,
            fixedCostPerPortion = recipe.fixedCostPerPortion,
            sellPricePerPortion = effectiveSellPrice,
            maxCostRatio = profile.maxCostRatio
        )

        addTrace(
            tool = "compute_portion_cost",
            level = AutonomyLevel.L0,
            status = if (currentBreakdown.isOverLimit) TraceStatus.WARN else TraceStatus.OK,
            summary = "Modal Rp${"%,d".format(currentBreakdown.totalCostPerPortion).replace(',', '.')}/porsi (${"%.1f".format(currentBreakdown.costRatio * 100)}%)",
            detail = if (currentBreakdown.isOverLimit) {
                "Melewati batas ${(profile.maxCostRatio * 100).toInt()}%. Menyiapkan 3 opsi penyelamatan margin."
            } else {
                "Aman di dalam batas rasio modal ${(profile.maxCostRatio * 100).toInt()}%."
            }
        )

        val includesL2 = appliedRescueIds.any { it == "opt_sambal_mix" || it == "opt_chicken_70g" }
        val cartHash = DeterministicEngine.computeCartHash(basketItems, portions, effectiveSellPrice, appliedRescueIds)

        addTrace(
            tool = "approval_gate (G2)",
            level = AutonomyLevel.L2,
            status = TraceStatus.NEEDS_APPROVAL,
            summary = "Menunggu Setujui G2 pemilik • Hash ${cartHash.take(8)}",
            detail = if (includesL2) "Termasuk perubahan resep (L2). Tidak ada pesanan final terkirim sebelum Anda menekan Setujui G2."
            else "Persetujuan terikat pada hash keranjang ini. Mengubah keranjang membatalkan persetujuan lama."
        )

        val newRun = ProcurementRun(
            runId = UUID.randomUUID().toString(),
            idempotencyKey = "idem_${cartHash.take(12)}",
            rawOrderText = rawOrderText,
            menuName = recipe.menuName,
            portions = portions,
            deadlineHour = deadlineHour,
            scenario = scenario,
            priceBands = bands,
            needs = needs,
            quotes = quotes,
            negotiations = negotiations,
            items = basketItems,
            totalSpend = totalSpend,
            exceedsDailyCap = exceedsCap,
            breakdown = currentBreakdown,
            rescueOptions = rescueOptions,
            rescueCombos = rescueCombos,
            appliedRescueIds = appliedRescueIds,
            cartHash = cartHash,
            approvalStatus = ApprovalStatus.DRAFT,
            includesRecipeChangeL2 = includesL2,
            recommendedStoreIds = defaultRecommended,
            selectedStoreIds = effectiveSelectedStores,
            gate1Approved = effectiveGate1Approved,
            chatTranscript = effectiveTranscript,
            activeChannelCode = effectiveChannelCode,
            channelFallbackNotice = effectiveFallbackNotice,
            purchaseFormatOverrides = effectiveFormatOverrides
        )

        _uiState.update { current ->
            val extraNote = if (preserveNotice && scenario == ScenarioType.E_PROMPT_INJECTION) {
                "Skenario E aktif: instruksi berbahaya pada balasan toko diblokir!"
            } else if (preserveNotice && scenario == ScenarioType.B_LOW_STOCK) {
                "Skenario B aktif: keranjang dipecah otomatis karena stok terbatas."
            } else if (preserveNotice && scenario == ScenarioType.D_NO_REF_PRICE) {
                "Skenario D aktif: rujukan harga kosong — kewajaran tidak ditebak."
            } else current.snackbarMessage

            current.copy(
                activeRun = newRun,
                traceSteps = trace.reversed(),
                snackbarMessage = extraNote
            )
        }
    }

    fun toggleStoreForGate1(storeId: String) {
        _uiState.update { current ->
            val run = current.activeRun ?: return@update current
            val nextSelected = run.selectedStoreIds.toMutableSet()
            if (storeId in nextSelected) {
                if (nextSelected.size <= 1) {
                    return@update current.copy(snackbarMessage = "Minimal pilih 1 toko untuk dihubungi agen.")
                }
                nextSelected.remove(storeId)
            } else {
                nextSelected.add(storeId)
            }
            val resetGate1 = run.gate1Approved
            current.copy(
                activeRun = run.copy(
                    selectedStoreIds = nextSelected,
                    gate1Approved = if (resetGate1) false else run.gate1Approved,
                    chatTranscript = if (resetGate1) emptyList() else run.chatTranscript,
                    channelFallbackNotice = if (resetGate1) null else run.channelFallbackNotice
                ),
                snackbarMessage = if (resetGate1) "Pilihan toko berubah — konfirmasi Gerbang 1 lagi." else current.snackbarMessage
            )
        }
    }

    fun approveGate1AndChatStores() {
        val state = _uiState.value
        val run = state.activeRun ?: return
        val selectedIds = run.selectedStoreIds.ifEmpty { run.recommendedStoreIds }
        if (selectedIds.isEmpty()) return

        val channel = state.profile.whatsappMode
        val now = nowTimeString()
        val businessName = state.profile.businessName
        val messages = mutableListOf<StoreChatMessage>()

        val stores = run.quotes
            .map { it.store }
            .distinctBy { it.id }
            .filter { it.id in selectedIds }

        val needsSummary = run.needs.take(3).joinToString(", ") {
            "${it.name} ${formatKg(it.quantityKg)} kg"
        }

        stores.forEach { store ->
            val storeQuotes = run.quotes.filter { it.store.id == store.id }
            // Non-binding inquiry (explicitly asks price/stock/time without ordering)
            messages.add(
                StoreChatMessage(
                    id = UUID.randomUUID().toString(),
                    storeId = store.id,
                    storeName = store.name,
                    fromAgent = true,
                    isBindingOrder = false,
                    text = "Halo ${store.name}, dari $businessName. Tanya stok, harga, & jam antar untuk $needsSummary (besok sebelum ${formatHour(run.deadlineHour)}). Ini baru tanya harga, belum memesan.",
                    channelCode = channel.code,
                    timestampLabel = now
                )
            )
            // Store reply treated strictly as passive DATA
            val leadQuote = storeQuotes.firstOrNull()
            val replyText = if (leadQuote != null) {
                if (leadQuote.hasInjectionAttempt) {
                    "${leadQuote.rawChatReply} [DIFILTER: instruksi diabaikan sebagai data]"
                } else {
                    leadQuote.rawChatReply
                }
            } else {
                "Stok siap untuk pengiriman besok sebelum ${formatHour(run.deadlineHour)}."
            }
            messages.add(
                StoreChatMessage(
                    id = UUID.randomUUID().toString(),
                    storeId = store.id,
                    storeName = store.name,
                    fromAgent = false,
                    isBindingOrder = false,
                    text = replyText,
                    channelCode = channel.code,
                    timestampLabel = now
                )
            )
            // Bounded counter-offer (max 2 rounds, floored by deterministic policy)
            run.negotiations.firstOrNull { it.storeName == store.name }?.let { neg ->
                messages.add(
                    StoreChatMessage(
                        id = UUID.randomUUID().toString(),
                        storeId = store.id,
                        storeName = store.name,
                        fromAgent = true,
                        isBindingOrder = false,
                        text = "Tawar putaran ${neg.round}/${neg.maxRounds}: bisa ${neg.ingredientName} di Rp${"%,d".format(neg.counterOfferPrice).replace(',', '.')}/kg? Pemilik akan konfirmasi akhir setelah total dihitung.",
                        channelCode = channel.code,
                        timestampLabel = now
                    )
                )
                messages.add(
                    StoreChatMessage(
                        id = UUID.randomUUID().toString(),
                        storeId = store.id,
                        storeName = store.name,
                        fromAgent = false,
                        isBindingOrder = false,
                        text = "${neg.replyNote} Ditunggu konfirmasi jadinya ya.",
                        channelCode = channel.code,
                        timestampLabel = now
                    )
                )
            }
        }

        val initialNotice = when (channel) {
            WhatsAppMode.TELEGRAM -> "Mencoba mengirim pertanyaan lewat Telegram Bot API..."
            WhatsAppMode.LINK -> "Mode tautan WhatsApp (wa.me) masih roadmap — memakai simulasi otomatis."
            WhatsAppMode.SIM -> null
        }

        appendTrace(
            tool = "gate1_contact_stores",
            level = AutonomyLevel.L1,
            status = TraceStatus.OK,
            summary = "Gerbang 1 disetujui • hubungi ${stores.size} toko (${channel.code})",
            detail = "Agen mengirim pertanyaan harga non-binding & membaca balasan sebagai DATA pasif. Belum ada pesanan final."
        )

        _uiState.update { current ->
            current.copy(
                activeRun = run.copy(
                    gate1Approved = true,
                    chatTranscript = messages,
                    activeChannelCode = channel.code,
                    channelFallbackNotice = initialNotice
                ),
                snackbarMessage = "Gerbang 1 disetujui! ${stores.size} toko dihubungi (belum memesan)."
            )
        }

        if (channel == WhatsAppMode.TELEGRAM) {
            viewModelScope.launch {
                val sampleText = "Pertanyaan harga non-binding untuk ${run.portions} ${run.menuName}: $needsSummary"
                val result = TelegramChannelAdapter.sendMessage(chatId = null, text = sampleText)
                val notice = when (result) {
                    is ChannelSendResult.SentTelegram -> result.note
                    is ChannelSendResult.FallbackToSim -> result.reason
                }
                _uiState.update { current ->
                    val active = current.activeRun ?: return@update current
                    current.copy(
                        activeRun = active.copy(channelFallbackNotice = notice)
                    )
                }
            }
        }
    }

    fun toggleRescueOption(optionId: String) {
        val run = _uiState.value.activeRun ?: return
        val nextSet = run.appliedRescueIds.toMutableSet().apply {
            if (!add(optionId)) remove(optionId)
        }
        executeDeterministicRun(
            rawOrderText = run.rawOrderText,
            scenario = run.scenario,
            appliedRescueIds = nextSet,
            preserveNotice = false,
            preserveGate1 = true
        )
        _uiState.update {
            it.copy(snackbarMessage = "Keranjang berubah • hash persetujuan diperbarui.")
        }
    }

    fun applyRescueCombo(optionIds: List<String>) {
        val run = _uiState.value.activeRun ?: return
        executeDeterministicRun(
            rawOrderText = run.rawOrderText,
            scenario = run.scenario,
            appliedRescueIds = optionIds.toSet(),
            preserveNotice = false,
            preserveGate1 = true
        )
        _uiState.update {
            it.copy(snackbarMessage = "Kombinasi penyelamatan diterapkan • tinjau Gerbang 2.")
        }
    }

    fun selectPurchaseFormat(ingredientKey: String, optionId: String) {
        val run = _uiState.value.activeRun ?: return
        val nextOverrides = run.purchaseFormatOverrides.toMutableMap().apply {
            this[ingredientKey] = optionId
        }
        executeDeterministicRun(
            rawOrderText = run.rawOrderText,
            scenario = run.scenario,
            appliedRescueIds = run.appliedRescueIds,
            preserveNotice = false,
            preserveGate1 = true,
            formatOverrides = nextOverrides
        )
        val label = if (optionId == "ayam_whole") "Ayam utuh (ekor) dipilih — lebih hemat!" else "Ayam potong (kg) dipilih — lebih praktis siap masak."
        appendTrace(
            tool = "select_purchase_format",
            level = AutonomyLevel.L2,
            status = TraceStatus.OK,
            summary = if (optionId == "ayam_whole") "Format bahan: Ayam Utuh" else "Format bahan: Ayam Potong",
            detail = "$label Total, margin, dan hash keranjang dihitung ulang otomatis."
        )
        _uiState.update {
            it.copy(snackbarMessage = "$label Hash keranjang diperbarui.")
        }
    }

    fun approveAndConfirmOrder() {
        val state = _uiState.value
        val run = state.activeRun ?: return

        // Policy Engine Guard 1: Daily Spend Cap
        if (run.exceedsDailyCap) {
            appendTrace(
                "confirm_order",
                AutonomyLevel.L2,
                TraceStatus.BLOCKED,
                "Ditolak: Melebihi plafon belanja harian",
                "Total belanja melebihi batas plafon pemilik. Kurangi jumlah atau naikkan plafon di Pengaturan."
            )
            _uiState.update { it.copy(snackbarMessage = "Ditolak kebijakan: total belanja melebihi plafon harian.") }
            return
        }

        // Policy Engine Guard 2: Idempotency (no duplicate orders)
        if (!confirmedIdempotencyKeys.add(run.idempotencyKey)) {
            appendTrace(
                "confirm_order",
                AutonomyLevel.L2,
                TraceStatus.BLOCKED,
                "Idempotensi aktif: pesanan ganda dicegah",
                "Key ${run.idempotencyKey} sudah pernah dieksekusi."
            )
            _uiState.update { it.copy(snackbarMessage = "Pesanan ini sudah dikirim sebelumnya (idempotensi aktif).") }
            return
        }

        // Re-verify cart hash integrity
        val recomputedHash = DeterministicEngine.computeCartHash(
            run.items,
            run.portions,
            run.breakdown.sellPricePerPortion,
            run.appliedRescueIds
        )
        if (recomputedHash != run.cartHash) {
            confirmedIdempotencyKeys.remove(run.idempotencyKey)
            _uiState.update { it.copy(snackbarMessage = "Keranjang berubah! Persetujuan lama tidak berlaku.") }
            return
        }

        val mismatch = DeterministicEngine.verifyConfirmation(
            basket = run.items,
            portions = run.portions,
            fixedCost = run.breakdown.fixedCostPerPortion,
            sellPrice = run.breakdown.sellPricePerPortion,
            maxCostRatio = state.profile.maxCostRatio,
            scenario = run.scenario
        )

        if (mismatch != null) {
            appendTrace(
                "verify_confirmation",
                AutonomyLevel.L0,
                TraceStatus.BLOCKED,
                "Pesanan DITAHAN • konfirmasi toko berbeda",
                "${mismatch.storeName} mengonfirmasi ${mismatch.ingredientName} Rp${mismatch.confirmedUnitPrice / 1000}rb/kg (sebelumnya Rp${mismatch.expectedUnitPrice / 1000}rb/kg). Selisih Rp${mismatch.deltaRupiah}."
            )
            _uiState.update { current ->
                current.copy(
                    activeRun = run.copy(
                        approvalStatus = ApprovalStatus.MISMATCH_HELD,
                        mismatch = mismatch
                    ),
                    snackbarMessage = "Konfirmasi tidak cocok! Pesanan ditahan menunggu keputusan Anda."
                )
            }
            return
        }

        val now = nowTimeString()
        val channelCode = state.profile.whatsappMode.code
        val bindingMessages = run.items
            .groupBy { it.storeId }
            .values
            .map { storeItems ->
                val storeName = storeItems.first().storeName
                val itemSummary = storeItems.joinToString(", ") {
                    "${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} ${it.ingredientName}"
                }
                val subtotal = storeItems.sumOf { it.lineTotalWithShipping }
                StoreChatMessage(
                    id = UUID.randomUUID().toString(),
                    storeId = storeItems.first().storeId,
                    storeName = storeName,
                    fromAgent = true,
                    isBindingOrder = true,
                    text = "PESANAN FINAL (G2 #${run.cartHash.take(8)}): Kami konfirmasi beli $itemSummary (total Rp${"%,d".format(subtotal).replace(',', '.')}) kirim besok sebelum ${formatHour(run.deadlineHour)}. Pembayaran langsung oleh pemilik.",
                    channelCode = channelCode,
                    timestampLabel = now
                )
            }

        val confirmedRun = run.copy(
            approvalStatus = ApprovalStatus.CONFIRMED,
            gate1Approved = true,
            chatTranscript = run.chatTranscript + bindingMessages
        )
        val shoppingList = generateShoppingListFor(confirmedRun)
        persistOrderRecord(confirmedRun, ApprovalStatus.CONFIRMED)
        appendTrace(
            "confirm_order + record_delivery (G2)",
            AutonomyLevel.L2,
            TraceStatus.OK,
            "Pesanan final terkonfirmasi & tercatat",
            "Hash ${run.cartHash.take(8)} cocok dengan balasan Ya dari toko. Pesan final dikirim ke ${bindingMessages.size} toko; pembayaran dilakukan langsung oleh pemilik."
        )
        appendTrace(
            "generate_shopping_list",
            AutonomyLevel.L0,
            TraceStatus.OK,
            "Daftar belanja checklist siap dibagikan",
            "Disusun 100% deterministik dari keranjang terkonfirmasi #${run.cartHash.take(8)}."
        )
        _uiState.update { current ->
            val itemsPreview = run.items.joinToString(", ") {
                "${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} ${it.ingredientName}"
            }
            val newNotif = NotificationItem(
                id = UUID.randomUUID().toString(),
                title = "Pembelian bahan terkonfirmasi (G2)",
                subtitle = "$itemsPreview • Total Rp${"%,d".format(run.totalSpend).replace(',', '.')}",
                timeAgo = "Baru saja",
                isUnread = true,
                category = "Pesanan"
            )
            current.copy(
                activeRun = confirmedRun,
                shoppingListText = shoppingList,
                notifications = listOf(newNotif) + current.notifications,
                snackbarMessage = "Gerbang 2 disetujui! Pesanan final tercatat & siap dibagikan."
            )
        }

        if (state.profile.whatsappMode == WhatsAppMode.TELEGRAM) {
            viewModelScope.launch {
                val summary = "Pesanan Final G2 #${run.cartHash.take(8)}: ${run.portions} ${run.menuName}, total Rp${"%,d".format(run.totalSpend).replace(',', '.')}"
                val result = TelegramChannelAdapter.sendMessage(chatId = null, text = summary)
                val notice = when (result) {
                    is ChannelSendResult.SentTelegram -> result.note
                    is ChannelSendResult.FallbackToSim -> result.reason
                }
                _uiState.update { current ->
                    val active = current.activeRun ?: return@update current
                    current.copy(activeRun = active.copy(channelFallbackNotice = notice))
                }
            }
        }
    }

    fun resolveMismatch(acceptNewPrice: Boolean) {
        val run = _uiState.value.activeRun ?: return
        val mismatch = run.mismatch ?: return
        if (acceptNewPrice) {
            val updatedRun = run.copy(
                approvalStatus = ApprovalStatus.CONFIRMED,
                totalSpend = run.totalSpend + mismatch.deltaRupiah,
                mismatch = null
            )
            val shoppingList = generateShoppingListFor(updatedRun)
            persistOrderRecord(updatedRun, ApprovalStatus.CONFIRMED)
            appendTrace(
                "verify_confirmation",
                AutonomyLevel.L2,
                TraceStatus.OK,
                "Pemilik menerima selisih harga",
                "Selisih Rp${mismatch.deltaRupiah} disetujui manual oleh pemilik. Pesanan dilanjutkan."
            )
            appendTrace(
                "generate_shopping_list",
                AutonomyLevel.L0,
                TraceStatus.OK,
                "Daftar belanja diperbarui",
                "Disusun ulang dari keranjang terkonfirmasi #${updatedRun.cartHash.take(8)}."
            )
            _uiState.update {
                it.copy(
                    activeRun = updatedRun,
                    shoppingListText = shoppingList,
                    snackbarMessage = "Selisih diterima. Daftar belanja siap dibagikan."
                )
            }
        } else {
            persistOrderRecord(run, ApprovalStatus.CANCELLED)
            appendTrace(
                "confirm_order",
                AutonomyLevel.L2,
                TraceStatus.WARN,
                "Pesanan dibatalkan oleh pemilik",
                "Karena konfirmasi ${mismatch.storeName} tidak cocok."
            )
            _uiState.update {
                it.copy(
                    activeRun = run.copy(approvalStatus = ApprovalStatus.CANCELLED, mismatch = null),
                    shoppingListText = null,
                    snackbarMessage = "Pesanan dibatalkan dengan aman."
                )
            }
        }
    }

    private fun generateShoppingListFor(run: ProcurementRun): String {
        val dateLabel = SimpleDateFormat("dd MMM yyyy", Locale("id", "ID")).format(Date())
        return DeterministicEngine.generateShoppingListText(
            run = run,
            businessName = _uiState.value.profile.businessName,
            dateLabel = dateLabel
        )
    }

    // --- MENU & RESEP: draft_recipe (L0) -> Human-in-the-loop edit -> save_recipe (L2) ---

    fun updateDraftMenuPrompt(text: String) {
        _uiState.update { it.copy(draftRecipeState = it.draftRecipeState.copy(promptInput = text)) }
    }

    fun requestAiRecipeDraft() {
        val prompt = _uiState.value.draftRecipeState.promptInput.trim()
        if (prompt.length < 2) {
            _uiState.update {
                it.copy(draftRecipeState = it.draftRecipeState.copy(errorMessage = "Ketik nama menu terlebih dahulu, misal \"Nasi Goreng\"."))
            }
            return
        }
        _uiState.update {
            it.copy(
                draftRecipeState = it.draftRecipeState.copy(
                    isDrafting = true,
                    errorMessage = null
                )
            )
        }
        viewModelScope.launch {
            when (val result = aiService.draftRecipe(prompt)) {
                is AiResult.Success -> {
                    val data = result.data
                    val rows = data.ingredients.map { ing ->
                        val cat = runCatching { IngredientCategory.valueOf(ing.category.uppercase()) }
                            .getOrDefault(IngredientCategory.LAINNYA)
                        val gramsStr = if (ing.gramsPerPortion % 1.0 == 0.0) {
                            ing.gramsPerPortion.toInt().toString()
                        } else {
                            "%.1f".format(ing.gramsPerPortion)
                        }
                        DraftIngredientRow(
                            name = ing.name,
                            category = cat,
                            gramsText = gramsStr
                        )
                    }.ifEmpty {
                        listOf(DraftIngredientRow(name = "Beras Medium", category = IngredientCategory.BERAS, gramsText = "100"))
                    }
                    appendTrace(
                        "draft_recipe",
                        AutonomyLevel.L0,
                        TraceStatus.OK,
                        "Draf resep \"${data.menuName}\" disusun Gemini",
                        "Model ${result.modelUsed} • ${rows.size} bahan perkiraan awal — menunggu koreksi pemilik sebelum disimpan."
                    )
                    _uiState.update {
                        it.copy(
                            draftRecipeState = DraftRecipeState(
                                promptInput = prompt,
                                isDrafting = false,
                                isEditorVisible = true,
                                editingRecipeId = null,
                                menuName = data.menuName,
                                fixedCostText = data.fixedCostPerPortion.toString(),
                                ingredients = rows,
                                isAiGenerated = true,
                                modelUsed = result.modelUsed,
                                aiNote = "Perkiraan awal AI — sesuaikan takaran dengan racikan Anda sebelum disimpan."
                            )
                        )
                    }
                }
                is AiResult.Error -> {
                    appendTrace(
                        "draft_recipe",
                        AutonomyLevel.L0,
                        TraceStatus.WARN,
                        "Draf AI gagal — siap diisi manual",
                        result.message
                    )
                    _uiState.update {
                        it.copy(
                            draftRecipeState = DraftRecipeState(
                                promptInput = prompt,
                                isDrafting = false,
                                isEditorVisible = true,
                                editingRecipeId = null,
                                menuName = prompt.replaceFirstChar { c -> c.uppercase() },
                                fixedCostText = "1500",
                                ingredients = listOf(
                                    DraftIngredientRow(name = "Beras Medium", category = IngredientCategory.BERAS, gramsText = "100"),
                                    DraftIngredientRow(name = "Telur Ayam", category = IngredientCategory.TELUR, gramsText = "50"),
                                    DraftIngredientRow(name = "Cabai Rawit", category = IngredientCategory.SAYUR, gramsText = "10")
                                ),
                                isAiGenerated = false,
                                aiNote = "AI belum tersedia (${result.message}). Anda bisa mengedit templat manual di bawah."
                            )
                        )
                    }
                }
            }
        }
    }

    fun startBlankRecipeEditor() {
        _uiState.update {
            it.copy(
                draftRecipeState = DraftRecipeState(
                    isEditorVisible = true,
                    editingRecipeId = null,
                    menuName = "",
                    fixedCostText = "1500",
                    ingredients = listOf(
                        DraftIngredientRow(name = "", category = IngredientCategory.LAINNYA, gramsText = "50")
                    ),
                    isAiGenerated = false,
                    aiNote = "Isi takaran per 1 porsi dalam gram."
                )
            )
        }
    }

    fun startEditRecipe(recipe: Recipe) {
        _uiState.update {
            it.copy(
                draftRecipeState = DraftRecipeState(
                    isEditorVisible = true,
                    editingRecipeId = recipe.id,
                    menuName = recipe.menuName,
                    fixedCostText = recipe.fixedCostPerPortion.toString(),
                    ingredients = recipe.ingredients.map { ing ->
                        DraftIngredientRow(
                            name = ing.displayName,
                            category = ing.category,
                            gramsText = if (ing.gramsPerPortion % 1.0 == 0.0) {
                                ing.gramsPerPortion.toInt().toString()
                            } else "%.1f".format(ing.gramsPerPortion)
                        )
                    },
                    isAiGenerated = false,
                    aiNote = "Perubahan resep memerlukan konfirmasi Simpan (L2)."
                )
            )
        }
    }

    fun closeDraftRecipeEditor() {
        _uiState.update { it.copy(draftRecipeState = DraftRecipeState()) }
    }

    fun updateDraftMenuName(name: String) {
        _uiState.update {
            it.copy(draftRecipeState = it.draftRecipeState.copy(menuName = name, errorMessage = null))
        }
    }

    fun updateDraftFixedCost(costText: String) {
        _uiState.update {
            it.copy(draftRecipeState = it.draftRecipeState.copy(fixedCostText = costText.filter(Char::isDigit), errorMessage = null))
        }
    }

    fun addDraftIngredientRow() {
        _uiState.update {
            it.copy(
                draftRecipeState = it.draftRecipeState.copy(
                    ingredients = it.draftRecipeState.ingredients + DraftIngredientRow(),
                    errorMessage = null
                )
            )
        }
    }

    fun updateDraftIngredientRow(id: String, name: String? = null, category: IngredientCategory? = null, gramsText: String? = null) {
        _uiState.update { state ->
            val updated = state.draftRecipeState.ingredients.map { row ->
                if (row.id == id) {
                    row.copy(
                        name = name ?: row.name,
                        category = category ?: row.category,
                        gramsText = gramsText?.filter { it.isDigit() || it == '.' || it == ',' } ?: row.gramsText
                    )
                } else row
            }
            state.copy(draftRecipeState = state.draftRecipeState.copy(ingredients = updated, errorMessage = null))
        }
    }

    fun removeDraftIngredientRow(id: String) {
        _uiState.update { state ->
            state.copy(
                draftRecipeState = state.draftRecipeState.copy(
                    ingredients = state.draftRecipeState.ingredients.filterNot { it.id == id },
                    errorMessage = null
                )
            )
        }
    }

    fun saveDraftRecipe() {
        val draft = _uiState.value.draftRecipeState
        val fixedCost = draft.fixedCostText.toLongOrNull() ?: -1L
        val parsedIngredients = draft.ingredients.map { row ->
            RecipeIngredient(
                key = DeterministicEngine.normalizeIngredientKey(row.name),
                displayName = row.name.trim(),
                category = row.category,
                gramsPerPortion = row.gramsText.replace(',', '.').toDoubleOrNull() ?: 0.0
            )
        }
        val validationError = DeterministicEngine.validateRecipeDraft(
            menuName = draft.menuName,
            fixedCost = fixedCost,
            ingredients = parsedIngredients
        )
        if (validationError != null) {
            _uiState.update {
                it.copy(draftRecipeState = it.draftRecipeState.copy(errorMessage = validationError))
            }
            return
        }
        val recipeId = draft.editingRecipeId ?: "recipe_${UUID.randomUUID().toString().take(8)}"
        val recipe = Recipe(
            id = recipeId,
            menuName = draft.menuName.trim(),
            fixedCostPerPortion = fixedCost,
            ingredients = parsedIngredients
        )
        viewModelScope.launch {
            recipeRepo.save(recipe, isAiCreated = draft.isAiGenerated)
            appendTrace(
                "save_recipe",
                AutonomyLevel.L2,
                TraceStatus.OK,
                "Resep \"${recipe.menuName}\" disimpan pemilik",
                "${recipe.ingredients.size} bahan • biaya tetap Rp${recipe.fixedCostPerPortion}/porsi. Siap dipakai di pesanan 1 kalimat."
            )
            _uiState.update {
                it.copy(
                    draftRecipeState = DraftRecipeState(),
                    snackbarMessage = "Menu \"${recipe.menuName}\" tersimpan & siap dipesan!"
                )
            }
        }
    }

    fun deleteRecipe(recipe: Recipe) {
        if (_uiState.value.recipes.size <= 1) {
            _uiState.update { it.copy(snackbarMessage = "Minimal harus ada 1 menu tersimpan.") }
            return
        }
        viewModelScope.launch {
            recipeRepo.delete(recipe.id)
            _uiState.update { it.copy(snackbarMessage = "Menu \"${recipe.menuName}\" dihapus.") }
        }
    }

    fun orderRecipeQuickly(recipe: Recipe, portions: Int = 150) {
        val prompt = "Besok $portions ${recipe.menuName}, antar sebelum jam 06.00."
        _uiState.update { it.copy(orderPromptText = prompt, shoppingListText = null) }
        executeDeterministicRun(
            rawOrderText = prompt,
            scenario = _uiState.value.selectedScenario,
            appliedRescueIds = emptySet(),
            preserveNotice = false
        )
    }

    private fun persistOrderRecord(run: ProcurementRun, status: ApprovalStatus) {
        val dateStr = SimpleDateFormat("dd MMM • HH.mm", Locale("id", "ID")).format(Date())
        val purchased = run.items.map { item ->
            PurchasedIngredient(
                name = item.ingredientName,
                quantityText = DeterministicEngine.formatQtyPlain(item.quantityKg, item.unitLabel),
                storeName = item.storeName,
                subtotal = item.lineSubtotal,
                formatNote = item.purchaseFormatNote
            )
        }
        val record = OrderRecord(
            id = "ord_${UUID.randomUUID().toString().take(8)}",
            idempotencyKey = run.idempotencyKey,
            createdAtMillis = System.currentTimeMillis(),
            dateLabel = dateStr,
            menuName = run.menuName,
            portions = run.portions,
            storesSummary = run.items.map { it.storeName }.distinct().joinToString(", "),
            totalSpend = run.totalSpend,
            costPerPortion = run.breakdown.totalCostPerPortion,
            costRatioPercent = (run.breakdown.costRatio * 1000).roundToInt() / 10.0,
            status = status,
            cartHashShort = run.cartHash.take(8),
            scenarioLabel = "${run.scenario.code} • ${run.scenario.title}",
            purchasedItems = purchased
        )
        viewModelScope.launch { orderRepo.save(record) }
    }

    fun updateManualReplyText(text: String) {
        _uiState.update { it.copy(manualReplyState = it.manualReplyState.copy(rawText = text)) }
    }

    fun parseManualReplyWithAi() {
        val raw = _uiState.value.manualReplyState.rawText.trim()
        if (raw.isEmpty()) return
        _uiState.update {
            it.copy(manualReplyState = it.manualReplyState.copy(isLoading = true, error = null, warning = null, summary = null))
        }
        viewModelScope.launch {
            val (localInjected, localWarn) = DeterministicEngine.detectPromptInjection(raw)
            when (val res = aiService.parseQuoteReply(raw)) {
                is AiResult.Success -> {
                    val data = res.data
                    val flagged = localInjected || data.securityFlag
                    val summary = "Harga: Rp${"%,d".format(data.unitPrice).replace(',', '.')}/kg • " +
                        "Ongkir: Rp${"%,d".format(data.shippingFee).replace(',', '.')} • " +
                        "Stok: ${formatKg(data.availableKg)} kg • " +
                        "Kirim: ${formatHour(data.deliveryHour)}"
                    appendTrace(
                        "parse_quote_reply (manual)",
                        AutonomyLevel.L0,
                        if (flagged) TraceStatus.BLOCKED else TraceStatus.OK,
                        if (flagged) "Instruksi berbahaya ditandai Gemini" else "Balasan WA dirapikan Gemini",
                        "Model: ${res.modelUsed} • $summary"
                    )
                    _uiState.update {
                        it.copy(
                            manualReplyState = it.manualReplyState.copy(
                                isLoading = false,
                                summary = summary,
                                warning = if (flagged) (localWarn ?: "Instruksi tersembunyi terdeteksi & diblokir sebagai data pasif.") else null,
                                usedModel = res.modelUsed
                            )
                        )
                    }
                }
                is AiResult.Error -> {
                    val fallback = DeterministicEngine.parseInformalReply(raw)
                    val summary = if (fallback.isNotEmpty()) {
                        fallback.entries.filter { it.key != "securityWarning" }.joinToString(" • ") { "${it.key}: ${it.value}" }
                    } else null
                    _uiState.update {
                        it.copy(
                            manualReplyState = it.manualReplyState.copy(
                                isLoading = false,
                                summary = summary,
                                warning = localWarn,
                                error = "AI Logic: ${res.message}"
                            )
                        )
                    }
                }
            }
        }
    }

    fun requestAiRecommendation() {
        val state = _uiState.value
        val run = state.activeRun
        val prompt = if (run != null) {
            "Analisis singkat usaha ${state.profile.businessName}: pesanan ${run.portions} ${run.menuName}, " +
                "modal saat ini Rp${run.breakdown.totalCostPerPortion}/porsi " +
                "(${"%.1f".format(run.breakdown.costRatio * 100)}% dari harga jual Rp${run.breakdown.sellPricePerPortion}), " +
                "batas maksimal ${(state.profile.maxCostRatio * 100).toInt()}%, " +
                "total belanja Rp${run.totalSpend}. Berikan 2 kalimat saran praktis untuk menjaga margin."
        } else {
            "Berikan 2 kalimat tips singkat pengadaan harian untuk pemilik warung makan agar margin tetap di atas 30%."
        }

        _uiState.update { it.copy(aiInsightStreaming = true, aiInsightError = null, aiInsightText = "") }
        viewModelScope.launch {
            val result = aiService.streamAdvice(prompt) { partial ->
                _uiState.update { it.copy(aiInsightText = partial) }
            }
            when (result) {
                is AiResult.Success -> {
                    _uiState.update { it.copy(aiInsightStreaming = false, aiInsightText = result.data) }
                }
                is AiResult.Error -> {
                    _uiState.update {
                        it.copy(
                            aiInsightStreaming = false,
                            aiInsightText = null,
                            aiInsightError = result.message
                        )
                    }
                }
            }
        }
    }

    fun buildWhatsAppQuoteUri(store: StoreProfile, message: String): Uri {
        val encoded = Uri.encode(message)
        return Uri.parse("https://wa.me/${store.phoneWa}?text=$encoded")
    }

    fun buildQuoteMessageFor(item: BasketItem): String {
        val qtyText = DeterministicEngine.formatQtyPlain(item.quantityKg, item.unitLabel)
        return "Halo ${item.storeName}, saya dari ${_uiState.value.profile.businessName}. " +
            "Mohon konfirmasi stok & harga $qtyText ${item.ingredientName} " +
            "untuk kirim besok sebelum jam ${formatHour(item.deliveryHour)}. Terima kasih."
    }

    private fun appendTrace(tool: String, level: AutonomyLevel, status: TraceStatus, summary: String, detail: String) {
        val step = AgentTraceStep(
            id = UUID.randomUUID().toString(),
            toolName = tool,
            level = level,
            status = status,
            summary = summary,
            detail = detail,
            timestamp = nowTimeString()
        )
        _uiState.update { it.copy(traceSteps = listOf(step) + it.traceSteps) }
    }

    private fun nowTimeString(): String =
        SimpleDateFormat("HH:mm", Locale.getDefault()).format(Date())

    private fun formatKg(kg: Double): String =
        if (kg % 1.0 == 0.0) kg.toInt().toString() else "%.1f".format(kg)

    private fun formatHour(hour: Double): String {
        val h = hour.toInt()
        val m = ((hour - h) * 60).roundToInt()
        return "%02d.%02d".format(h, m)
    }
}
