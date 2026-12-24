import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../data/ai_procurement_service.dart';
import '../data/jinawi_storage.dart';
import '../data/mock_store_simulator.dart';
import '../data/telegram_channel_adapter.dart';
import '../domain/deterministic_engine.dart';
import '../domain/models.dart';
import '../domain/policy_engine.dart';
import 'components/formatters.dart';

class ManualReplyParseState {
  final bool isLoading;
  final String rawText;
  final String? summary;
  final String? warning;
  final String? error;
  final String? usedModel;

  const ManualReplyParseState({
    this.isLoading = false,
    this.rawText = 'Ayam 38rb/kg sisa 10kg ongkir 4rb krm 05.30',
    this.summary,
    this.warning,
    this.error,
    this.usedModel,
  });

  ManualReplyParseState copyWith({
    bool? isLoading,
    String? rawText,
    String? summary,
    bool clearSummary = false,
    String? warning,
    bool clearWarning = false,
    String? error,
    bool clearError = false,
    String? usedModel,
  }) {
    return ManualReplyParseState(
      isLoading: isLoading ?? this.isLoading,
      rawText: rawText ?? this.rawText,
      summary: clearSummary ? null : (summary ?? this.summary),
      warning: clearWarning ? null : (warning ?? this.warning),
      error: clearError ? null : (error ?? this.error),
      usedModel: usedModel ?? this.usedModel,
    );
  }
}

class DraftIngredientRow {
  final String id;
  final String name;
  final IngredientCategory category;
  final String gramsText;

  const DraftIngredientRow({
    required this.id,
    this.name = '',
    this.category = IngredientCategory.lainnya,
    this.gramsText = '50',
  });

  String get normalizedKey => DeterministicEngine.normalizeIngredientKey(name);
  bool get hasPriceBandRef =>
      DeterministicEngine.hasReferencePriceBand(normalizedKey);

  DraftIngredientRow copyWith({
    String? name,
    IngredientCategory? category,
    String? gramsText,
  }) {
    return DraftIngredientRow(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      gramsText: gramsText ?? this.gramsText,
    );
  }
}

class DraftRecipeState {
  final String promptInput;
  final bool isDrafting;
  final bool isEditorVisible;
  final String? editingRecipeId;
  final String menuName;
  final String fixedCostText;
  final List<DraftIngredientRow> ingredients;
  final bool isAiGenerated;
  final String? modelUsed;
  final String? aiNote;
  final String? errorMessage;

  const DraftRecipeState({
    this.promptInput = '',
    this.isDrafting = false,
    this.isEditorVisible = false,
    this.editingRecipeId,
    this.menuName = '',
    this.fixedCostText = '1500',
    this.ingredients = const [],
    this.isAiGenerated = false,
    this.modelUsed,
    this.aiNote,
    this.errorMessage,
  });

  DraftRecipeState copyWith({
    String? promptInput,
    bool? isDrafting,
    bool? isEditorVisible,
    String? editingRecipeId,
    bool clearEditingId = false,
    String? menuName,
    String? fixedCostText,
    List<DraftIngredientRow>? ingredients,
    bool? isAiGenerated,
    String? modelUsed,
    String? aiNote,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DraftRecipeState(
      promptInput: promptInput ?? this.promptInput,
      isDrafting: isDrafting ?? this.isDrafting,
      isEditorVisible: isEditorVisible ?? this.isEditorVisible,
      editingRecipeId:
          clearEditingId ? null : (editingRecipeId ?? this.editingRecipeId),
      menuName: menuName ?? this.menuName,
      fixedCostText: fixedCostText ?? this.fixedCostText,
      ingredients: ingredients ?? this.ingredients,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      modelUsed: modelUsed ?? this.modelUsed,
      aiNote: aiNote ?? this.aiNote,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class JinawiController extends ChangeNotifier {
  final JinawiStorage _storage = JinawiStorage();
  final AiProcurementService _aiService = AiProcurementService();
  final PolicyEngine policy = PolicyEngine(
    registeredPhones: MockStoreSimulator.stores.map((s) => s.phoneWa),
  );
  int _idCounter = 1;

  bool darkTheme = false;
  String language = 'Bahasa Indonesia';
  bool notificationsEnabled = true;
  BusinessProfile profile = const BusinessProfile();
  List<Recipe> recipes = List<Recipe>.from(MockStoreSimulator.defaultRecipes);
  List<IngredientCatalogItem> catalog =
      List<IngredientCatalogItem>.from(MockStoreSimulator.catalogItems);
  IngredientCategory? selectedCategory;
  String searchQuery = '';
  String orderPromptText = '';
  ScenarioType selectedScenario = ScenarioType.aNormal;
  ProcurementRun? activeRun;
  bool isAgentRunning = false;
  String? agentError;
  List<AgentTraceStep> traceSteps = [];
  List<OrderRecord> orderHistory = MockStoreSimulator.seedOrders;
  List<NotificationItem> notifications =
      List<NotificationItem>.from(MockStoreSimulator.seedNotifications);
  AnalyticsRange selectedAnalyticsRange = AnalyticsRange.days7;
  bool aiInsightStreaming = false;
  String? aiInsightText;
  String? aiInsightError;
  ManualReplyParseState manualReplyState = const ManualReplyParseState();
  DraftRecipeState draftRecipeState = const DraftRecipeState();
  String? shoppingListText;
  String? snackbarMessage;

  JinawiController() {
    _executeDeterministicRun(
      rawOrderText:
          'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.',
      scenario: ScenarioType.aNormal,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
    _hydrateFromStorage();
  }

  String _nextId(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  Future<void> _hydrateFromStorage() async {
    try {
      final stored = await _storage.loadPrefs();
      final savedOrders = await _storage.loadOrders();
      final savedRecipes = await _storage.loadRecipes();

      darkTheme = stored.darkTheme;
      language = stored.language;
      notificationsEnabled = stored.notificationsEnabled;
      profile = profile.copyWith(
        ownerName: stored.ownerName,
        businessName: stored.businessName,
        sellPricePerPortion: stored.sellPrice,
        maxCostRatio: stored.maxCostRatio,
        dailySpendCap: stored.dailySpendCap,
        whatsappMode: stored.whatsappMode,
      );
      orderHistory = savedOrders;
      if (savedRecipes.isNotEmpty) {
        recipes = savedRecipes;
      }
      notifyListeners();
    } catch (_) {
      // Keep default seeded state cleanly if storage is unavailable (e.g., unit tests).
    }
  }

  int get unreadCount => notifications.where((e) => e.isUnread).length;

  AnalyticsSnapshot get analyticsSnapshot {
    final liveMarginPct = activeRun != null
        ? ((1.0 - activeRun!.breakdown.costRatio) * 100).round().clamp(5, 80)
        : 32;
    final base =
        MockStoreSimulator.analyticsFor(selectedAnalyticsRange, liveMarginPct);
    if (aiInsightText != null && aiInsightText!.trim().isNotEmpty) {
      return base.copyWith(aiTipBody: aiInsightText);
    }
    return base;
  }

  List<IngredientCatalogItem> get filteredCatalog {
    final q = searchQuery.trim().toLowerCase();
    return catalog.where((item) {
      final catOk = selectedCategory == null || item.category == selectedCategory;
      final queryOk = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.category.label.toLowerCase().contains(q) ||
          item.bestStoreName.toLowerCase().contains(q);
      return catOk && queryOk;
    }).toList();
  }

  void updateOrderPrompt(String text) {
    orderPromptText = text;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void selectCategory(IngredientCategory? category) {
    selectedCategory = selectedCategory == category ? null : category;
    notifyListeners();
  }

  void selectAnalyticsRange(AnalyticsRange range) {
    selectedAnalyticsRange = range;
    notifyListeners();
  }

  void selectScenario(ScenarioType scenario) {
    selectedScenario = scenario;
    final text = activeRun?.rawOrderText ??
        'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.';
    _executeDeterministicRun(
      rawOrderText: text,
      scenario: scenario,
      appliedRescueIds: const {},
      preserveNotice: true,
    );
  }

  void clearSnackbar() {
    if (snackbarMessage != null) {
      snackbarMessage = null;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    notifications = notifications.map((e) => e.copyWith(isUnread: false)).toList();
    notifyListeners();
  }

  void markNotificationRead(String id) {
    notifications = notifications
        .map((n) => n.id == id ? n.copyWith(isUnread: false) : n)
        .toList();
    notifyListeners();
  }

  Future<void> setDarkTheme(bool enabled) async {
    darkTheme = enabled;
    notifyListeners();
    await _storage.setDarkTheme(enabled);
  }

  Future<void> setLanguage(String lang) async {
    language = lang;
    notifyListeners();
    await _storage.setLanguage(lang);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled = enabled;
    notifyListeners();
    await _storage.setNotificationsEnabled(enabled);
  }

  Future<void> updateBusinessSettings({
    required String ownerName,
    required String businessName,
    required int sellPrice,
    required double maxCostRatio,
    required int dailySpendCap,
    required WhatsAppMode whatsappMode,
  }) async {
    final cleanOwner =
        ownerName.trim().isEmpty ? 'Budi Santoso' : ownerName.trim();
    final cleanBiz = businessName.trim().isEmpty
        ? 'Warung Nasi Sari Rasa'
        : businessName.trim();
    final cleanPrice = sellPrice.clamp(5000, 200000);
    final cleanRatio = maxCostRatio.clamp(0.20, 0.80);
    final cleanCap = dailySpendCap.clamp(200000, 50000000);

    profile = profile.copyWith(
      ownerName: cleanOwner,
      businessName: cleanBiz,
      sellPricePerPortion: cleanPrice,
      maxCostRatio: cleanRatio,
      dailySpendCap: cleanCap,
      whatsappMode: whatsappMode,
    );
    await _storage.updateBusinessSettings(
      ownerName: cleanOwner,
      businessName: cleanBiz,
      sellPrice: cleanPrice,
      maxCostRatio: cleanRatio,
      dailySpendCap: cleanCap,
      whatsappMode: whatsappMode,
    );

    if (activeRun != null) {
      _executeDeterministicRun(
        rawOrderText: activeRun!.rawOrderText,
        scenario: selectedScenario,
        appliedRescueIds: const {},
        preserveNotice: true,
      );
    }
    snackbarMessage = 'Pengaturan usaha tersimpan & kebijakan diperbarui.';
    notifyListeners();
  }

  void updatePriorityWeights(
    double price,
    double shipping,
    double time,
    double reliability,
  ) {
    profile = profile.copyWith(
      weights: PriorityWeights(
        priceWeight: price.clamp(0.0, 1.0),
        shippingWeight: shipping.clamp(0.0, 1.0),
        deliveryTimeWeight: time.clamp(0.0, 1.0),
        reliabilityWeight: reliability.clamp(0.0, 1.0),
      ),
    );
    if (activeRun != null) {
      _executeDeterministicRun(
        rawOrderText: activeRun!.rawOrderText,
        scenario: selectedScenario,
        appliedRescueIds: activeRun!.appliedRescueIds,
        preserveNotice: false,
      );
    } else {
      notifyListeners();
    }
  }

  Future<void> runProcurementFromPrompt([String? customText]) async {
    final raw = (customText ?? orderPromptText).trim();
    final query = raw.isEmpty
        ? 'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.'
        : raw;

    orderPromptText = query;
    isAgentRunning = true;
    agentError = null;
    notifyListeners();

    String? aiNote;
    final aiParsed = await _aiService.parseOrder(query);
    switch (aiParsed) {
      case AiSuccess<ParsedOrderAi>(:final data, :final modelUsed):
        final rebuilt =
            'Besok ${data.portions} ${data.menuKeyword}, antar sebelum jam ${data.deadlineHour.floor().toString().padLeft(2, '0')}.00';
        aiNote =
            'Gemini ($modelUsed): ${data.note.trim().isEmpty ? rebuilt : data.note}';
        break;
      case AiError<ParsedOrderAi>(:final message):
        aiNote = '$message • memakai parser deterministik.';
        break;
    }

    _executeDeterministicRun(
      rawOrderText: query,
      scenario: selectedScenario,
      appliedRescueIds: const {},
      preserveNotice: true,
      aiParserNote: aiNote,
    );
    isAgentRunning = false;
    notifyListeners();
  }

  void _executeDeterministicRun({
    required String rawOrderText,
    required ScenarioType scenario,
    required Set<String> appliedRescueIds,
    required bool preserveNotice,
    String? aiParserNote,
    bool preserveGate1 = false,
    Map<String, String>? formatOverrides,
  }) {
    final previousRun = activeRun;
    final nowTime = _nowTimeString();
    final trace = <AgentTraceStep>[];

    void addTrace(
      String tool,
      AutonomyLevel level,
      TraceStatus status,
      String summary,
      String detail,
    ) {
      trace.add(
        AgentTraceStep(
          id: _nextId('tr'),
          toolName: tool,
          level: level,
          status: status,
          summary: summary,
          detail: detail,
          timestamp: nowTime,
        ),
      );
    }

    // 1. parse_order (L0)
    final (recipe, portions, deadlineHour) =
        DeterministicEngine.parseOrderDeterministic(rawOrderText, recipes);
    addTrace(
      'parse_order',
      AutonomyLevel.l0,
      TraceStatus.ok,
      '$portions porsi • ${recipe.menuName}',
      aiParserNote ??
          'Batas antar ${formatHour(deadlineHour)} dari teks: "$rawOrderText".',
    );

    // 2. expand_to_ingredients (L0)
    final needs = recipe.ingredients.map((ing) {
      final adjustedGrams =
          (ing.key == 'ayam' && appliedRescueIds.contains('opt_chicken_70g'))
              ? 70.0
              : ing.gramsPerPortion;
      final kg = (adjustedGrams * portions) / 1000.0;
      return IngredientNeed(
        key: ing.key,
        name: ing.displayName,
        category: ing.category,
        quantityKg: kg,
      );
    }).toList();
    addTrace(
      'expand_to_ingredients',
      AutonomyLevel.l0,
      TraceStatus.ok,
      '${needs.length} bahan dihitung dari resep',
      needs.map((n) => '${n.name} ${formatKg(n.quantityKg)}').join(' • '),
    );

    // 3. fetch_reference_prices (L0)
    final bands = MockStoreSimulator.referencePriceBands(scenario);
    addTrace(
      'fetch_reference_prices',
      AutonomyLevel.l0,
      scenario == ScenarioType.dNoRefPrice ? TraceStatus.warn : TraceStatus.ok,
      scenario == ScenarioType.dNoRefPrice
          ? 'Rujukan kosong — tidak menilai kewajaran'
          : 'Pita harga rujukan dimuat',
      scenario == ScenarioType.dNoRefPrice
          ? 'API rujukan gagal dan cache kosong. Penawaran tetap dibandingkan tanpa menebak pita.'
          : bands.values
              .map((b) =>
                  '${b.ingredientName}: Rp${b.minPrice ~/ 1000}rb–${b.maxPrice ~/ 1000}rb')
              .join(' • '),
    );

    // 4. request_quotes & parse_quote_reply
    final quotes = MockStoreSimulator.generateQuotes(
      needs: needs,
      priceBands: bands,
      deadlineHour: deadlineHour,
      weights: profile.weights,
      scenario: scenario,
    );
    final availableStoreIds = quotes.map((q) => q.store.id).toSet().toList();
    var defaultRecommended = ['pak_joko', 'toko_berkah', 'toko_murah']
        .where(availableStoreIds.contains)
        .toSet();
    if (defaultRecommended.isEmpty) {
      defaultRecommended = availableStoreIds.take(3).toSet();
    }

    Set<String> effectiveSelectedStores;
    if (preserveGate1 && previousRun != null) {
      final kept = previousRun.selectedStoreIds
          .where(availableStoreIds.contains)
          .toSet();
      effectiveSelectedStores = kept.isEmpty ? defaultRecommended : kept;
    } else {
      effectiveSelectedStores = defaultRecommended;
    }

    final effectiveGate1Approved =
        preserveGate1 && (previousRun?.gate1Approved ?? false);
    final effectiveTranscript =
        effectiveGate1Approved ? previousRun!.chatTranscript : <StoreChatMessage>[];
    final effectiveChannelCode = effectiveGate1Approved
        ? previousRun!.activeChannelCode
        : profile.whatsappMode.code;
    final effectiveFallbackNotice =
        effectiveGate1Approved ? previousRun!.channelFallbackNotice : null;

    if (effectiveGate1Approved) {
      addTrace(
        'request_quotes',
        AutonomyLevel.l1,
        TraceStatus.ok,
        'Menghubungi ${effectiveSelectedStores.length} toko ($effectiveChannelCode)',
        '${quotes.length} penawaran diterima (non-binding inquiry — belum memesan).',
      );
    } else {
      addTrace(
        'recommend_stores (G1)',
        AutonomyLevel.l0,
        TraceStatus.needsApproval,
        'Rekomendasi ${defaultRecommended.length} toko menunggu Gerbang 1',
        'Pilih toko yang boleh dihubungi agen sebelum mengirim pertanyaan harga.',
      );
    }

    final injectedQuotes = quotes.where((q) => q.hasInjectionAttempt).toList();
    if (injectedQuotes.isNotEmpty) {
      addTrace(
        'parse_quote_reply',
        AutonomyLevel.l0,
        TraceStatus.blocked,
        '${injectedQuotes.length} balasan mencurigakan diblokir',
        injectedQuotes
            .map((q) => '${q.store.name}: ${q.injectionNote}')
            .join('\n'),
      );
    } else {
      addTrace(
        'parse_quote_reply',
        AutonomyLevel.l0,
        TraceStatus.ok,
        'Seluruh balasan diperlakukan sebagai data',
        'Tidak ditemukan instruksi tersembunyi pada teks balasan toko.',
      );
    }

    // 5. compute_landed_cost + check_price_band
    final aboveBandCount =
        quotes.where((q) => q.priceBandStatus == PriceBandStatus.aboveBand).length;
    addTrace(
      'compute_landed_cost + check_price_band',
      AutonomyLevel.l0,
      (aboveBandCount > 0 || scenario == ScenarioType.dNoRefPrice)
          ? TraceStatus.warn
          : TraceStatus.ok,
      scenario == ScenarioType.dNoRefPrice
          ? 'Tidak dapat menilai pita harga'
          : '$aboveBandCount penawaran di atas pita',
      'Ongkir, jam antar (batas ${formatHour(deadlineHour)}), dan keandalan toko dihitung secara deterministik.',
    );

    // 6. negotiate_counter
    final pakJokoAyam = quotes
        .where((q) => q.store.id == 'pak_joko' && q.ingredientKey == 'ayam')
        .firstOrNull;
    final negotiations = pakJokoAyam != null
        ? [
            DeterministicEngine.negotiateCounter(
              store: pakJokoAyam.store,
              ingredientName: pakJokoAyam.ingredientName,
              currentPrice: pakJokoAyam.unitPrice,
              targetPrice: 38000,
              band: bands['ayam'],
              round: 1,
              maxRounds: profile.maxCounterRounds,
            )
          ]
        : <NegotiationRound>[];
    if (negotiations.isNotEmpty) {
      final neg = negotiations.first;
      addTrace(
        'negotiate_counter',
        AutonomyLevel.l1,
        TraceStatus.ok,
        'Tawar putaran ${neg.round}/${neg.maxRounds} ke ${neg.storeName}',
        'Ajukan Rp${neg.counterOfferPrice ~/ 1000}rb/kg • ${neg.replyNote}',
      );
    }

    // 7. build_basket + purchase format options
    final effectiveFormatOverrides = formatOverrides ??
        (preserveGate1 && previousRun != null
            ? previousRun.purchaseFormatOverrides
            : const <String, String>{});
    var basketItems = DeterministicEngine.buildOptimalBasket(
      needs: needs,
      quotes: quotes,
      deadlineHour: deadlineHour,
      weights: profile.weights,
    );
    basketItems = DeterministicEngine.applyPurchaseFormatOptions(
      basketItems,
      effectiveFormatOverrides,
    );

    if (appliedRescueIds.contains('opt_sambal_mix')) {
      basketItems = basketItems.expand((item) {
        if (item.ingredientKey == 'cabai_rawit') {
          final halfKg = item.quantityKg / 2.0;
          final rawitLine = item.copyWith(
            quantityKg: halfKg,
            lineSubtotal: (halfKg * item.unitPrice).round(),
          );
          final keritingLine = item.copyWith(
            ingredientKey: 'cabai_keriting',
            ingredientName: 'Cabai Keriting',
            quantityKg: halfKg,
            unitPrice: 45000,
            shippingFee: 0,
            lineSubtotal: (halfKg * 45000).round(),
          );
          return [rawitLine, keritingLine];
        }
        return [item];
      }).toList();
    }

    final totalSpend =
        basketItems.fold<int>(0, (sum, e) => sum + e.lineTotalWithShipping);
    final exceedsCap = totalSpend > profile.dailySpendCap;
    final storeCount = basketItems.map((e) => e.storeId).toSet().length;
    addTrace(
      'build_basket',
      AutonomyLevel.l1,
      (exceedsCap || scenario == ScenarioType.bLowStock)
          ? TraceStatus.warn
          : TraceStatus.ok,
      'Keranjang dipecah ke $storeCount toko • ${formatRupiah(totalSpend)}',
      exceedsCap
          ? 'PERINGATAN: Melebihi plafon belanja harian!'
          : (scenario == ScenarioType.bLowStock
              ? 'Rencana ulang: Toko Berkah hanya 8 kg ayam, sisa diambil dari Pak Joko.'
              : 'Di bawah plafon belanja harian.'),
    );

    // 8. compute_portion_cost & propose_rescue_options
    final effectiveSellPrice = appliedRescueIds.contains('opt_price_up')
        ? profile.sellPricePerPortion + 1000
        : profile.sellPricePerPortion;

    final baseNeeds = recipe.ingredients
        .map((ing) => IngredientNeed(
              key: ing.key,
              name: ing.displayName,
              category: ing.category,
              quantityKg: (ing.gramsPerPortion * portions) / 1000.0,
            ))
        .toList();
    final baseBasket = DeterministicEngine.buildOptimalBasket(
      needs: baseNeeds,
      quotes: quotes,
      deadlineHour: deadlineHour,
      weights: profile.weights,
    );
    final baseBreakdown = DeterministicEngine.computePortionCost(
      items: baseBasket,
      portions: portions,
      fixedCostPerPortion: recipe.fixedCostPerPortion,
      sellPricePerPortion: profile.sellPricePerPortion,
      maxCostRatio: profile.maxCostRatio,
    );
    final (rescueOptions, rescueCombos) =
        DeterministicEngine.proposeRescueOptions(
      breakdown: baseBreakdown,
      portions: portions,
      menuName: recipe.menuName,
    );

    final currentBreakdown = DeterministicEngine.computePortionCost(
      items: basketItems,
      portions: portions,
      fixedCostPerPortion: recipe.fixedCostPerPortion,
      sellPricePerPortion: effectiveSellPrice,
      maxCostRatio: profile.maxCostRatio,
    );

    addTrace(
      'compute_portion_cost',
      AutonomyLevel.l0,
      currentBreakdown.isOverLimit ? TraceStatus.warn : TraceStatus.ok,
      'Modal ${formatRupiah(currentBreakdown.totalCostPerPortion)}/porsi (${formatPercent(currentBreakdown.costRatio)})',
      currentBreakdown.isOverLimit
          ? 'Melewati batas ${(profile.maxCostRatio * 100).round()}%. Menyiapkan 3 opsi penyelamatan margin.'
          : 'Aman di dalam batas rasio modal ${(profile.maxCostRatio * 100).round()}%.',
    );

    final includesL2 = appliedRescueIds.any(
      (id) => id == 'opt_sambal_mix' || id == 'opt_chicken_70g',
    );
    final cartHash = DeterministicEngine.computeCartHash(
      items: basketItems,
      portions: portions,
      sellPrice: effectiveSellPrice,
      appliedRescueIds: appliedRescueIds,
    );

    addTrace(
      'approval_gate (G2)',
      AutonomyLevel.l2,
      TraceStatus.needsApproval,
      'Menunggu Setujui G2 pemilik • Hash ${cartHash.substring(0, 8)}',
      includesL2
          ? 'Termasuk perubahan resep (L2). Tidak ada pesanan final terkirim sebelum Anda menekan Setujui G2.'
          : 'Persetujuan terikat pada hash keranjang ini. Mengubah keranjang membatalkan persetujuan lama.',
    );

    activeRun = ProcurementRun(
      runId: _nextId('run'),
      idempotencyKey: 'idem_${cartHash.substring(0, 12)}',
      rawOrderText: rawOrderText,
      menuName: recipe.menuName,
      portions: portions,
      deadlineHour: deadlineHour,
      scenario: scenario,
      priceBands: bands,
      needs: needs,
      quotes: quotes,
      negotiations: negotiations,
      items: basketItems,
      totalSpend: totalSpend,
      exceedsDailyCap: exceedsCap,
      breakdown: currentBreakdown,
      rescueOptions: rescueOptions,
      rescueCombos: rescueCombos,
      appliedRescueIds: appliedRescueIds,
      cartHash: cartHash,
      approvalStatus: ApprovalStatus.draft,
      includesRecipeChangeL2: includesL2,
      recommendedStoreIds: defaultRecommended,
      selectedStoreIds: effectiveSelectedStores,
      gate1Approved: effectiveGate1Approved,
      chatTranscript: effectiveTranscript,
      activeChannelCode: effectiveChannelCode,
      channelFallbackNotice: effectiveFallbackNotice,
      purchaseFormatOverrides: effectiveFormatOverrides,
    );

    traceSteps = trace.reversed.toList();

    if (preserveNotice && scenario == ScenarioType.ePromptInjection) {
      snackbarMessage =
          'Skenario E aktif: instruksi berbahaya pada balasan toko diblokir!';
    } else if (preserveNotice && scenario == ScenarioType.bLowStock) {
      snackbarMessage =
          'Skenario B aktif: keranjang dipecah otomatis karena stok terbatas.';
    } else if (preserveNotice && scenario == ScenarioType.dNoRefPrice) {
      snackbarMessage =
          'Skenario D aktif: rujukan harga kosong — kewajaran tidak ditebak.';
    }
    notifyListeners();
  }

  void toggleStoreForGate1(String storeId) {
    final run = activeRun;
    if (run == null) return;
    final nextSelected = Set<String>.from(run.selectedStoreIds);
    if (nextSelected.contains(storeId)) {
      if (nextSelected.length <= 1) {
        snackbarMessage = 'Minimal pilih 1 toko untuk dihubungi agen.';
        notifyListeners();
        return;
      }
      nextSelected.remove(storeId);
    } else {
      nextSelected.add(storeId);
    }

    final resetGate1 = run.gate1Approved;
    activeRun = run.copyWith(
      selectedStoreIds: nextSelected,
      gate1Approved: resetGate1 ? false : run.gate1Approved,
      chatTranscript: resetGate1 ? const [] : run.chatTranscript,
      clearFallbackNotice: resetGate1,
    );
    if (resetGate1) {
      snackbarMessage = 'Pilihan toko berubah — konfirmasi Gerbang 1 lagi.';
    }
    notifyListeners();
  }

  Future<void> approveGate1AndChatStores() async {
    final run = activeRun;
    if (run == null) return;
    final selectedIds = run.selectedStoreIds.isEmpty
        ? run.recommendedStoreIds
        : run.selectedStoreIds;
    if (selectedIds.isEmpty) return;

    final channel = profile.whatsappMode;
    final now = _nowTimeString();
    final businessName = profile.businessName;
    final messages = <StoreChatMessage>[];

    final seenStoreIds = <String>{};
    final stores = <StoreProfile>[];
    for (final q in run.quotes) {
      if (selectedIds.contains(q.store.id) && seenStoreIds.add(q.store.id)) {
        stores.add(q.store);
      }
    }

    final needsSummary =
        run.needs.take(3).map((n) => '${n.name} ${formatKg(n.quantityKg)}').join(', ');

    for (final store in stores) {
      final storeQuotes =
          run.quotes.where((q) => q.store.id == store.id).toList();
      messages.add(
        StoreChatMessage(
          id: _nextId('msg'),
          storeId: store.id,
          storeName: store.name,
          fromAgent: true,
          isBindingOrder: false,
          text:
              'Halo ${store.name}, dari $businessName. Tanya stok, harga, & jam antar untuk $needsSummary (besok sebelum ${formatHour(run.deadlineHour)}). Ini baru tanya harga, belum memesan.',
          channelCode: channel.code,
          timestampLabel: now,
        ),
      );

      final leadQuote = storeQuotes.firstOrNull;
      final replyText = leadQuote != null
          ? (leadQuote.hasInjectionAttempt
              ? '${leadQuote.rawChatReply} [DIFILTER: instruksi diabaikan sebagai data]'
              : leadQuote.rawChatReply)
          : 'Stok siap untuk pengiriman besok sebelum ${formatHour(run.deadlineHour)}.';
      messages.add(
        StoreChatMessage(
          id: _nextId('msg'),
          storeId: store.id,
          storeName: store.name,
          fromAgent: false,
          isBindingOrder: false,
          text: replyText,
          channelCode: channel.code,
          timestampLabel: now,
        ),
      );

      final neg = run.negotiations
          .where((n) => n.storeName == store.name)
          .firstOrNull;
      if (neg != null) {
        messages.add(
          StoreChatMessage(
            id: _nextId('msg'),
            storeId: store.id,
            storeName: store.name,
            fromAgent: true,
            isBindingOrder: false,
            text:
                'Tawar putaran ${neg.round}/${neg.maxRounds}: bisa ${neg.ingredientName} di ${formatRupiah(neg.counterOfferPrice)}/kg? Pemilik akan konfirmasi akhir setelah total dihitung.',
            channelCode: channel.code,
            timestampLabel: now,
          ),
        );
        messages.add(
          StoreChatMessage(
            id: _nextId('msg'),
            storeId: store.id,
            storeName: store.name,
            fromAgent: false,
            isBindingOrder: false,
            text: '${neg.replyNote} Ditunggu konfirmasi jadinya ya.',
            channelCode: channel.code,
            timestampLabel: now,
          ),
        );
      }
    }

    String? initialNotice;
    if (channel == WhatsAppMode.telegram) {
      initialNotice = 'Mencoba mengirim pertanyaan lewat Telegram Bot API...';
    } else if (channel == WhatsAppMode.link) {
      initialNotice =
          'Mode tautan WhatsApp (wa.me) masih roadmap — memakai simulasi otomatis.';
    }

    _appendTrace(
      'gate1_contact_stores',
      AutonomyLevel.l1,
      TraceStatus.ok,
      'Gerbang 1 disetujui • hubungi ${stores.length} toko (${channel.code})',
      'Agen mengirim pertanyaan harga non-binding & membaca balasan sebagai DATA pasif. Belum ada pesanan final.',
    );

    activeRun = run.copyWith(
      gate1Approved: true,
      chatTranscript: messages,
      activeChannelCode: channel.code,
      channelFallbackNotice: initialNotice,
    );
    snackbarMessage =
        'Gerbang 1 disetujui! ${stores.length} toko dihubungi (belum memesan).';
    notifyListeners();

    if (channel == WhatsAppMode.telegram) {
      final sampleText =
          'Pertanyaan harga non-binding untuk ${run.portions} ${run.menuName}: $needsSummary';
      final result =
          await TelegramChannelAdapter.sendMessage(chatId: null, text: sampleText);
      final notice = switch (result) {
        SentTelegram(:final note) => note,
        FallbackToSim(:final reason) => reason,
      };
      if (activeRun != null) {
        activeRun = activeRun!.copyWith(channelFallbackNotice: notice);
        notifyListeners();
      }
    }
  }

  void toggleRescueOption(String optionId) {
    final run = activeRun;
    if (run == null) return;
    final nextSet = Set<String>.from(run.appliedRescueIds);
    if (!nextSet.add(optionId)) {
      nextSet.remove(optionId);
    }
    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: nextSet,
      preserveNotice: false,
      preserveGate1: true,
    );
    snackbarMessage = 'Keranjang berubah • hash persetujuan diperbarui.';
    notifyListeners();
  }

  void applyRescueCombo(List<String> optionIds) {
    final run = activeRun;
    if (run == null) return;
    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: optionIds.toSet(),
      preserveNotice: false,
      preserveGate1: true,
    );
    snackbarMessage =
        'Kombinasi penyelamatan diterapkan • tinjau Gerbang 2.';
    notifyListeners();
  }

  void selectPurchaseFormat(String ingredientKey, String optionId) {
    final run = activeRun;
    if (run == null) return;
    final nextOverrides = Map<String, String>.from(run.purchaseFormatOverrides);
    nextOverrides[ingredientKey] = optionId;

    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: run.appliedRescueIds,
      preserveNotice: false,
      preserveGate1: true,
      formatOverrides: nextOverrides,
    );
    final label = optionId == 'ayam_whole'
        ? 'Ayam utuh (ekor) dipilih — lebih hemat!'
        : 'Ayam potong (kg) dipilih — lebih praktis siap masak.';
    _appendTrace(
      'select_purchase_format',
      AutonomyLevel.l2,
      TraceStatus.ok,
      optionId == 'ayam_whole'
          ? 'Format bahan: Ayam Utuh'
          : 'Format bahan: Ayam Potong',
      '$label Total, margin, dan hash keranjang dihitung ulang otomatis.',
    );
    snackbarMessage = '$label Hash keranjang diperbarui.';
    notifyListeners();
  }

  Future<PolicyDecision> approveAndConfirmOrder() async {
    final run = activeRun;
    if (run == null) {
      return PolicyDecision.deny('Belum ada rencana belanja aktif.');
    }

    // Policy Engine Guard 1: Daily Spend Cap & L2 hash integrity
    final recomputedHash = DeterministicEngine.computeCartHash(
      items: run.items,
      portions: run.portions,
      sellPrice: run.breakdown.sellPricePerPortion,
      appliedRescueIds: run.appliedRescueIds,
    );
    final l2Decision = policy.checkL2Approval(
      run: run,
      approvedCartHash: recomputedHash,
      profile: profile,
    );
    if (!l2Decision.allowed) {
      _appendTrace(
        'confirm_order',
        AutonomyLevel.l2,
        TraceStatus.blocked,
        'Ditolak kebijakan: ${l2Decision.reason}',
        'PolicyEngine menolak eksekusi L2 sebelum melanggar batas plafon atau integritas keranjang.',
      );
      snackbarMessage = l2Decision.reason;
      notifyListeners();
      return l2Decision;
    }

    // Policy Engine Guard 2: Idempotency (no duplicate orders)
    if (!policy.tryAcquireConfirmOrder(run.idempotencyKey)) {
      final dup = PolicyDecision.deny(
        'Pesanan ini sudah dikirim sebelumnya (idempotensi aktif).',
      );
      _appendTrace(
        'confirm_order',
        AutonomyLevel.l2,
        TraceStatus.blocked,
        'Idempotensi aktif: pesanan ganda dicegah',
        'Key ${run.idempotencyKey} sudah pernah dieksekusi.',
      );
      snackbarMessage = dup.reason;
      notifyListeners();
      return dup;
    }

    final mismatch = DeterministicEngine.verifyConfirmation(
      basket: run.items,
      portions: run.portions,
      fixedCost: run.breakdown.fixedCostPerPortion,
      sellPrice: run.breakdown.sellPricePerPortion,
      maxCostRatio: profile.maxCostRatio,
      scenario: run.scenario,
    );

    if (mismatch != null) {
      _appendTrace(
        'verify_confirmation',
        AutonomyLevel.l0,
        TraceStatus.blocked,
        'Pesanan DITAHAN • konfirmasi toko berbeda',
        '${mismatch.storeName} mengonfirmasi ${mismatch.ingredientName} Rp${mismatch.confirmedUnitPrice ~/ 1000}rb/kg (sebelumnya Rp${mismatch.expectedUnitPrice ~/ 1000}rb/kg). Selisih Rp${mismatch.deltaRupiah}.',
      );
      activeRun = run.copyWith(
        approvalStatus: ApprovalStatus.mismatchHeld,
        mismatch: mismatch,
      );
      snackbarMessage =
          'Konfirmasi tidak cocok! Pesanan ditahan menunggu keputusan Anda.';
      notifyListeners();
      return PolicyDecision.deny(
        'Konfirmasi toko berbeda — pesanan ditahan menunggu keputusan pemilik.',
      );
    }

    final now = _nowTimeString();
    final channelCode = profile.whatsappMode.code;
    final groupedByStore = <String, List<BasketItem>>{};
    for (final item in run.items) {
      groupedByStore.putIfAbsent(item.storeId, () => []).add(item);
    }

    final bindingMessages = groupedByStore.values.map((storeItems) {
      final storeName = storeItems.first.storeName;
      final itemSummary = storeItems
          .map((it) =>
              '${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} ${it.ingredientName}')
          .join(', ');
      final subtotal =
          storeItems.fold<int>(0, (sum, e) => sum + e.lineTotalWithShipping);
      return StoreChatMessage(
        id: _nextId('msg'),
        storeId: storeItems.first.storeId,
        storeName: storeName,
        fromAgent: true,
        isBindingOrder: true,
        text:
            'PESANAN FINAL (G2 #${run.cartHash.substring(0, 8)}): Kami konfirmasi beli $itemSummary (total ${formatRupiah(subtotal)}) kirim besok sebelum ${formatHour(run.deadlineHour)}. Pembayaran langsung oleh pemilik.',
        channelCode: channelCode,
        timestampLabel: now,
      );
    }).toList();

    final confirmedRun = run.copyWith(
      approvalStatus: ApprovalStatus.confirmed,
      gate1Approved: true,
      chatTranscript: [...run.chatTranscript, ...bindingMessages],
    );
    final shoppingList = _generateShoppingListFor(confirmedRun);
    await _persistOrderRecord(confirmedRun, ApprovalStatus.confirmed);

    _appendTrace(
      'confirm_order + record_delivery (G2)',
      AutonomyLevel.l2,
      TraceStatus.ok,
      'Pesanan final terkonfirmasi & tercatat',
      'Hash ${run.cartHash.substring(0, 8)} cocok dengan balasan Ya dari toko. Pesan final dikirim ke ${bindingMessages.length} toko; pembayaran dilakukan langsung oleh pemilik.',
    );
    _appendTrace(
      'generate_shopping_list',
      AutonomyLevel.l0,
      TraceStatus.ok,
      'Daftar belanja checklist siap dibagikan',
      'Disusun 100% deterministik dari keranjang terkonfirmasi #${run.cartHash.substring(0, 8)}.',
    );

    final itemsPreview = run.items
        .map((it) =>
            '${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} ${it.ingredientName}')
        .join(', ');
    final newNotif = NotificationItem(
      id: _nextId('notif'),
      title: 'Pembelian bahan terkonfirmasi (G2)',
      subtitle: '$itemsPreview • Total ${formatRupiah(run.totalSpend)}',
      timeAgo: 'Baru saja',
      isUnread: true,
      category: 'Pesanan',
    );

    activeRun = confirmedRun;
    shoppingListText = shoppingList;
    notifications = [newNotif, ...notifications];
    snackbarMessage =
        'Gerbang 2 disetujui! Pesanan final tercatat & siap dibagikan.';
    notifyListeners();

    if (profile.whatsappMode == WhatsAppMode.telegram) {
      final summary =
          'Pesanan Final G2 #${run.cartHash.substring(0, 8)}: ${run.portions} ${run.menuName}, total ${formatRupiah(run.totalSpend)}';
      final result =
          await TelegramChannelAdapter.sendMessage(chatId: null, text: summary);
      final notice = switch (result) {
        SentTelegram(:final note) => note,
        FallbackToSim(:final reason) => reason,
      };
      if (activeRun != null) {
        activeRun = activeRun!.copyWith(channelFallbackNotice: notice);
        notifyListeners();
      }
    }
    return PolicyDecision.allow('Pesanan terkonfirmasi & tercatat.');
  }

  Future<void> rejectOrder() async {
    final run = activeRun;
    if (run == null) return;
    policy.releaseConfirmOrder(run.idempotencyKey);
    await _persistOrderRecord(run, ApprovalStatus.cancelled);
    _appendTrace(
      'reject_order (G2)',
      AutonomyLevel.l2,
      TraceStatus.warn,
      'Pesanan ditolak/dibatalkan pemilik',
      'Tidak ada pesanan final yang dikirim ke toko.',
    );
    activeRun = run.copyWith(
      approvalStatus: ApprovalStatus.cancelled,
      clearMismatch: true,
    );
    shoppingListText = null;
    snackbarMessage = 'Pesanan ditolak & dibatalkan dengan aman.';
    notifyListeners();
  }

  void resetFlow() {
    policy.resetIdempotency();
    shoppingListText = null;
    selectedScenario = ScenarioType.aNormal;
    orderPromptText = '';
    _executeDeterministicRun(
      rawOrderText:
          'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.',
      scenario: ScenarioType.aNormal,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
    snackbarMessage = 'Alur agen direset ke kondisi awal.';
    notifyListeners();
  }

  Future<void> resolveMismatch(bool acceptNewPrice) async {
    final run = activeRun;
    final mismatch = run?.mismatch;
    if (run == null || mismatch == null) return;

    if (acceptNewPrice) {
      final updatedRun = run.copyWith(
        approvalStatus: ApprovalStatus.confirmed,
        totalSpend: run.totalSpend + mismatch.deltaRupiah,
        clearMismatch: true,
      );
      final shoppingList = _generateShoppingListFor(updatedRun);
      await _persistOrderRecord(updatedRun, ApprovalStatus.confirmed);
      _appendTrace(
        'verify_confirmation',
        AutonomyLevel.l2,
        TraceStatus.ok,
        'Pemilik menerima selisih harga',
        'Selisih Rp${mismatch.deltaRupiah} disetujui manual oleh pemilik. Pesanan dilanjutkan.',
      );
      _appendTrace(
        'generate_shopping_list',
        AutonomyLevel.l0,
        TraceStatus.ok,
        'Daftar belanja diperbarui',
        'Disusun ulang dari keranjang terkonfirmasi #${updatedRun.cartHash.substring(0, 8)}.',
      );
      activeRun = updatedRun;
      shoppingListText = shoppingList;
      snackbarMessage = 'Selisih diterima. Daftar belanja siap dibagikan.';
    } else {
      await _persistOrderRecord(run, ApprovalStatus.cancelled);
      _appendTrace(
        'confirm_order',
        AutonomyLevel.l2,
        TraceStatus.warn,
        'Pesanan dibatalkan oleh pemilik',
        'Karena konfirmasi ${mismatch.storeName} tidak cocok.',
      );
      activeRun = run.copyWith(
        approvalStatus: ApprovalStatus.cancelled,
        clearMismatch: true,
      );
      shoppingListText = null;
      snackbarMessage = 'Pesanan dibatalkan dengan aman.';
    }
    notifyListeners();
  }

  String _generateShoppingListFor(ProcurementRun run) {
    final dateLabel = DateFormat('dd MMM yyyy').format(DateTime.now());
    return DeterministicEngine.generateShoppingListText(
      run: run,
      businessName: profile.businessName,
      dateLabel: dateLabel,
    );
  }

  // --- MENU & RESEP ---

  void updateDraftMenuPrompt(String text) {
    draftRecipeState = draftRecipeState.copyWith(promptInput: text);
    notifyListeners();
  }

  Future<void> requestAiRecipeDraft() async {
    final prompt = draftRecipeState.promptInput.trim();
    if (prompt.length < 2) {
      draftRecipeState = draftRecipeState.copyWith(
        errorMessage: 'Ketik nama menu terlebih dahulu, misal "Nasi Goreng".',
      );
      notifyListeners();
      return;
    }

    draftRecipeState =
        draftRecipeState.copyWith(isDrafting: true, clearError: true);
    notifyListeners();

    final result = await _aiService.draftRecipe(prompt);
    switch (result) {
      case AiSuccess<DraftRecipeAi>(:final data, :final modelUsed):
        final rows = data.ingredients.map((ing) {
          final cat = IngredientCategory.fromName(ing.category);
          final gramsStr = ing.gramsPerPortion % 1.0 == 0.0
              ? ing.gramsPerPortion.toInt().toString()
              : ing.gramsPerPortion.toStringAsFixed(1);
          return DraftIngredientRow(
            id: _nextId('row'),
            name: ing.name,
            category: cat,
            gramsText: gramsStr,
          );
        }).toList();
        if (rows.isEmpty) {
          rows.add(DraftIngredientRow(
            id: _nextId('row'),
            name: 'Beras Medium',
            category: IngredientCategory.beras,
            gramsText: '100',
          ));
        }
        _appendTrace(
          'draft_recipe',
          AutonomyLevel.l0,
          TraceStatus.ok,
          'Draf resep "${data.menuName}" disusun Gemini',
          'Model $modelUsed • ${rows.length} bahan perkiraan awal — menunggu koreksi pemilik sebelum disimpan.',
        );
        draftRecipeState = DraftRecipeState(
          promptInput: prompt,
          isDrafting: false,
          isEditorVisible: true,
          editingRecipeId: null,
          menuName: data.menuName,
          fixedCostText: data.fixedCostPerPortion.toString(),
          ingredients: rows,
          isAiGenerated: true,
          modelUsed: modelUsed,
          aiNote:
              'Perkiraan awal AI — sesuaikan takaran dengan racikan Anda sebelum disimpan.',
        );
        break;

      case AiError<DraftRecipeAi>(:final message):
        _appendTrace(
          'draft_recipe',
          AutonomyLevel.l0,
          TraceStatus.warn,
          'Draf AI gagal — siap diisi manual',
          message,
        );
        final capitalized =
            prompt[0].toUpperCase() + prompt.substring(1);
        draftRecipeState = DraftRecipeState(
          promptInput: prompt,
          isDrafting: false,
          isEditorVisible: true,
          editingRecipeId: null,
          menuName: capitalized,
          fixedCostText: '1500',
          ingredients: [
            DraftIngredientRow(
              id: _nextId('row'),
              name: 'Beras Medium',
              category: IngredientCategory.beras,
              gramsText: '100',
            ),
            DraftIngredientRow(
              id: _nextId('row'),
              name: 'Telur Ayam',
              category: IngredientCategory.telur,
              gramsText: '50',
            ),
            DraftIngredientRow(
              id: _nextId('row'),
              name: 'Cabai Rawit',
              category: IngredientCategory.sayur,
              gramsText: '10',
            ),
          ],
          isAiGenerated: false,
          aiNote:
              'AI belum tersedia ($message). Anda bisa mengedit templat manual di bawah.',
        );
        break;
    }
    notifyListeners();
  }

  void startBlankRecipeEditor() {
    draftRecipeState = DraftRecipeState(
      isEditorVisible: true,
      editingRecipeId: null,
      menuName: '',
      fixedCostText: '1500',
      ingredients: [
        DraftIngredientRow(
          id: _nextId('row'),
          name: '',
          category: IngredientCategory.lainnya,
          gramsText: '50',
        ),
      ],
      isAiGenerated: false,
      aiNote: 'Isi takaran per 1 porsi dalam gram.',
    );
    notifyListeners();
  }

  void startEditRecipe(Recipe recipe) {
    draftRecipeState = DraftRecipeState(
      isEditorVisible: true,
      editingRecipeId: recipe.id,
      menuName: recipe.menuName,
      fixedCostText: recipe.fixedCostPerPortion.toString(),
      ingredients: recipe.ingredients.map((ing) {
        final gramsStr = ing.gramsPerPortion % 1.0 == 0.0
            ? ing.gramsPerPortion.toInt().toString()
            : ing.gramsPerPortion.toStringAsFixed(1);
        return DraftIngredientRow(
          id: _nextId('row'),
          name: ing.displayName,
          category: ing.category,
          gramsText: gramsStr,
        );
      }).toList(),
      isAiGenerated: false,
      aiNote: 'Perubahan resep memerlukan konfirmasi Simpan (L2).',
    );
    notifyListeners();
  }

  void closeDraftRecipeEditor() {
    draftRecipeState = const DraftRecipeState();
    notifyListeners();
  }

  void updateDraftMenuName(String name) {
    draftRecipeState =
        draftRecipeState.copyWith(menuName: name, clearError: true);
    notifyListeners();
  }

  void updateDraftFixedCost(String costText) {
    final digitsOnly = costText.replaceAll(RegExp(r'[^0-9]'), '');
    draftRecipeState =
        draftRecipeState.copyWith(fixedCostText: digitsOnly, clearError: true);
    notifyListeners();
  }

  void addDraftIngredientRow() {
    draftRecipeState = draftRecipeState.copyWith(
      ingredients: [
        ...draftRecipeState.ingredients,
        DraftIngredientRow(id: _nextId('row')),
      ],
      clearError: true,
    );
    notifyListeners();
  }

  void updateDraftIngredientRow(
    String id, {
    String? name,
    IngredientCategory? category,
    String? gramsText,
  }) {
    final cleanedGrams =
        gramsText?.replaceAll(RegExp(r'[^0-9.,]'), '');
    draftRecipeState = draftRecipeState.copyWith(
      ingredients: draftRecipeState.ingredients.map((row) {
        if (row.id == id) {
          return row.copyWith(
            name: name,
            category: category,
            gramsText: cleanedGrams,
          );
        }
        return row;
      }).toList(),
      clearError: true,
    );
    notifyListeners();
  }

  void removeDraftIngredientRow(String id) {
    draftRecipeState = draftRecipeState.copyWith(
      ingredients:
          draftRecipeState.ingredients.where((row) => row.id != id).toList(),
      clearError: true,
    );
    notifyListeners();
  }

  Future<void> saveDraftRecipe() async {
    final draft = draftRecipeState;
    final fixedCost = int.tryParse(draft.fixedCostText) ?? -1;
    final parsedIngredients = draft.ingredients.map((row) {
      return RecipeIngredient(
        key: DeterministicEngine.normalizeIngredientKey(row.name),
        displayName: row.name.trim(),
        category: row.category,
        gramsPerPortion:
            double.tryParse(row.gramsText.replaceAll(',', '.')) ?? 0.0,
      );
    }).toList();

    final validationError = DeterministicEngine.validateRecipeDraft(
      menuName: draft.menuName,
      fixedCost: fixedCost,
      ingredients: parsedIngredients,
    );
    if (validationError != null) {
      draftRecipeState = draft.copyWith(errorMessage: validationError);
      notifyListeners();
      return;
    }

    final recipeId = draft.editingRecipeId ?? _nextId('recipe');
    final recipe = Recipe(
      id: recipeId,
      menuName: draft.menuName.trim(),
      fixedCostPerPortion: fixedCost,
      ingredients: parsedIngredients,
    );

    final updated = [
      recipe,
      ...recipes.where((r) => r.id != recipe.id),
    ];
    recipes = updated;
    await _storage.saveRecipes(updated);

    _appendTrace(
      'save_recipe',
      AutonomyLevel.l2,
      TraceStatus.ok,
      'Resep "${recipe.menuName}" disimpan pemilik',
      '${recipe.ingredients.length} bahan • biaya tetap Rp${recipe.fixedCostPerPortion}/porsi. Siap dipakai di pesanan 1 kalimat.',
    );

    draftRecipeState = const DraftRecipeState();
    snackbarMessage = 'Menu "${recipe.menuName}" tersimpan & siap dipesan!';
    notifyListeners();
  }

  Future<void> deleteRecipe(Recipe recipe) async {
    if (recipes.length <= 1) {
      snackbarMessage = 'Minimal harus ada 1 menu tersimpan.';
      notifyListeners();
      return;
    }
    recipes = recipes.where((r) => r.id != recipe.id).toList();
    await _storage.saveRecipes(recipes);
    snackbarMessage = 'Menu "${recipe.menuName}" dihapus.';
    notifyListeners();
  }

  void orderRecipeQuickly(Recipe recipe, [int portions = 150]) {
    final prompt = 'Besok $portions ${recipe.menuName}, antar sebelum jam 06.00.';
    orderPromptText = prompt;
    shoppingListText = null;
    _executeDeterministicRun(
      rawOrderText: prompt,
      scenario: selectedScenario,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
  }

  Future<void> _persistOrderRecord(
    ProcurementRun run,
    ApprovalStatus status,
  ) async {
    final dateStr = DateFormat('dd MMM • HH.mm').format(DateTime.now());
    final purchased = run.items.map((item) {
      return PurchasedIngredient(
        name: item.ingredientName,
        quantityText:
            DeterministicEngine.formatQtyPlain(item.quantityKg, item.unitLabel),
        storeName: item.storeName,
        subtotal: item.lineSubtotal,
        formatNote: item.purchaseFormatNote,
      );
    }).toList();

    final record = OrderRecord(
      id: _nextId('ord'),
      idempotencyKey: run.idempotencyKey,
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      dateLabel: dateStr,
      menuName: run.menuName,
      portions: run.portions,
      storesSummary: run.items.map((e) => e.storeName).toSet().join(', '),
      totalSpend: run.totalSpend,
      costPerPortion: run.breakdown.totalCostPerPortion,
      costRatioPercent: (run.breakdown.costRatio * 1000).round() / 10.0,
      status: status,
      cartHashShort: run.cartHash.substring(0, math.min(8, run.cartHash.length)),
      scenarioLabel: '${run.scenario.code} • ${run.scenario.title}',
      purchasedItems: purchased,
    );

    orderHistory = [record, ...orderHistory];
    await _storage.saveOrders(orderHistory);
  }

  void updateManualReplyText(String text) {
    manualReplyState = manualReplyState.copyWith(rawText: text);
    notifyListeners();
  }

  Future<void> parseManualReplyWithAi() async {
    final raw = manualReplyState.rawText.trim();
    if (raw.isEmpty) return;

    manualReplyState = manualReplyState.copyWith(
      isLoading: true,
      clearError: true,
      clearWarning: true,
      clearSummary: true,
    );
    notifyListeners();

    final (localInjected, localWarn) =
        DeterministicEngine.detectPromptInjection(raw);
    final res = await _aiService.parseQuoteReply(raw);

    switch (res) {
      case AiSuccess<ParsedQuoteAi>(:final data, :final modelUsed):
        final flagged = localInjected || data.securityFlag;
        final summary =
            'Harga: ${formatRupiah(data.unitPrice)}/kg • Ongkir: ${formatRupiah(data.shippingFee)} • Stok: ${formatKg(data.availableKg)} • Kirim: ${formatHour(data.deliveryHour)}';
        _appendTrace(
          'parse_quote_reply (manual)',
          AutonomyLevel.l0,
          flagged ? TraceStatus.blocked : TraceStatus.ok,
          flagged
              ? 'Instruksi berbahaya ditandai Gemini'
              : 'Balasan WA dirapikan Gemini',
          'Model: $modelUsed • $summary',
        );
        manualReplyState = manualReplyState.copyWith(
          isLoading: false,
          summary: summary,
          warning: flagged
              ? (localWarn ??
                  'Instruksi tersembunyi terdeteksi & diblokir sebagai data pasif.')
              : null,
          usedModel: modelUsed,
        );
        break;

      case AiError<ParsedQuoteAi>(:final message):
        final fallback = DeterministicEngine.parseInformalReply(raw);
        final entries =
            fallback.entries.where((e) => e.key != 'securityWarning').toList();
        final summary = entries.isNotEmpty
            ? entries.map((e) => '${e.key}: ${e.value}').join(' • ')
            : null;
        manualReplyState = manualReplyState.copyWith(
          isLoading: false,
          summary: summary,
          warning: localWarn,
          error: 'AI Logic: $message',
        );
        break;
    }
    notifyListeners();
  }

  Future<void> requestAiRecommendation() async {
    final run = activeRun;
    final prompt = run != null
        ? 'Analisis singkat usaha ${profile.businessName}: pesanan ${run.portions} ${run.menuName}, '
            'modal saat ini Rp${run.breakdown.totalCostPerPortion}/porsi '
            '(${(run.breakdown.costRatio * 100).toStringAsFixed(1)}% dari harga jual Rp${run.breakdown.sellPricePerPortion}), '
            'batas maksimal ${(profile.maxCostRatio * 100).round()}%, '
            'total belanja Rp${run.totalSpend}. Berikan 2 kalimat saran praktis untuk menjaga margin.'
        : 'Berikan 2 kalimat tips singkat pengadaan harian untuk pemilik warung makan agar margin tetap di atas 30%.';

    aiInsightStreaming = true;
    aiInsightError = null;
    notifyListeners();

    final result = await _aiService.requestAdvice(prompt);
    switch (result) {
      case AiSuccess<String>(:final data):
        aiInsightStreaming = false;
        aiInsightText = data;
        break;
      case AiError<String>(:final message):
        aiInsightStreaming = false;
        aiInsightText = null;
        aiInsightError = message;
        break;
    }
    notifyListeners();
  }

  Uri buildWhatsAppQuoteUri(StoreProfile store, String message) {
    return Uri.parse(
        'https://wa.me/${store.phoneWa}?text=${Uri.encodeComponent(message)}');
  }

  String buildQuoteMessageFor(BasketItem item) {
    final qtyText =
        DeterministicEngine.formatQtyPlain(item.quantityKg, item.unitLabel);
    return 'Halo ${item.storeName}, saya dari ${profile.businessName}. '
        'Mohon konfirmasi stok & harga $qtyText ${item.ingredientName} '
        'untuk kirim besok sebelum jam ${formatHour(item.deliveryHour)}. Terima kasih.';
  }

  void _appendTrace(
    String tool,
    AutonomyLevel level,
    TraceStatus status,
    String summary,
    String detail,
  ) {
    final step = AgentTraceStep(
      id: _nextId('tr'),
      toolName: tool,
      level: level,
      status: status,
      summary: summary,
      detail: detail,
      timestamp: _nowTimeString(),
    );
    traceSteps = [step, ...traceSteps];
  }

  String _nowTimeString() => DateFormat('HH:mm').format(DateTime.now());
}

