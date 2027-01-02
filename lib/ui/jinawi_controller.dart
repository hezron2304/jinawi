import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../data/ai_procurement_service.dart';
import '../data/jinawi_storage.dart';
import '../data/local_notification_service.dart';
import '../data/mock_store_simulator.dart';
import '../data/public_market_price_service.dart';
import '../data/telegram_channel_adapter.dart';
import '../domain/deterministic_engine.dart';
import '../domain/models.dart';
import '../domain/policy_engine.dart';
import 'components/formatters.dart';
import 'localization.dart';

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

class EditableNeedItem {
  final String key;
  final String name;
  final IngredientCategory category;
  final double quantityKg;
  final bool selected;

  const EditableNeedItem({
    required this.key,
    required this.name,
    required this.category,
    required this.quantityKg,
    this.selected = true,
  });

  EditableNeedItem copyWith({
    String? name,
    double? quantityKg,
    bool? selected,
  }) {
    return EditableNeedItem(
      key: key,
      name: name ?? this.name,
      category: category,
      quantityKg: quantityKg ?? this.quantityKg,
      selected: selected ?? this.selected,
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
  List<StoreProfile> subscribedStores =
      List<StoreProfile>.from(MockStoreSimulator.stores);
  List<ChatHistorySession> chatHistorySessions = [];
  List<Recipe> recipes = List<Recipe>.from(MockStoreSimulator.defaultRecipes);
  List<IngredientCatalogItem> catalog =
      List<IngredientCatalogItem>.from(MockStoreSimulator.catalogItems);
  IngredientCategory? selectedCategory;
  String searchQuery = '';
  String orderPromptText = '';
  ScenarioType selectedScenario = ScenarioType.aNormal;
  ProcurementRun? activeRun;
  bool hasUserRunAgent = false;
  String? lastAiOrderSummary;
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

  // Real-time 2-way Telegram state
  Timer? _telegramPollTimer;
  int _lastTelegramUpdateId = 0;
  String? _activeTelegramChatId;
  final Map<String, String> _liveTelegramChatByStoreId = {};
  final Map<String, String> _liveTelegramStoreIdByChat = {};
  bool isPollingTelegram = false;
  bool isCheckingTelegram = false;
  bool isSendingTelegram = false;
  int liveReplyCount = 0;
  int liveNegotiationRound = 0;
  bool liveNegotiationFinished = false;
  bool pendingNegotiationFinishAlert = false;
  bool awaitingStorePostConfirm = false;
  bool isOrderReceived = false;
  String? postOrderStatusNote;
  final Set<int> receivedItemIndexes = {};
  final Set<String> receivedStoreIds = {};

  bool get areAllOrderItemsReceived {
    final run = activeRun;
    if (run == null || run.items.isEmpty) return false;
    return receivedItemIndexes.length >= run.items.length;
  }
  String? liveAgentEventBanner;
  bool liveAgentEventIsAlert = false;
  final Map<String, StoreQuote> _liveQuotesByKey = {};
  final Set<String> _finalizedLiveKeys = {};
  final Set<String> _outOfStockLiveKeys = {};
  final Map<String, int> _liveNegotiationRoundByStore = {};
  final Set<String> _liveFinalizedStoreIds = {};

  String _liveQuoteKey(String storeId, String ingredientKey) =>
      '$storeId::$ingredientKey';

  Set<String> _activeLiveStoreIds() => {
        ..._liveTelegramChatByStoreId.keys,
        ..._liveQuotesByKey.values.map((q) => q.store.id),
      };

  /// Marks all quotes of [storeId] as final and reports whether every active
  /// live store has now finished negotiating.
  bool _markLiveStoreFinal(String storeId) {
    _liveFinalizedStoreIds.add(storeId);
    final prefix = '$storeId::';
    for (final key in _liveQuotesByKey.keys.where((k) => k.startsWith(prefix))) {
      _finalizedLiveKeys.add(key);
    }
    final active = {..._activeLiveStoreIds(), storeId};
    final allDone = active.every(_liveFinalizedStoreIds.contains);
    if (allDone) {
      liveNegotiationFinished = true;
      pendingNegotiationFinishAlert = true;
      stopTelegramPolling();
      if (notificationsEnabled) {
        LocalNotificationService.showAgentAlert(
          title: 'Keputusan Anda Diperlukan • Jinawi',
          body:
              'Penawaran harga dari toko sudah final. Buka aplikasi untuk meninjau rekomendasi toko & Margin.',
        );
      }
    }
    return allDone;
  }

  void _clearLiveRunState() {
    _liveQuotesByKey.clear();
    _finalizedLiveKeys.clear();
    _outOfStockLiveKeys.clear();
    _liveNegotiationRoundByStore.clear();
    _liveFinalizedStoreIds.clear();
    receivedItemIndexes.clear();
    receivedStoreIds.clear();
  }

  // Dynamic menu + user-editable ingredients before Gate 1
  Recipe? _activeOverrideRecipe;
  int? _activeOverridePortions;
  double? _activeOverrideDeadline;
  bool deliveryTimeConfirmedByUser = false;
  List<EditableNeedItem> editableNeeds = [];
  bool needsConfirmedByUser = false;
  Map<String, double> kitchenStockKg = {};

  double stockForIngredient(String key, String name) {
    final direct = kitchenStockKg[key];
    if (direct != null && direct > 0) return direct;
    final normName = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final byNorm = kitchenStockKg[normName];
    if (byNorm != null && byNorm > 0) return byNorm;
    final nameLower = name.toLowerCase();
    for (final entry in kitchenStockKg.entries) {
      if (entry.value <= 0) continue;
      final kWords = entry.key.replaceAll('_', ' ');
      if (nameLower.contains(kWords) || kWords.contains(nameLower)) {
        return entry.value;
      }
    }
    return 0.0;
  }

  List<EditableNeedItem> _buildStockAwareEditableNeeds(
    List<IngredientNeed> needs,
  ) {
    return needs.map((n) {
      final avail = stockForIngredient(n.key, n.name);
      if (avail >= n.quantityKg && avail > 0) {
        return EditableNeedItem(
          key: n.key,
          name: n.name,
          category: n.category,
          quantityKg: double.parse(n.quantityKg.toStringAsFixed(2)),
          selected: false,
        );
      }
      final netQty = math.max(0.1, n.quantityKg - avail);
      return EditableNeedItem(
        key: n.key,
        name: n.name,
        category: n.category,
        quantityKg: double.parse(netQty.toStringAsFixed(2)),
        selected: true,
      );
    }).toList();
  }

  Future<void> setKitchenStock(String key, double kg) async {
    final next = Map<String, double>.from(kitchenStockKg);
    if (kg <= 0.001) {
      next.remove(key);
    } else {
      next[key] = double.parse(kg.toStringAsFixed(2));
    }
    kitchenStockKg = next;
    await _storage.saveKitchenStock(kitchenStockKg);
    notifyListeners();
  }

  Future<void> clearKitchenStock() async {
    kitchenStockKg = {};
    await _storage.saveKitchenStock(kitchenStockKg);
    snackbarMessage = 'Stok dapur direset.';
    notifyListeners();
  }

  bool get activeMenuHasCustomSellPrice {
    final override = _activeOverrideRecipe;
    if (override?.sellPricePerPortion != null) return true;
    final run = activeRun;
    if (run == null) return false;
    final match = recipes
        .where((r) => r.menuName.toLowerCase() == run.menuName.toLowerCase())
        .firstOrNull;
    return match?.sellPricePerPortion != null;
  }

  Future<void> updateActiveMenuSellPrice(int sellPrice) async {
    final cleanPrice = sellPrice.clamp(1000, 5000000);
    final run = activeRun;
    final targetName =
        (_activeOverrideRecipe?.menuName ?? run?.menuName ?? '').toLowerCase();
    final targetId = _activeOverrideRecipe?.id;

    if (_activeOverrideRecipe != null) {
      _activeOverrideRecipe =
          _activeOverrideRecipe!.copyWith(sellPricePerPortion: cleanPrice);
    }

    var savedToList = false;
    recipes = recipes.map((r) {
      if ((targetId != null && r.id == targetId) ||
          (targetName.isNotEmpty && r.menuName.toLowerCase() == targetName)) {
        savedToList = true;
        return r.copyWith(sellPricePerPortion: cleanPrice);
      }
      return r;
    }).toList();
    if (savedToList) {
      await _storage.saveRecipes(recipes);
    }

    if (run != null) {
      final newBreakdown = DeterministicEngine.computePortionCost(
        items: run.items,
        portions: run.portions,
        fixedCostPerPortion: run.breakdown.fixedCostPerPortion,
        sellPricePerPortion: cleanPrice,
        maxCostRatio: profile.maxCostRatio,
      );
      final (newRescues, newCombos) =
          DeterministicEngine.proposeRescueOptions(
        breakdown: newBreakdown,
        portions: run.portions,
        menuName: run.menuName,
      );
      activeRun = ProcurementRun(
        runId: run.runId,
        idempotencyKey: run.idempotencyKey,
        rawOrderText: run.rawOrderText,
        menuName: run.menuName,
        portions: run.portions,
        deadlineHour: run.deadlineHour,
        scenario: run.scenario,
        priceBands: run.priceBands,
        needs: run.needs,
        quotes: run.quotes,
        negotiations: run.negotiations,
        items: run.items,
        totalSpend: run.totalSpend,
        baselineSpend: run.baselineSpend,
        exceedsDailyCap: run.exceedsDailyCap,
        breakdown: newBreakdown,
        rescueOptions: newRescues,
        rescueCombos: newCombos,
        appliedRescueIds: run.appliedRescueIds,
        cartHash: run.cartHash,
        approvalStatus: run.approvalStatus,
        mismatch: run.mismatch,
        includesRecipeChangeL2: run.includesRecipeChangeL2,
        aiExplanation: run.aiExplanation,
        recommendedStoreIds: run.recommendedStoreIds,
        selectedStoreIds: run.selectedStoreIds,
        gate1Approved: run.gate1Approved,
        chatTranscript: run.chatTranscript,
        activeChannelCode: run.activeChannelCode,
        channelFallbackNotice: run.channelFallbackNotice,
        purchaseFormatOverrides: run.purchaseFormatOverrides,
      );
    }
    snackbarMessage =
        'Harga jual menu diperbarui ke ${formatRupiah(cleanPrice)}/porsi.';
    notifyListeners();
  }

  Future<void> updateRecipeSellPrice(String recipeId, int sellPrice) async {
    final cleanPrice = sellPrice.clamp(1000, 5000000);
    recipes = recipes
        .map((r) => r.id == recipeId
            ? r.copyWith(sellPricePerPortion: cleanPrice)
            : r)
        .toList();
    await _storage.saveRecipes(recipes);
    snackbarMessage =
        'Harga jual menu diperbarui ke ${formatRupiah(cleanPrice)}/porsi.';
    notifyListeners();
  }

  // Real-time public food price alerts (Badan Pangan Nasional / Bapanas)
  List<PublicMarketAlert> marketAlerts = const [];
  List<PublicMarketAlert> liveMarketPrices = const [];
  bool isLoadingMarketAlerts = false;
  String? marketUpdatedAtLabel;

  JinawiController() {
    AppI18n.language = AppI18n.normalizeLanguage(language);
    _executeDeterministicRun(
      rawOrderText:
          'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.',
      scenario: ScenarioType.aNormal,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
    _hydrateFromStorage();
  }

  String _nextId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  Future<void> _hydrateFromStorage() async {
    try {
      final stored = await _storage.loadPrefs();
      final savedOrders = await _storage.loadOrders();
      final savedRecipes = await _storage.loadRecipes();
      final savedStores = await _storage.loadSubscribedStores();
      final savedStock = await _storage.loadKitchenStock();
      final savedChatHistory = await _storage.loadChatHistorySessions();

      darkTheme = stored.darkTheme;
      language = AppI18n.normalizeLanguage(stored.language);
      AppI18n.language = language;
      notificationsEnabled = stored.notificationsEnabled;
      profile = profile.copyWith(
        ownerName: stored.ownerName,
        businessName: stored.businessName,
        deliveryAddress: stored.deliveryAddress,
        district: stored.district,
        city: stored.city,
        sellPricePerPortion: stored.sellPrice,
        maxCostRatio: stored.maxCostRatio,
        dailySpendCap: stored.dailySpendCap,
        businessOpenHour: stored.businessOpenHour,
        whatsappMode: stored.whatsappMode,
      );
      orderHistory = savedOrders;
      if (savedRecipes.isNotEmpty) {
        recipes = savedRecipes;
      }
      subscribedStores = savedStores;
      kitchenStockKg = savedStock;
      chatHistorySessions = savedChatHistory;
      _syncPolicyWhitelist();
      _refreshActiveRunAfterStoreChange();
      notifyListeners();
      // Fetch real-time public food prices (Bapanas) in background
      refreshPublicMarketPrices(silent: true);
    } catch (_) {
      // Keep default seeded state cleanly if storage is unavailable (e.g., unit tests).
    }
  }

  /// Fetches live national food price updates from Badan Pangan Nasional (Bapanas)
  /// and dynamically updates both the rotating Pengadaan banner and catalog prices.
  Future<void> refreshPublicMarketPrices({bool silent = false}) async {
    if (isLoadingMarketAlerts) return;
    isLoadingMarketAlerts = true;
    if (!silent) notifyListeners();

    try {
      final liveAll = await PublicMarketPriceService.fetchLiveBapanasPrices();
      if (liveAll.isNotEmpty) {
        liveMarketPrices = liveAll;
        marketAlerts = PublicMarketPriceService.topBannerAlerts(liveAll);
        marketUpdatedAtLabel = 'Update ${_nowTimeString()}';

        // Sync matching catalog items with live public Bapanas prices
        PublicMarketAlert? findLive(List<String> keywords) {
          for (final kw in keywords) {
            final hit = liveAll
                .where((a) => a.name.toLowerCase().contains(kw))
                .firstOrNull;
            if (hit != null) return hit;
          }
          return null;
        }

        final keyMatchers = <String, List<String>>{
          'cabai_rawit': ['cabai rawit'],
          'cabai_keriting': ['cabai merah keriting'],
          'ayam': ['daging ayam'],
          'daging_sapi': ['daging sapi'],
          'telur_ayam': ['telur ayam'],
          'beras': ['beras medium'],
          'minyak_goreng': ['minyak goreng kemasan', 'minyak goreng'],
          'bawang_merah': ['bawang merah'],
        };

        catalog = catalog.map((item) {
          final matchers = keyMatchers[item.key];
          if (matchers == null) return item;
          final live = findLive(matchers);
          if (live == null) return item;
          return IngredientCatalogItem(
            key: item.key,
            name: item.name,
            category: item.category,
            unit: item.unit,
            todayAvgPrice: live.todayPrice,
            changePercent: live.gapPercent.round(),
            bestStoreName: item.bestStoreName,
          );
        }).toList();

        // Re-evaluate reference bands & quotes with live Bapanas prices.
        _refreshActiveRunForReferencePrices();

        if (!silent) {
          snackbarMessage =
              'Harga pangan publik (Bapanas) diperbarui (${liveAll.length} komoditas)!';
        }
      } else if (!silent) {
        snackbarMessage =
            'Gagal memuat harga publik. Periksa koneksi internet.';
      }
    } finally {
      isLoadingMarketAlerts = false;
      notifyListeners();
    }
  }

  int get unreadCount => notifications.where((e) => e.isUnread).length;

  String deliveryScheduleLabel(double deadlineHour) {
    final dayLabel = estimatedDeliveryDayLabel(deadlineHour: deadlineHour);
    final capDay = dayLabel[0].toUpperCase() + dayLabel.substring(1);
    if (deadlineHour <= 0.1) return 'Fleksibel ($dayLabel, sesuai toko)';
    return '$capDay sebelum ${formatHour(deadlineHour)}';
  }

  void updateActiveDeadlineHour(double hour) {
    final clean = hour <= 0.1 ? 0.0 : hour.clamp(4.0, 22.0);
    _activeOverrideDeadline = clean;
    deliveryTimeConfirmedByUser = true;
    final run = activeRun;
    if (run != null) {
      activeRun = ProcurementRun(
        runId: run.runId,
        idempotencyKey: run.idempotencyKey,
        rawOrderText: run.rawOrderText,
        menuName: run.menuName,
        portions: run.portions,
        deadlineHour: clean,
        scenario: run.scenario,
        priceBands: run.priceBands,
        needs: run.needs,
        quotes: run.quotes,
        negotiations: run.negotiations,
        items: run.items,
        totalSpend: run.totalSpend,
        baselineSpend: run.baselineSpend,
        exceedsDailyCap: run.exceedsDailyCap,
        breakdown: run.breakdown,
        rescueOptions: run.rescueOptions,
        rescueCombos: run.rescueCombos,
        appliedRescueIds: run.appliedRescueIds,
        cartHash: run.cartHash,
        approvalStatus: run.approvalStatus,
        mismatch: run.mismatch,
        includesRecipeChangeL2: run.includesRecipeChangeL2,
        aiExplanation: run.aiExplanation,
        recommendedStoreIds: run.recommendedStoreIds,
        selectedStoreIds: run.selectedStoreIds,
        gate1Approved: run.gate1Approved,
        chatTranscript: run.chatTranscript,
        activeChannelCode: run.activeChannelCode,
        channelFallbackNotice: run.channelFallbackNotice,
        purchaseFormatOverrides: run.purchaseFormatOverrides,
      );
    }
    notifyListeners();
  }

  /// Smartly determines whether delivery is for today (`hari ini`) or tomorrow (`besok`):
  /// 1. Explicit words in prompt ("hari ini" / "besok") win.
  /// 2. If user chose/wrote a specific [deadlineHour]:
  ///    - If that hour is still ahead today (> now + 30 min) -> "hari ini"
  ///    - If that hour already passed today (<= now + 30 min) -> "besok"
  /// 3. If flexible (deadlineHour <= 0.1):
  ///    - Before 18:00 -> "hari ini" (flexible same-day delivery to prep for today/tomorrow)
  ///    - 18:00 or later -> "besok"
  String estimatedDeliveryDayLabel({
    double? deadlineHour,
    String? rawOrderText,
  }) {
    final lower = (rawOrderText ?? activeRun?.rawOrderText ?? '').toLowerCase();
    if (lower.contains('hari ini') ||
        lower.contains('sekarang') ||
        lower.contains('cepat')) {
      return 'hari ini';
    }
    if (lower.contains('besok')) {
      return 'besok';
    }
    final now = DateTime.now();
    final nowHour = now.hour + now.minute / 60.0;
    final targetHour = deadlineHour ?? activeRun?.deadlineHour ?? 0.0;
    if (targetHour > 0.1) {
      return targetHour <= nowHour + 0.5 ? 'besok' : 'hari ini';
    }
    return nowHour >= 18.0 ? 'besok' : 'hari ini';
  }

  String _formatGate1InquiryText({
    required String greetingTarget,
    required String businessName,
    required double deadlineHour,
    required String itemizedLines,
  }) {
    final dayLabel = estimatedDeliveryDayLabel(deadlineHour: deadlineHour);
    final openLabel = formatHour(profile.businessOpenHour);
    final now = DateTime.now();
    final nowHour = now.hour + now.minute / 60.0;
    final scheduleSentence = deadlineHour <= 0.1
        ? (dayLabel == 'hari ini' && nowHour >= profile.businessOpenHour
            ? 'Mau tanya stok dan harga untuk kirim hari ini (fleksibel untuk persiapan buka besok jam $openLabel):'
            : 'Mau tanya stok dan harga untuk pengiriman $dayLabel (fleksibel, usaha kami buka jam $openLabel):')
        : 'Mau tanya stok dan harga untuk pengiriman $dayLabel sebelum ${formatHour(deadlineHour)}:';
    final closing = deadlineHour <= 0.1
        ? 'Boleh info harga per 1 kg masing-masing bahan (bukan total semuanya), ongkir, dan estimasi jam kirimnya ya kak? Contoh: Apel 30rb/kg. Terima kasih.'
        : 'Boleh info harga per 1 kg masing-masing bahan (bukan total semuanya) dan ongkirnya ya kak? Contoh: Apel 30rb/kg. Terima kasih.';
    return 'Halo $greetingTarget, saya dari $businessName. $scheduleSentence\n\n'
        '$itemizedLines\n\n'
        '$closing';
  }

  String _formatGate2ConfirmText({
    required String hashShort,
    required double deadlineHour,
    required String itemsLines,
    required int totalAmount,
  }) {
    final dayLabel = estimatedDeliveryDayLabel(deadlineHour: deadlineHour);
    final scheduleLine = deadlineHour <= 0.1
        ? '$dayLabel (sesuai jadwal toko)'
        : '$dayLabel sebelum ${formatHour(deadlineHour)}';
    return 'Halo kak, kami konfirmasi pesanan dari ${profile.businessName} (kode #$hashShort).\n'
        'Pengiriman: $scheduleLine.\n\n'
        'Daftar Pesanan:\n'
        '$itemsLines\n\n'
        'Total: ${formatRupiah(totalAmount)}\n\n'
        'Alamat Pengiriman:\n'
        '${profile.fullDeliveryAddress}\n'
        'Penerima: ${profile.ownerName}\n\n'
        'Mohon konfirmasi kesiapannya ya kak, terima kasih.';
  }

  Future<void> refreshProfileFromStorage() async {
    final prefs = await _storage.loadPrefs();
    profile = profile.copyWith(
      ownerName: prefs.ownerName,
      businessName: prefs.businessName,
      deliveryAddress: prefs.deliveryAddress,
      district: prefs.district,
      city: prefs.city,
    );
    notifyListeners();
  }

  Future<void> setChannelMode(WhatsAppMode mode) async {
    if (profile.whatsappMode == mode) return;
    profile = profile.copyWith(whatsappMode: mode);
    await _storage.updateBusinessSettings(
      ownerName: profile.ownerName,
      businessName: profile.businessName,
      deliveryAddress: profile.deliveryAddress,
      district: profile.district,
      city: profile.city,
      sellPrice: profile.sellPricePerPortion,
      maxCostRatio: profile.maxCostRatio,
      dailySpendCap: profile.dailySpendCap,
      whatsappMode: mode,
    );
    final label = switch (mode) {
      WhatsAppMode.telegram => 'Telegram Live',
      WhatsAppMode.link => 'WhatsApp',
      WhatsAppMode.sim => 'Simulasi',
    };
    snackbarMessage = 'Mode chat toko diubah ke $label.';
    notifyListeners();
  }

  void _addNotification(NotificationItem item) {
    if (!notificationsEnabled) return;
    notifications = [item, ...notifications];
  }

  @override
  void dispose() {
    _telegramPollTimer?.cancel();
    super.dispose();
  }

  void stopTelegramPolling() {
    _telegramPollTimer?.cancel();
    _telegramPollTimer = null;
    if (isPollingTelegram) {
      isPollingTelegram = false;
      notifyListeners();
    }
  }

  void _startTelegramPolling() {
    _telegramPollTimer?.cancel();
    isPollingTelegram = true;
    _telegramPollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => pollTelegramRepliesNow(silent: true),
    );
  }

  AnalyticsSnapshot get analyticsSnapshot {
    final liveMarginPct = activeRun != null
        ? ((1.0 - activeRun!.breakdown.costRatio) * 100).round().clamp(5, 85)
        : 32;
    final targetMarginPct =
        ((1.0 - profile.maxCostRatio) * 100).round().clamp(15, 75);
    final now = DateTime.now();
    final confirmedOrders = orderHistory
        .where((o) => o.status == ApprovalStatus.confirmed)
        .toList();

    final rangeDays = switch (selectedAnalyticsRange) {
      AnalyticsRange.days7 => 7,
      AnalyticsRange.days30 => 30,
      AnalyticsRange.months3 => 90,
      AnalyticsRange.year1 => 365,
    };
    final cutoffMs =
        now.subtract(Duration(days: rangeDays)).millisecondsSinceEpoch;
    final inRange = confirmedOrders
        .where((o) => o.createdAtMillis >= cutoffMs)
        .toList();

    final effectiveOrders = inRange.isNotEmpty ? inRange : confirmedOrders;

    int totalRevenue = 0;
    int totalSpend = 0;
    int totalFixed = 0;
    for (final ord in effectiveOrders) {
      final rev = ord.portions * profile.sellPricePerPortion;
      final fixedEst = ord.portions * 1500;
      totalRevenue += rev;
      totalSpend += ord.totalSpend;
      totalFixed += fixedEst;
    }
    final totalProfit = math.max(0, totalRevenue - totalSpend - totalFixed);

    int totalBaselineSpend = 0;
    int totalSavings = 0;
    int savingsOrderCount = 0;
    for (final ord in effectiveOrders) {
      final baseline =
          ord.baselineSpend > 0 ? ord.baselineSpend : ord.totalSpend;
      totalBaselineSpend += baseline;
      final saved = ord.savingsAmount;
      if (saved > 0) {
        savingsOrderCount++;
        totalSavings += saved;
      }
    }
    final savingsPercent = totalBaselineSpend > 0
        ? ((totalSavings / totalBaselineSpend) * 100).round()
        : 0;

    // Composition percentages from actual spend vs fixed operational cost
    final totalCost = totalSpend + totalFixed;
    final rawPct = totalCost > 0
        ? ((totalSpend / totalCost) * 100).round().clamp(35, 85)
        : 60;
    final opPct = totalCost > 0
        ? ((totalFixed / totalCost) * 80).round().clamp(10, 50)
        : 30;
    final otherPct = math.max(5, 100 - rawPct - opPct);
    final adjustedRawPct = 100 - opPct - otherPct;

    // Build real trend buckets in millions (jt)
    final trendPoints = _buildLiveTrendPoints(
      orders: effectiveOrders,
      range: selectedAnalyticsRange,
      now: now,
    );

    int peakIdx = 0;
    double peakVal = -1;
    for (int i = 0; i < trendPoints.length; i++) {
      if (trendPoints[i].value >= peakVal) {
        peakVal = trendPoints[i].value;
        peakIdx = i;
      }
    }

    String formatCompactJt(int rupiah) {
      if (rupiah >= 1000000) {
        final jt = rupiah / 1000000.0;
        final text = jt >= 10
            ? jt.toStringAsFixed(0)
            : jt.toStringAsFixed(1).replaceAll('.', ',');
        return 'Rp$text jt';
      }
      if (rupiah >= 1000) {
        return 'Rp${(rupiah / 1000).round()} rb';
      }
      return 'Rp$rupiah';
    }

    final peakRupiah = (peakVal * 1000000).round();
    final growthText = effectiveOrders.isEmpty
        ? 'Belum ada pesanan terkonfirmasi'
        : '${effectiveOrders.length} pesanan terkonfirmasi • Real-time';

    final defaultTip = activeRun != null && activeRun!.breakdown.isOverLimit
        ? 'Modal ${formatRupiah(activeRun!.breakdown.totalCostPerPortion)}/porsi melewati batas. Buka Penjaga Margin untuk opsi hemat!'
        : 'Margin bersih saat ini $liveMarginPct% dari ${effectiveOrders.length} transaksi tercatat. Ketuk untuk analisis AI Gemini.';

    return AnalyticsSnapshot(
      range: selectedAnalyticsRange,
      totalProfitLabel: formatCompactJt(totalProfit),
      estimatedRevenueLabel: formatCompactJt(totalRevenue),
      growthLabel: growthText,
      trendPoints: trendPoints,
      peakLabel: formatCompactJt(peakRupiah),
      peakIndex: peakIdx,
      rawMaterialPct: adjustedRawPct,
      operationalPct: opPct,
      otherPct: otherPct,
      currentMarginPct: liveMarginPct,
      targetMarginPct: targetMarginPct,
      aiTipTitle: 'Rekomendasi Jinawi',
      aiTipBody: (aiInsightText != null && aiInsightText!.trim().isNotEmpty)
          ? aiInsightText!
          : defaultTip,
      totalSavings: totalSavings,
      totalBaselineSpend: totalBaselineSpend,
      totalAfterSpend: totalSpend,
      savingsPercent: savingsPercent,
      savingsOrderCount: savingsOrderCount,
      confirmedOrderCount: effectiveOrders.length,
    );
  }

  List<MapEntry<String, double>> _buildLiveTrendPoints({
    required List<OrderRecord> orders,
    required AnalyticsRange range,
    required DateTime now,
  }) {
    double profitOf(OrderRecord ord) {
      final rev = ord.portions * profile.sellPricePerPortion;
      final fixed = ord.portions * 1500;
      return math.max(0, rev - ord.totalSpend - fixed) / 1000000.0;
    }

    if (range == AnalyticsRange.days7) {
      const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      final buckets = <MapEntry<String, double>>[];
      for (int offset = 6; offset >= 0; offset--) {
        final day = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: offset));
        final nextDay = day.add(const Duration(days: 1));
        final sumJt = orders
            .where((o) =>
                o.createdAtMillis >= day.millisecondsSinceEpoch &&
                o.createdAtMillis < nextDay.millisecondsSinceEpoch)
            .fold<double>(0.0, (acc, o) => acc + profitOf(o));
        final label = dayNames[(day.weekday - 1).clamp(0, 6)];
        buckets.add(MapEntry(label, double.parse(sumJt.toStringAsFixed(2))));
      }
      return buckets;
    }

    if (range == AnalyticsRange.days30) {
      final buckets = <MapEntry<String, double>>[];
      for (int w = 3; w >= 0; w--) {
        final end = now.subtract(Duration(days: w * 7));
        final start = end.subtract(const Duration(days: 7));
        final sumJt = orders
            .where((o) =>
                o.createdAtMillis >= start.millisecondsSinceEpoch &&
                o.createdAtMillis <= end.millisecondsSinceEpoch)
            .fold<double>(0.0, (acc, o) => acc + profitOf(o));
        buckets.add(
            MapEntry('M${4 - w}', double.parse(sumJt.toStringAsFixed(2))));
      }
      return buckets;
    }

    if (range == AnalyticsRange.months3) {
      const monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final buckets = <MapEntry<String, double>>[];
      for (int m = 2; m >= 0; m--) {
        final target = DateTime(now.year, now.month - m, 1);
        final next = DateTime(target.year, target.month + 1, 1);
        final sumJt = orders
            .where((o) =>
                o.createdAtMillis >= target.millisecondsSinceEpoch &&
                o.createdAtMillis < next.millisecondsSinceEpoch)
            .fold<double>(0.0, (acc, o) => acc + profitOf(o));
        buckets.add(
          MapEntry(
            monthNames[(target.month - 1).clamp(0, 11)],
            double.parse(sumJt.toStringAsFixed(2)),
          ),
        );
      }
      return buckets;
    }

    // year1 -> 4 quarters
    final buckets = <MapEntry<String, double>>[];
    for (int q = 1; q <= 4; q++) {
      final start = DateTime(now.year, (q - 1) * 3 + 1, 1);
      final end = DateTime(now.year, q * 3 + 1, 1);
      final sumJt = orders
          .where((o) =>
              o.createdAtMillis >= start.millisecondsSinceEpoch &&
              o.createdAtMillis < end.millisecondsSinceEpoch)
          .fold<double>(0.0, (acc, o) => acc + profitOf(o));
      buckets.add(MapEntry('Q$q', double.parse(sumJt.toStringAsFixed(2))));
    }
    return buckets;
  }

  List<IngredientCatalogItem> get filteredCatalog {
    final q = searchQuery.trim().toLowerCase();
    return catalog.where((item) {
      final catOk =
          selectedCategory == null || item.category == selectedCategory;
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
    hasUserRunAgent = true;
    final text = activeRun?.rawOrderText ??
        'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.';
    _executeDeterministicRun(
      rawOrderText: text,
      scenario: scenario,
      appliedRescueIds: const {},
      preserveNotice: true,
    );
  }

  void dismissNegotiationFinishAlert() {
    if (pendingNegotiationFinishAlert) {
      pendingNegotiationFinishAlert = false;
      notifyListeners();
    }
  }

  void clearSnackbar() {
    if (snackbarMessage != null) {
      snackbarMessage = null;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    notifications =
        notifications.map((e) => e.copyWith(isUnread: false)).toList();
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
    final normalized = AppI18n.normalizeLanguage(lang);
    language = normalized;
    AppI18n.language = normalized;
    notifyListeners();
    await _storage.setLanguage(normalized);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled = enabled;
    notifyListeners();
    await _storage.setNotificationsEnabled(enabled);
  }

  Future<void> updateBusinessSettings({
    required String ownerName,
    required String businessName,
    String? deliveryAddress,
    String? district,
    String? city,
    required int sellPrice,
    required double maxCostRatio,
    required int dailySpendCap,
    double? businessOpenHour,
    required WhatsAppMode whatsappMode,
  }) async {
    final cleanOwner =
        ownerName.trim().isEmpty ? 'Budi Santoso' : ownerName.trim();
    final cleanBiz = businessName.trim().isEmpty
        ? 'Warung Nasi Sari Rasa'
        : businessName.trim();
    final cleanAddress = deliveryAddress == null
        ? profile.deliveryAddress
        : deliveryAddress.trim();
    final cleanDistrict = (district == null || district.trim().isEmpty)
        ? profile.district
        : district.trim();
    final cleanCity = (city == null || city.trim().isEmpty)
        ? profile.city
        : city.trim();
    final cleanPrice = sellPrice.clamp(5000, 200000);
    final cleanRatio = maxCostRatio.clamp(0.20, 0.80);
    final cleanCap = dailySpendCap.clamp(200000, 50000000);
    final cleanOpenHour = (businessOpenHour ?? profile.businessOpenHour)
        .clamp(4.0, 22.0);

    profile = profile.copyWith(
      ownerName: cleanOwner,
      businessName: cleanBiz,
      deliveryAddress: cleanAddress,
      district: cleanDistrict,
      city: cleanCity,
      sellPricePerPortion: cleanPrice,
      maxCostRatio: cleanRatio,
      dailySpendCap: cleanCap,
      businessOpenHour: cleanOpenHour,
      whatsappMode: whatsappMode,
    );
    await _storage.updateBusinessSettings(
      ownerName: cleanOwner,
      businessName: cleanBiz,
      deliveryAddress: cleanAddress,
      district: cleanDistrict,
      city: cleanCity,
      sellPrice: cleanPrice,
      maxCostRatio: cleanRatio,
      dailySpendCap: cleanCap,
      businessOpenHour: cleanOpenHour,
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

  void _syncPolicyWhitelist() {
    policy.updateRegisteredPhones(
      subscribedStores.map((store) => store.phoneWa),
    );
  }

  /// Whether [store] belongs to the owner's registered supplier whitelist.
  bool isSubscribedStore(StoreProfile store) {
    final id = store.id;
    final contact = store.phoneWa.trim();
    return subscribedStores.any(
      (s) => s.id == id || s.phoneWa.trim() == contact,
    );
  }

  bool _isBuiltInStore(StoreProfile store) =>
      MockStoreSimulator.stores.any((s) => s.id == store.id);

  /// Registered store that owns [chatId] (directly or via live Telegram mapping).
  StoreProfile? subscribedStoreForTelegramChat(String chatId) {
    final clean = chatId.trim();
    if (clean.isEmpty) return null;
    final mappedId = _liveTelegramStoreIdByChat[clean];
    if (mappedId != null) {
      final mapped = subscribedStores
          .where((store) => store.id == mappedId)
          .firstOrNull;
      if (mapped != null) return mapped;
    }
    return subscribedStores
        .where((store) => store.phoneWa.trim() == clean)
        .firstOrNull;
  }

  /// Telegram chat ID used to contact [storeId], if available.
  String? telegramChatIdForStore(String storeId) {
    final mapped = _liveTelegramChatByStoreId[storeId];
    if (TelegramChannelAdapter.isValidChatId(mapped)) return mapped;
    final store = subscribedStores.where((s) => s.id == storeId).firstOrNull;
    if (store == null) return null;
    if (_isBuiltInStore(store)) {
      final active = _activeTelegramChatId;
      if (TelegramChannelAdapter.isValidChatId(active)) return active;
      final fallback = TelegramChannelAdapter.defaultChatId;
      return TelegramChannelAdapter.isValidChatId(fallback) ? fallback : null;
    }
    final contact = store.phoneWa.trim();
    return TelegramChannelAdapter.isValidChatId(contact) ? contact : null;
  }

  void _refreshActiveRunAfterStoreChange() {
    final run = activeRun;
    if (run == null) return;
    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: run.appliedRescueIds,
      preserveNotice: false,
      preserveGate1: true,
      formatOverrides: run.purchaseFormatOverrides,
    );
  }

  void _refreshActiveRunForReferencePrices() {
    final run = activeRun;
    if (run == null) return;
    if (run.scenario == ScenarioType.dNoRefPrice) return;
    if (run.approvalStatus != ApprovalStatus.draft) return;
    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: run.appliedRescueIds,
      preserveNotice: false,
      preserveGate1: true,
      formatOverrides: run.purchaseFormatOverrides,
    );
  }

  Future<bool> addSubscribedStore({
    required String name,
    required String contact,
    String note = '',
  }) async {
    final cleanName = name.trim();
    final cleanContact = contact.trim().replaceAll(RegExp(r'\s+'), '');
    if (cleanName.isEmpty || cleanContact.isEmpty) {
      snackbarMessage = 'Nama toko dan nomor/Telegram Chat ID wajib diisi.';
      notifyListeners();
      return false;
    }
    final duplicate = subscribedStores.any(
      (s) =>
          s.phoneWa.trim() == cleanContact ||
          s.name.toLowerCase() == cleanName.toLowerCase(),
    );
    if (duplicate) {
      snackbarMessage =
          'Toko "$cleanName" atau kontak $cleanContact sudah terdaftar.';
      notifyListeners();
      return false;
    }
    final added = StoreProfile(
      id: _nextId('store'),
      name: cleanName,
      phoneWa: cleanContact,
      reliabilityScore: 0.8,
      defaultDeliveryHour: 5.5,
      defaultShippingFee: 0,
      note: note.trim().isEmpty ? 'Toko langganan pemilik' : note.trim(),
    );
    subscribedStores = [...subscribedStores, added];
    _syncPolicyWhitelist();
    await _storage.saveSubscribedStores(subscribedStores);
    _refreshActiveRunAfterStoreChange();
    snackbarMessage =
        'Toko "$cleanName" ditambahkan ke Toko Langganan & Gerbang 1.';
    notifyListeners();
    return true;
  }

  Future<bool> removeSubscribedStore(String storeId) async {
    if (subscribedStores.length <= 1) {
      snackbarMessage = 'Minimal 1 toko langganan harus terdaftar.';
      notifyListeners();
      return false;
    }
    final removed =
        subscribedStores.where((store) => store.id == storeId).firstOrNull;
    if (removed == null) return false;
    subscribedStores =
        subscribedStores.where((store) => store.id != storeId).toList();
    _syncPolicyWhitelist();
    _liveTelegramChatByStoreId.remove(storeId);
    _liveTelegramStoreIdByChat.removeWhere((_, id) => id == storeId);
    _liveQuotesByKey.removeWhere(
      (_, quote) =>
          quote.store.id == storeId ||
          quote.store.phoneWa.trim() == removed.phoneWa.trim(),
    );
    _finalizedLiveKeys.removeWhere((k) => k.startsWith('$storeId::'));
    _outOfStockLiveKeys.removeWhere((k) => k.startsWith('$storeId::'));
    _liveNegotiationRoundByStore.remove(storeId);
    _liveFinalizedStoreIds.remove(storeId);
    final remainingLiveStores = _activeLiveStoreIds();
    if (!liveNegotiationFinished &&
        remainingLiveStores.isNotEmpty &&
        remainingLiveStores.every(_liveFinalizedStoreIds.contains)) {
      liveNegotiationFinished = true;
      pendingNegotiationFinishAlert = true;
      stopTelegramPolling();
    }
    final run = activeRun;
    if (run != null) {
      activeRun = run.copyWith(
        selectedStoreIds:
            run.selectedStoreIds.where((id) => id != storeId).toSet(),
      );
    }
    await _storage.saveSubscribedStores(subscribedStores);
    _refreshActiveRunAfterStoreChange();
    snackbarMessage = 'Toko "${removed.name}" dihapus dari Toko Langganan.';
    notifyListeners();
    return true;
  }

  Future<bool> updateSubscribedStore({
    required String storeId,
    required String name,
    required String contact,
    String note = '',
  }) async {
    final cleanName = name.trim();
    final cleanContact = contact.trim().replaceAll(RegExp(r'\s+'), '');
    if (cleanName.isEmpty || cleanContact.isEmpty) {
      snackbarMessage = 'Nama toko dan nomor/Telegram Chat ID wajib diisi.';
      notifyListeners();
      return false;
    }
    final existing =
        subscribedStores.where((s) => s.id == storeId).firstOrNull;
    if (existing == null) return false;
    final duplicate = subscribedStores.any(
      (s) =>
          s.id != storeId &&
          (s.phoneWa.trim() == cleanContact ||
              s.name.toLowerCase() == cleanName.toLowerCase()),
    );
    if (duplicate) {
      snackbarMessage =
          'Toko "$cleanName" atau kontak $cleanContact sudah terdaftar.';
      notifyListeners();
      return false;
    }
    final updated = StoreProfile(
      id: existing.id,
      name: cleanName,
      phoneWa: cleanContact,
      reliabilityScore: existing.reliabilityScore,
      defaultDeliveryHour: existing.defaultDeliveryHour,
      defaultShippingFee: existing.defaultShippingFee,
      note: note.trim(),
    );
    subscribedStores =
        subscribedStores.map((s) => s.id == storeId ? updated : s).toList();
    if (existing.phoneWa.trim() != cleanContact) {
      _liveTelegramChatByStoreId.remove(storeId);
      _liveTelegramStoreIdByChat.removeWhere((_, id) => id == storeId);
    }
    _syncPolicyWhitelist();
    await _storage.saveSubscribedStores(subscribedStores);
    _refreshActiveRunAfterStoreChange();
    snackbarMessage = 'Toko "$cleanName" diperbarui.';
    notifyListeners();
    return true;
  }

  Future<void> resetSubscribedStoresToDefault() async {
    subscribedStores = List<StoreProfile>.from(MockStoreSimulator.stores);
    _syncPolicyWhitelist();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    _clearLiveRunState();
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;
    stopTelegramPolling();
    await _storage.saveSubscribedStores(subscribedStores);
    _refreshActiveRunAfterStoreChange();
    snackbarMessage = 'Toko langganan dikembalikan ke 2 toko simulasi bawaan.';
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

  Recipe? _findStrictRecipeMatch(String text) {
    final lower = text.toLowerCase();
    final stopWords = {
      'besok',
      'porsi',
      'menu',
      'antar',
      'sebelum',
      'jam',
      'beli',
      'pesan',
      'mau',
      'buat',
      'untuk'
    };
    final words = lower
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) =>
            w.length >= 2 && !stopWords.contains(w) && int.tryParse(w) == null)
        .toList();
    if (words.isEmpty) return null;

    // 1) Exact recipe name contained in user's prompt (e.g., "20 jus apel" -> "Jus Apel")
    for (final r in recipes) {
      final rLower = r.menuName.trim().toLowerCase();
      if (rLower.isEmpty) continue;
      if (RegExp(r'\b' + RegExp.escape(rLower) + r'\b').hasMatch(lower)) {
        return r;
      }
    }

    // 2) Strict all-words match (prevents "Jus Jeruk" from matching "Jus Apel" just because of "jus"!)
    for (final r in recipes) {
      final rWords = r.menuName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= 2 && !stopWords.contains(w))
          .toSet();
      if (rWords.isEmpty) continue;
      final userSet = words.toSet();
      if (userSet.length == rWords.length && userSet.containsAll(rWords)) {
        return r;
      }
    }
    return null;
  }

  int _extractPortionsOrDefault(String raw, int fallback) {
    final m = RegExp(r'\b(\d{1,4})\b').firstMatch(raw);
    if (m != null) {
      final val = int.tryParse(m.group(1)!);
      if (val != null && val > 0 && val <= 2000) return val;
    }
    return fallback;
  }

  String _cleanMenuNameFromText(String raw) {
    var cleaned = raw
        .replaceAll(
            RegExp(
                r'\b(besok|hari ini|porsi|antar|sebelum|jam|\d{1,2}[.:]\d{2}|\d+)\b',
                caseSensitive: false),
            ' ')
        .replaceAll(RegExp(r'[,.]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'Pesanan Khusus';
    return cleaned
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Future<void> runProcurementFromPrompt([String? customText]) async {
    final raw = (customText ?? orderPromptText).trim();
    final query = raw.isEmpty
        ? 'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.'
        : raw;

    orderPromptText = query;
    isAgentRunning = true;
    agentError = null;
    needsConfirmedByUser = false;
    _clearLiveRunState();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;
    stopTelegramPolling();
    notifyListeners();

    String? aiNote;
    String menuKeyword = _cleanMenuNameFromText(query);
    int parsedPortions = _extractPortionsOrDefault(query, 20);
    // Jam pengiriman WAJIB diatur manual oleh pengguna setiap kali buat pesanan baru
    // (tidak boleh otomatis terisi jam 06.00).
    const double parsedDeadline = 0.0;

    // 1. Try strict match against saved recipes first (0ms, no redundant API call!)
    Recipe? resolvedRecipe =
        _findStrictRecipeMatch(query) ?? _findStrictRecipeMatch(menuKeyword);

    if (resolvedRecipe != null) {
      aiNote =
          'Resep tersimpan "${resolvedRecipe.menuName}" ($parsedPortions porsi) dimuat otomatis.';
    } else {
      // 2. Menu not in saved recipes (e.g. "30 Taucho Cumi", "Jus Mangga") -> 1 clean Gemini draftRecipe call!
      final drafted = await _aiService.draftRecipe(menuKeyword);
      switch (drafted) {
        case AiSuccess<DraftRecipeAi>(:final data, :final modelUsed):
          final ingList = data.ingredients
              .map((ing) => RecipeIngredient(
                    key: DeterministicEngine.normalizeIngredientKey(ing.name),
                    displayName: ing.name,
                    category: IngredientCategory.fromName(ing.category),
                    gramsPerPortion: ing.gramsPerPortion,
                  ))
              .toList();
          resolvedRecipe = Recipe(
            id: _nextId('dyn_recipe'),
            menuName: data.menuName.isNotEmpty ? data.menuName : menuKeyword,
            fixedCostPerPortion: data.fixedCostPerPortion,
            ingredients: ingList.isNotEmpty
                ? ingList
                : [
                    RecipeIngredient(
                      key: DeterministicEngine.normalizeIngredientKey(
                          menuKeyword),
                      displayName: menuKeyword,
                      category: IngredientCategory.lainnya,
                      gramsPerPortion: 100.0,
                    ),
                  ],
          );

          // Auto-save newly AI-drafted menu into Menu & Resep so user doesn't have to retype it next time
          final alreadyExists = recipes.any(
            (r) =>
                r.menuName.trim().toLowerCase() ==
                resolvedRecipe!.menuName.trim().toLowerCase(),
          );
          if (!alreadyExists && ingList.isNotEmpty) {
            recipes = [resolvedRecipe, ...recipes];
            try {
              await _storage.saveRecipes(recipes);
            } catch (_) {}
            _appendTrace(
              'auto_save_recipe',
              AutonomyLevel.l1,
              TraceStatus.ok,
              'Menu "${resolvedRecipe.menuName}" otomatis disimpan',
              'Ditambahkan ke halaman Menu & Resep (${resolvedRecipe.ingredients.length} bahan).',
            );
            snackbarMessage =
                'Menu "${resolvedRecipe.menuName}" otomatis ditambahkan ke daftar Menu!';
          }

          aiNote =
              'Menu "${resolvedRecipe.menuName}" disusun & disimpan otomatis oleh Gemini ($modelUsed).';
          break;
        case AiError<DraftRecipeAi>(:final message):
          resolvedRecipe = Recipe(
            id: _nextId('dyn_recipe'),
            menuName: menuKeyword,
            fixedCostPerPortion: 1500,
            ingredients: [
              RecipeIngredient(
                key: DeterministicEngine.normalizeIngredientKey(menuKeyword),
                displayName: 'Bahan Utama $menuKeyword',
                category: IngredientCategory.lainnya,
                gramsPerPortion: 120.0,
              ),
            ],
          );
          aiNote =
              'Gagal memuat resep AI ($message). Silakan tambah bahan manual.';
          snackbarMessage =
              'AI gagal menyusun resep ($message). Coba tekan lagi.';
          break;
      }
    }

    _activeOverrideRecipe = resolvedRecipe;
    _activeOverridePortions = parsedPortions;
    _activeOverrideDeadline = parsedDeadline;
    deliveryTimeConfirmedByUser = false;

    _executeDeterministicRun(
      rawOrderText: query,
      scenario: selectedScenario,
      appliedRescueIds: const {},
      preserveNotice: true,
      aiParserNote: aiNote,
    );

    // Populate user-editable ingredient checklist (auto-deducting kitchen stock!)
    final run = activeRun;
    if (run != null) {
      editableNeeds = _buildStockAwareEditableNeeds(run.needs);
    }

    hasUserRunAgent = true;
    lastAiOrderSummary = aiNote;
    isAgentRunning = false;
    notifyListeners();
  }

  void toggleEditableNeed(String key) {
    editableNeeds = editableNeeds
        .map((e) => e.key == key ? e.copyWith(selected: !e.selected) : e)
        .toList();
    notifyListeners();
  }

  void updateEditableNeedQty(String key, double qtyKg) {
    final safe = qtyKg.clamp(0.1, 500.0);
    editableNeeds = editableNeeds
        .map((e) => e.key == key
            ? e.copyWith(quantityKg: double.parse(safe.toStringAsFixed(2)))
            : e)
        .toList();
    notifyListeners();
  }

  void addCustomEditableNeed(String rawName, double qtyKg) {
    final cleanName = rawName.trim();
    if (cleanName.isEmpty) return;
    final key = DeterministicEngine.normalizeIngredientKey(cleanName);
    final safeQty = qtyKg.clamp(0.1, 500.0);
    final existingIdx = editableNeeds.indexWhere((e) => e.key == key);
    if (existingIdx >= 0) {
      editableNeeds = editableNeeds
          .map((e) => e.key == key
              ? e.copyWith(
                  quantityKg: double.parse(safeQty.toStringAsFixed(2)),
                  selected: true,
                )
              : e)
          .toList();
    } else {
      editableNeeds = [
        ...editableNeeds,
        EditableNeedItem(
          key: key,
          name: cleanName,
          category: IngredientCategory.lainnya,
          quantityKg: double.parse(safeQty.toStringAsFixed(2)),
          selected: true,
        ),
      ];
    }
    notifyListeners();
  }

  void removeEditableNeed(String key) {
    editableNeeds = editableNeeds.where((e) => e.key != key).toList();
    notifyListeners();
  }

  bool confirmEditableNeeds() {
    if (!deliveryTimeConfirmedByUser || !activeMenuHasCustomSellPrice) {
      snackbarMessage =
          !deliveryTimeConfirmedByUser && !activeMenuHasCustomSellPrice
              ? 'Atur jam pengiriman dan harga jual menu dulu sebelum lanjut.'
              : !deliveryTimeConfirmedByUser
                  ? 'Atur jam pengiriman dulu sebelum lanjut.'
                  : 'Atur harga jual menu baru ini dulu sebelum lanjut.';
      notifyListeners();
      return false;
    }
    final chosen =
        editableNeeds.where((e) => e.selected && e.quantityKg > 0).toList();
    if (chosen.isEmpty) {
      snackbarMessage = 'Pilih minimal 1 bahan yang mau dibeli.';
      notifyListeners();
      return false;
    }
    final currentRun = activeRun;
    if (currentRun == null) return false;

    final portions = _activeOverridePortions ?? currentRun.portions;
    final customRecipe = Recipe(
      id: _activeOverrideRecipe?.id ?? _nextId('custom_recipe'),
      menuName: _activeOverrideRecipe?.menuName ?? currentRun.menuName,
      fixedCostPerPortion: _activeOverrideRecipe?.fixedCostPerPortion ??
          currentRun.breakdown.fixedCostPerPortion,
      sellPricePerPortion: _activeOverrideRecipe?.sellPricePerPortion ??
          currentRun.breakdown.sellPricePerPortion,
      ingredients: chosen
          .map((e) => RecipeIngredient(
                key: e.key,
                displayName: e.name,
                category: e.category,
                gramsPerPortion: (e.quantityKg * 1000.0) / math.max(1, portions),
              ))
          .toList(),
    );
    _activeOverrideRecipe = customRecipe;
    needsConfirmedByUser = true;
    _clearLiveRunState();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;

    _executeDeterministicRun(
      rawOrderText: currentRun.rawOrderText,
      scenario: selectedScenario,
      appliedRescueIds: const {},
      preserveNotice: false,
      preserveGate1: false,
    );
    notifyListeners();
    return true;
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
    final (detRecipe, detPortions, detDeadline) =
        DeterministicEngine.parseOrderDeterministic(rawOrderText, recipes);
    final recipe = _activeOverrideRecipe ?? detRecipe;
    final portions = _activeOverridePortions ?? detPortions;
    final deadlineHour = _activeOverrideDeadline ?? detDeadline;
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
    final bands = MockStoreSimulator.referencePriceBands(
      scenario,
      livePrices: liveMarketPrices,
    );
    final liveBandCount =
        bands.values.where((b) => b.source.contains('Bapanas')).length;
    final fallbackBandCount = bands.values.length - liveBandCount;
    addTrace(
      'fetch_reference_prices',
      AutonomyLevel.l0,
      scenario == ScenarioType.dNoRefPrice ? TraceStatus.warn : TraceStatus.ok,
      scenario == ScenarioType.dNoRefPrice
          ? 'Rujukan kosong — tidak menilai kewajaran'
          : liveBandCount > 0
              ? 'Pita harga rujukan live dimuat ($liveBandCount live • $fallbackBandCount fallback)'
              : 'Pita harga rujukan fallback dimuat',
      scenario == ScenarioType.dNoRefPrice
          ? 'API rujukan gagal dan cache kosong. Penawaran tetap dibandingkan tanpa menebak pita.'
          : '${liveBandCount > 0 ? 'Sumber live: Panel Harga Bapanas • Fallback sintetis untuk bahan tanpa data live. ' : 'Bapanas belum termuat — memakai fallback sintetis. '}'
              '${bands.values.map((b) => '${b.ingredientName}: Rp${b.minPrice ~/ 1000}rb–${b.maxPrice ~/ 1000}rb').join(' • ')}',
    );

    // 4. request_quotes & parse_quote_reply
    final extraStores =
        subscribedStores.where((store) => !_isBuiltInStore(store)).toList();
    final baseQuotes = MockStoreSimulator.generateQuotes(
      needs: needs,
      priceBands: bands,
      deadlineHour: deadlineHour,
      weights: profile.weights,
      scenario: scenario,
      extraStores: extraStores,
      overrideStores: subscribedStores,
    );
    // Baseline spend = keranjang awal dari penawaran katalog sebelum negosiasi
    // live, pilihan format beli, dan opsi penghematan diterapkan.
    final baselineBasket = DeterministicEngine.buildOptimalBasket(
      needs: needs,
      quotes: baseQuotes,
      deadlineHour: deadlineHour,
      weights: profile.weights,
    );
    final baselineSpend = baselineBasket.fold<int>(
      0,
      (sum, item) => sum + item.lineTotalWithShipping,
    );
    final rawQuotes = _liveQuotesByKey.isEmpty
        ? baseQuotes
        : [
            ..._liveQuotesByKey.values,
            ...baseQuotes.where(
              (q) => q.store.id != 'telegram_live',
            ),
          ];
    // Enforce the Kelola Toko Langganan whitelist across the whole pipeline,
    // including custom stores added by the owner and incoming live quotes.
    final quotes = rawQuotes.where((q) => isSubscribedStore(q.store)).toList();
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
    final effectiveTranscript = effectiveGate1Approved
        ? previousRun!.chatTranscript
        : <StoreChatMessage>[];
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
    final aboveBandCount = quotes
        .where((q) => q.priceBandStatus == PriceBandStatus.aboveBand)
        .length;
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
    // Respect Gate 1 selected stores when Gate 1 is approved, and prioritize live Telegram quotes
    final scopedQuotes = effectiveGate1Approved && effectiveSelectedStores.isNotEmpty
        ? quotes
            .where((q) =>
                effectiveSelectedStores.contains(q.store.id) ||
                q.store.id == 'telegram_live')
            .toList()
        : quotes;
    final baseBasketQuotes = scopedQuotes.isNotEmpty ? scopedQuotes : quotes;

    final liveQuotes = _liveQuotesByKey.values
        .where((q) => isSubscribedStore(q.store))
        .toList();
    final liveIngredientKeys =
        liveQuotes.map((q) => q.ingredientKey).toSet();
    final effectiveQuotesForBasket = liveQuotes.isNotEmpty
        ? [
            ...liveQuotes,
            ...baseBasketQuotes.where(
              (q) =>
                  q.store.id != 'telegram_live' &&
                  !liveIngredientKeys.contains(q.ingredientKey),
            ),
          ]
        : baseBasketQuotes;

    final effectiveFormatOverrides = formatOverrides ??
        (preserveGate1 && previousRun != null
            ? previousRun.purchaseFormatOverrides
            : const <String, String>{});
    var basketItems = DeterministicEngine.buildOptimalBasket(
      needs: needs,
      quotes: effectiveQuotesForBasket,
      deadlineHour: deadlineHour,
      weights: profile.weights,
    );
    basketItems = DeterministicEngine.applyPurchaseFormatOptions(
      basketItems,
      effectiveFormatOverrides,
    );

    // Apply dynamic rescue trims (opt_main_trim / opt_sub_trim) to top-cost items
    if (appliedRescueIds.contains('opt_main_trim') ||
        appliedRescueIds.contains('opt_sub_trim')) {
      final sortedBySubtotal = List<BasketItem>.from(basketItems)
        ..sort((a, b) => b.lineSubtotal.compareTo(a.lineSubtotal));
      final top1Key = sortedBySubtotal.isNotEmpty
          ? sortedBySubtotal[0].ingredientKey
          : null;
      final top2Key = sortedBySubtotal.length > 1
          ? sortedBySubtotal[1].ingredientKey
          : null;
      basketItems = basketItems.map((item) {
        if (appliedRescueIds.contains('opt_main_trim') &&
            item.ingredientKey == top1Key) {
          final q = double.parse((item.quantityKg * 0.85).toStringAsFixed(2));
          return item.copyWith(
            quantityKg: q,
            lineSubtotal: (q * item.unitPrice).round(),
          );
        }
        if (appliedRescueIds.contains('opt_sub_trim') &&
            item.ingredientKey == top2Key) {
          final q = double.parse((item.quantityKg * 0.88).toStringAsFixed(2));
          return item.copyWith(
            quantityKg: q,
            lineSubtotal: (q * item.unitPrice).round(),
          );
        }
        return item;
      }).toList();
    }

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

    // 8. compute_portion_cost & propose_rescue_options (using per-menu sell price!)
    final menuSellPrice =
        recipe.sellPricePerPortion ?? profile.sellPricePerPortion;
    final effectiveSellPrice = appliedRescueIds.contains('opt_price_up')
        ? menuSellPrice + 1000
        : menuSellPrice;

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
      sellPricePerPortion: menuSellPrice,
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
      baselineSpend: baselineSpend,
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

  List<StoreChatMessage> _buildSimulatedGate1Messages({
    required ProcurementRun run,
    required List<StoreProfile> stores,
    required WhatsAppMode channel,
    required String now,
    required String businessName,
    required String needsSummary,
  }) {
    final messages = <StoreChatMessage>[];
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
    return messages;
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

    final seenStoreIds = <String>{};
    final stores = <StoreProfile>[];
    for (final q in run.quotes) {
      if (selectedIds.contains(q.store.id) &&
          isSubscribedStore(q.store) &&
          seenStoreIds.add(q.store.id)) {
        stores.add(q.store);
      }
    }
    if (stores.isEmpty) {
      snackbarMessage =
          'Tidak ada toko terpilih yang terdaftar di Toko Langganan.';
      notifyListeners();
      return;
    }

    final needsSummary = run.needs
        .take(3)
        .map((n) => '${n.name} ${formatKg(n.quantityKg)}')
        .join(', ');

    // --- LIVE 2-WAY TELEGRAM MODE ---
    if (channel == WhatsAppMode.telegram &&
        TelegramChannelAdapter.isConfigured()) {
      final itemizedLines = run.needs
          .map((n) => '- ${n.name}: ${formatKg(n.quantityKg)}')
          .join('\n');

      // Snapshot latest update_id BEFORE sending so we only read fresh replies
      _lastTelegramUpdateId =
          await TelegramChannelAdapter.fetchLatestUpdateId();
      _liveTelegramChatByStoreId.clear();
      _liveTelegramStoreIdByChat.clear();

      // Owner-added stores use their own Telegram Chat ID first so replies map
      // back to the right custom store; built-in stores share the default chat.
      final orderedStores = [
        ...stores.where((store) => !_isBuiltInStore(store)),
        ...stores.where(_isBuiltInStore),
      ];
      final liveMessages = <StoreChatMessage>[];
      final fallbackStores = <StoreProfile>[];
      final liveNotes = <String>[];
      final usedChatIds = <String>{};
      var usedDefaultChat = false;

      for (final store in orderedStores) {
        final builtIn = _isBuiltInStore(store);
        String? targetChat;
        if (builtIn) {
          if (usedDefaultChat) {
            fallbackStores.add(store);
            continue;
          }
          targetChat = _activeTelegramChatId;
          if (!TelegramChannelAdapter.isValidChatId(targetChat)) {
            targetChat = TelegramChannelAdapter.defaultChatId;
          }
        } else {
          final contact = store.phoneWa.trim();
          if (TelegramChannelAdapter.isValidChatId(contact)) {
            targetChat = contact;
          } else {
            fallbackStores.add(store);
            _appendTrace(
              'gate1_contact_stores (fallback)',
              AutonomyLevel.l1,
              TraceStatus.warn,
              'Chat ID Telegram ${store.name} tidak valid',
              'Kontak "${store.phoneWa}" bukan Chat ID Telegram numerik — memakai simulasi.',
            );
            continue;
          }
        }
        if (targetChat != null && usedChatIds.contains(targetChat)) {
          // Chat already targeted for another store in this run.
          fallbackStores.add(store);
          continue;
        }

        final inquiryText = _formatGate1InquiryText(
          greetingTarget: builtIn ? 'kak' : store.name,
          businessName: businessName,
          deadlineHour: run.deadlineHour,
          itemizedLines: itemizedLines,
        );
        final result = await TelegramChannelAdapter.sendMessage(
          chatId: targetChat,
          text: inquiryText,
        );
        switch (result) {
          case SentTelegram(:final note, :final chatId):
            if (builtIn) usedDefaultChat = true;
            usedChatIds.add(chatId);
            _activeTelegramChatId = chatId;
            _liveTelegramChatByStoreId[store.id] = chatId;
            _liveTelegramStoreIdByChat[chatId] = store.id;
            liveNotes.add(note);
            final scheduleNote = run.deadlineHour <= 0.1
                ? 'jadwal fleksibel'
                : 'antar sebelum ${formatHour(run.deadlineHour)}';
            liveMessages.add(
              StoreChatMessage(
                id: _nextId('msg'),
                storeId: store.id,
                storeName: store.name,
                fromAgent: true,
                isBindingOrder: false,
                text:
                    'Tanya harga & stok bahan ($needsSummary), $scheduleNote. Belum memesan.',
                channelCode: 'telegram',
                timestampLabel: now,
              ),
            );
            break;
          case FallbackToSim(:final reason):
            fallbackStores.add(store);
            _appendTrace(
              'gate1_contact_stores (fallback)',
              AutonomyLevel.l1,
              TraceStatus.warn,
              'Telegram fallback ke simulasi (${store.name})',
              reason,
            );
            break;
        }
      }

      if (liveMessages.isNotEmpty) {
        final fallbackMessages = _buildSimulatedGate1Messages(
          run: run,
          stores: fallbackStores,
          channel: WhatsAppMode.telegram,
          now: now,
          businessName: businessName,
          needsSummary: needsSummary,
        );
        final chatIdsList = liveMessages
            .map((m) => _liveTelegramChatByStoreId[m.storeId] ?? '-')
            .join(', ');
        _appendTrace(
          'gate1_contact_stores (Telegram Live)',
          AutonomyLevel.l1,
          TraceStatus.ok,
          'Pertanyaan dikirim real-time ke ${liveMessages.length} toko via Telegram',
          'Chat: $chatIdsList. Menunggu balasan asli toko. Semua balasan dipindai dari prompt-injection & whitelist Toko Langganan.',
        );
        activeRun = run.copyWith(
          gate1Approved: true,
          chatTranscript: [...liveMessages, ...fallbackMessages],
          activeChannelCode: 'telegram',
          channelFallbackNotice: fallbackStores.isEmpty
              ? liveNotes.first
              : '${liveNotes.first} ${fallbackStores.length} toko lain memakai simulasi.',
        );
        _startTelegramPolling();
        snackbarMessage =
            'Terkirim ke Telegram (${liveMessages.length} toko)! Balas di chat bot untuk update harga real-time.';
        notifyListeners();
        return;
      }
    }

    final messages = _buildSimulatedGate1Messages(
      run: run,
      stores: stores,
      channel: channel,
      now: now,
      businessName: businessName,
      needsSummary: needsSummary,
    );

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
      final result = await TelegramChannelAdapter.sendMessage(
          chatId: null, text: sampleText);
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
      final scheduleLine = run.deadlineHour <= 0.1
          ? 'sesuai jadwal toko'
          : 'sebelum ${formatHour(run.deadlineHour)}';
      return StoreChatMessage(
        id: _nextId('msg'),
        storeId: storeItems.first.storeId,
        storeName: storeName,
        fromAgent: true,
        isBindingOrder: true,
        text:
            'PESANAN FINAL (G2 #${run.cartHash.substring(0, 8)})\n'
            'Pengiriman: $scheduleLine\n\n'
            'Daftar Pesanan: $itemSummary\n'
            'Total: ${formatRupiah(subtotal)}\n\n'
            'Alamat Pengiriman:\n${profile.fullDeliveryAddress}\n'
            'Penerima: ${profile.ownerName}\n\n'
            'Pembayaran langsung oleh pemilik.',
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
    _addNotification(newNotif);
    snackbarMessage =
        'Gerbang 2 disetujui! Pesanan final tercatat & siap dibagikan.';
    notifyListeners();

    if (profile.whatsappMode == WhatsAppMode.telegram) {
      awaitingStorePostConfirm = true;
      isOrderReceived = false;
      receivedItemIndexes.clear();
      receivedStoreIds.clear();
      postOrderStatusNote =
          'Menunggu konfirmasi kesiapan dari toko di Telegram...';
      final liveStoreIds = _liveTelegramChatByStoreId.keys.toSet();

      if (liveStoreIds.isNotEmpty) {
        // Send each live store only the items assigned to it on its own chat.
        final chatToStoreIds = <String, List<String>>{};
        for (final storeId in liveStoreIds) {
          final chatId = _liveTelegramChatByStoreId[storeId];
          if (chatId == null || chatId.isEmpty) continue;
          chatToStoreIds.putIfAbsent(chatId, () => []).add(storeId);
        }

        String? lastNote;
        for (final target in chatToStoreIds.entries) {
          final storeItems = target.value
              .expand((id) => groupedByStore[id] ?? const <BasketItem>[])
              .toList();
          if (storeItems.isEmpty) continue;
          final itemsLines = storeItems
              .map((it) =>
                  '• ${it.ingredientName}: ${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} (${formatRupiah(it.lineSubtotal)})')
              .join('\n');
          final subtotal = storeItems.fold<int>(
            0,
            (sum, e) => sum + e.lineTotalWithShipping,
          );
          final summary = _formatGate2ConfirmText(
            hashShort: run.cartHash.substring(0, 8),
            deadlineHour: run.deadlineHour,
            itemsLines: itemsLines,
            totalAmount: subtotal,
          );
          final result = await TelegramChannelAdapter.sendMessage(
            chatId: target.key,
            text: summary,
          );
          lastNote = switch (result) {
            SentTelegram(:final note) => note,
            FallbackToSim(:final reason) => reason,
          };
        }
        if (activeRun != null && lastNote != null) {
          activeRun = activeRun!.copyWith(channelFallbackNotice: lastNote);
          notifyListeners();
        }
        _startTelegramPolling();
      } else {
        final itemsLines = run.items
            .map((it) =>
                '• ${it.ingredientName}: ${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} (${formatRupiah(it.lineSubtotal)})')
            .join('\n');
        final summary = _formatGate2ConfirmText(
          hashShort: run.cartHash.substring(0, 8),
          deadlineHour: run.deadlineHour,
          itemsLines: itemsLines,
          totalAmount: run.totalSpend,
        );
        final result = await TelegramChannelAdapter.sendMessage(
          chatId: _activeTelegramChatId,
          text: summary,
        );
        final notice = switch (result) {
          SentTelegram(:final note) => note,
          FallbackToSim(:final reason) => reason,
        };
        if (activeRun != null) {
          activeRun = activeRun!.copyWith(channelFallbackNotice: notice);
          notifyListeners();
        }
        _startTelegramPolling();
      }
    }
    return PolicyDecision.allow('Pesanan terkonfirmasi & tercatat.');
  }

  /// Called by the user after goods physically arrive: sends a polite thank-you
  /// closing message to each live Telegram store involved, then stops monitoring.
  Future<void> markOrderReceivedByUser() async {
    final run = activeRun;
    final code = (run != null && run.cartHash.length >= 8)
        ? run.cartHash.substring(0, 8)
        : 'order';
    final thankYouMsg =
        'Halo kak, pesanan kami (kode #$code) sudah diterima dengan baik. Terima kasih banyak ya kak, sukses selalu.';

    if (run != null && profile.whatsappMode == WhatsAppMode.telegram) {
      final sentChats = <String>{};
      final addedBubbles = <StoreChatMessage>[];
      final targetStoreIds = run.items.map((e) => e.storeId).toSet();

      for (final sid in targetStoreIds) {
        if (receivedStoreIds.contains(sid)) continue;
        receivedStoreIds.add(sid);
        final chatId = _liveTelegramChatByStoreId[sid] ??
            telegramChatIdForStore(sid);
        if (chatId == null || chatId.isEmpty || sentChats.contains(chatId)) {
          continue;
        }
        sentChats.add(chatId);
        await TelegramChannelAdapter.sendMessage(
          chatId: chatId,
          text: thankYouMsg,
        );
        final storeName = run.items
                .where((it) => it.storeId == sid)
                .firstOrNull
                ?.storeName ??
            'Toko';
        addedBubbles.add(
          StoreChatMessage(
            id: _nextId('msg'),
            storeId: sid,
            storeName: storeName,
            fromAgent: true,
            isBindingOrder: false,
            text: thankYouMsg,
            channelCode: 'telegram',
            timestampLabel: _nowTimeString(),
          ),
        );
      }

      if (addedBubbles.isNotEmpty && activeRun != null) {
        activeRun = activeRun!.copyWith(
          chatTranscript: [...activeRun!.chatTranscript, ...addedBubbles],
        );
      }
    }

    isOrderReceived = true;
    awaitingStorePostConfirm = false;
    postOrderStatusNote =
        'Pesanan selesai! Semua bahan sudah diterima dan diskusi toko ditutup.';
    liveAgentEventBanner = postOrderStatusNote;
    liveAgentEventIsAlert = false;
    stopTelegramPolling();
    unawaited(syncActiveChatToHistory());
    snackbarMessage =
        'Pesanan selesai! Chat toko ditutup hingga Anda membuat pesanan baru.';
    notifyListeners();
  }

  /// Toggles receipt status for a single item in Step 4 (after Gate 2).
  /// When ALL items belonging to a specific store are checked, sends a thank-you
  /// receipt confirmation ONLY to that store and locks it from further bot replies.
  Future<void> toggleOrderItemReceived(int itemIndex) async {
    final run = activeRun;
    if (run == null ||
        run.approvalStatus != ApprovalStatus.confirmed ||
        isOrderReceived) {
      return;
    }
    if (itemIndex < 0 || itemIndex >= run.items.length) return;
    final storeId = run.items[itemIndex].storeId;
    if (receivedStoreIds.contains(storeId)) return;
    if (receivedItemIndexes.contains(itemIndex)) {
      receivedItemIndexes.remove(itemIndex);
      notifyListeners();
      return;
    }
    receivedItemIndexes.add(itemIndex);
    notifyListeners();
    await _checkAndFinalizeStoreReceipt(storeId);
  }

  /// Marks every item belonging to [storeId] as received at once ("Semua diterima"),
  /// sends the thank-you confirmation ONLY to that store, and closes its chat.
  Future<void> markAllStoreItemsReceived(String storeId) async {
    final run = activeRun;
    if (run == null ||
        run.approvalStatus != ApprovalStatus.confirmed ||
        isOrderReceived) {
      return;
    }
    for (var i = 0; i < run.items.length; i++) {
      if (run.items[i].storeId == storeId) {
        receivedItemIndexes.add(i);
      }
    }
    notifyListeners();
    await _checkAndFinalizeStoreReceipt(storeId);
  }

  Future<void> _checkAndFinalizeStoreReceipt(String storeId) async {
    final run = activeRun;
    if (run == null || receivedStoreIds.contains(storeId)) return;
    final storeIndices = <int>[];
    String storeName = 'Toko';
    for (var i = 0; i < run.items.length; i++) {
      if (run.items[i].storeId == storeId) {
        storeIndices.add(i);
        storeName = run.items[i].storeName;
      }
    }
    if (storeIndices.isEmpty) return;
    final allCheckedForStore = storeIndices.every(receivedItemIndexes.contains);
    if (!allCheckedForStore) return;

    receivedStoreIds.add(storeId);
    final chatId =
        _liveTelegramChatByStoreId[storeId] ?? telegramChatIdForStore(storeId);
    if (chatId != null &&
        chatId.isNotEmpty &&
        TelegramChannelAdapter.isConfigured()) {
      final orderCode = run.cartHash.length >= 8
          ? run.cartHash.substring(0, 8)
          : 'order';
      final thankYouMsg =
          'Terima kasih banyak Kak ($storeName), seluruh pesanan #$orderCode dari ${profile.businessName} sudah kami terima dengan baik. Semoga laris terus ya Kak!';
      await TelegramChannelAdapter.sendMessage(
        chatId: chatId,
        text: thankYouMsg,
      );
      final bubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: storeId,
        storeName: storeName,
        fromAgent: true,
        isBindingOrder: false,
        text: thankYouMsg,
        channelCode: 'telegram',
        timestampLabel: _nowTimeString(),
      );
      if (activeRun != null) {
        activeRun = activeRun!.copyWith(
          chatTranscript: [...activeRun!.chatTranscript, bubble],
        );
      }
      unawaited(syncActiveChatToHistory());
    }

    postOrderStatusNote = areAllOrderItemsReceived
        ? 'Semua bahan dari semua toko sudah diterima! Tekan "Pesanan Selesai" untuk menutup pesanan.'
        : 'Pesanan dari $storeName sudah diterima & ucapan terima kasih terkirim. Menunggu toko lain.';
    liveAgentEventBanner = postOrderStatusNote;
    liveAgentEventIsAlert = false;
    snackbarMessage =
        'Pesanan $storeName diterima! Ucapan terima kasih terkirim ke $storeName.';
    notifyListeners();
  }

  /// Sends a targeted Telegram inquiry to [storeId] when some items have arrived
  /// and one or more items are still missing.
  Future<void> askStoreAboutMissingItems(String storeId) async {
    final run = activeRun;
    if (run == null || run.approvalStatus != ApprovalStatus.confirmed) return;

    final receivedNames = <String>[];
    final missingNames = <String>[];
    String storeName = 'Toko';
    for (var i = 0; i < run.items.length; i++) {
      final it = run.items[i];
      if (it.storeId != storeId) continue;
      storeName = it.storeName;
      if (receivedItemIndexes.contains(i)) {
        receivedNames.add(it.ingredientName);
      } else {
        missingNames.add(it.ingredientName);
      }
    }
    if (missingNames.isEmpty) return;

    final msgText = receivedNames.isNotEmpty
        ? 'Halo Kak ($storeName), pesanan yang baru kami terima baru ${receivedNames.length} bahan (${receivedNames.join(', ')}). Untuk ${missingNames.join(', ')} apakah masih di jalan atau ada kendala ya Kak?'
        : 'Halo Kak ($storeName), boleh info status pengiriman untuk ${missingNames.join(', ')} ya Kak?';

    final chatId =
        _liveTelegramChatByStoreId[storeId] ?? telegramChatIdForStore(storeId);
    if (chatId != null &&
        chatId.isNotEmpty &&
        TelegramChannelAdapter.isConfigured()) {
      await TelegramChannelAdapter.sendMessage(
        chatId: chatId,
        text: msgText,
      );
    }

    final bubble = StoreChatMessage(
      id: _nextId('msg'),
      storeId: storeId,
      storeName: storeName,
      fromAgent: true,
      isBindingOrder: false,
      text: msgText,
      channelCode: 'telegram',
      timestampLabel: _nowTimeString(),
    );
    activeRun = run.copyWith(
      chatTranscript: [...run.chatTranscript, bubble],
    );
    postOrderStatusNote =
        'Agen menanyakan ${missingNames.join(', ')} yang belum diterima ke $storeName.';
    liveAgentEventBanner = postOrderStatusNote;
    liveAgentEventIsAlert = true;
    snackbarMessage = 'Pesan pengecekan bahan kurang terkirim ke $storeName.';
    unawaited(syncActiveChatToHistory());
    notifyListeners();
  }

  /// Handles post-order delivery issues from the owner.
  /// If the owner mentions or picks a replacement store (e.g. "pindah ke Toko
  /// Jaya aja"), the agent ACTUALLY updates `activeRun.items` (recomputing
  /// totals & margin), notifies the original store to drop that item, AND
  /// automatically sends the new order to the replacement store on Telegram!
  Future<void> reportDeliveryIssueToStore({
    required String issueText,
    String? storeId,
    String? replacementStoreId,
  }) async {
    final trimmed = issueText.trim();
    final run = activeRun;
    if (trimmed.isEmpty || run == null) return;

    final targetItem = (storeId != null)
        ? run.items.where((it) => it.storeId == storeId).firstOrNull
        : run.items.firstOrNull;
    final origStoreId = targetItem?.storeId ?? storeId ?? 'telegram_live';
    final origStoreName = targetItem?.storeName ?? 'Toko';
    final orderCode = run.cartHash.length >= 8
        ? run.cartHash.substring(0, 8)
        : 'order';

    // 1) Detect replacement store from explicit chip OR text mention
    StoreProfile? replacementStore;
    if (replacementStoreId != null) {
      replacementStore = subscribedStores
          .where((s) => s.id == replacementStoreId && s.id != origStoreId)
          .firstOrNull;
    }
    if (replacementStore == null) {
      final lowerIssue = trimmed.toLowerCase();
      for (final s in subscribedStores) {
        if (s.id == origStoreId) continue;
        final sLower = s.name.toLowerCase();
        final shortTokens = sLower
            .split(RegExp(r'\s+'))
            .where((w) => w.length >= 3 && w != 'toko' && w != 'kak');
        if (lowerIssue.contains(sLower) ||
            shortTokens.any((tok) => lowerIssue.contains(tok))) {
          replacementStore = s;
          break;
        }
      }
    }

    isOrderReceived = false;
    awaitingStorePostConfirm = true;
    isSendingTelegram = true;
    notifyListeners();

    // 2) REAL REROUTING FLOW: move affected item(s) to replacementStore,
    //    notify original store, and send new order to replacementStore!
    if (replacementStore != null) {
      final searchCorpus =
          '${trimmed.toLowerCase()} ${(postOrderStatusNote ?? '').toLowerCase()}';
      final origItems =
          run.items.where((it) => it.storeId == origStoreId).toList();

      // Match specific ingredient(s) mentioned in complaint or store's alert
      var affectedItems = origItems.where((it) {
        final nameLower = it.ingredientName.toLowerCase();
        final words =
            nameLower.split(RegExp(r'\s+')).where((w) => w.length >= 3);
        return searchCorpus.contains(nameLower) ||
            words.any((w) => searchCorpus.contains(w));
      }).toList();
      if (affectedItems.isEmpty && origItems.isNotEmpty) {
        affectedItems = [origItems.first];
      }

      final affectedKeys = affectedItems.map((e) => e.ingredientKey).toSet();
      final repStore = replacementStore;
      final newItems = <BasketItem>[];

      for (final it in run.items) {
        if (it.storeId == origStoreId &&
            affectedKeys.contains(it.ingredientKey)) {
          // Prefer replacement store's live quote price if already negotiated
          final liveRepQuote =
              _liveQuotesByKey[_liveQuoteKey(repStore.id, it.ingredientKey)];
          final newUnitPrice = liveRepQuote?.unitPrice ?? it.unitPrice;
          final newShipping = liveRepQuote?.shippingFee ?? 0;
          final newDelivery =
              liveRepQuote?.deliveryHour ?? repStore.defaultDeliveryHour;
          final newSubtotal = (it.quantityKg * newUnitPrice).round();
          newItems.add(
            BasketItem(
              ingredientKey: it.ingredientKey,
              ingredientName: it.ingredientName,
              storeId: repStore.id,
              storeName: repStore.name,
              storePhoneWa: repStore.phoneWa,
              quantityKg: it.quantityKg,
              unitPrice: newUnitPrice,
              shippingFee: newShipping,
              deliveryHour: newDelivery,
              lineSubtotal: newSubtotal,
              priceBandStatus: it.priceBandStatus,
              unitLabel: it.unitLabel,
              purchaseOptionId: it.purchaseOptionId,
              purchaseOptions: it.purchaseOptions,
            ),
          );
        } else {
          newItems.add(it);
        }
      }

      final newTotalSpend = newItems.fold<int>(
        0,
        (sum, e) => sum + e.lineTotalWithShipping,
      );
      final newBreakdown = DeterministicEngine.computePortionCost(
        items: newItems,
        portions: run.portions,
        fixedCostPerPortion: run.breakdown.fixedCostPerPortion,
        sellPricePerPortion: run.breakdown.sellPricePerPortion,
        maxCostRatio: profile.maxCostRatio,
      );
      final newHash = DeterministicEngine.computeCartHash(
        items: newItems,
        portions: run.portions,
        sellPrice: run.breakdown.sellPricePerPortion,
        appliedRescueIds: run.appliedRescueIds,
      );

      final movedItems = newItems
          .where((it) =>
              it.storeId == repStore.id &&
              affectedKeys.contains(it.ingredientKey))
          .toList();
      final remainingOrigItems =
          newItems.where((it) => it.storeId == origStoreId).toList();

      final movedSummary = movedItems
          .map((it) =>
              '• ${it.ingredientName}: ${DeterministicEngine.formatQtyPlain(it.quantityKg, it.unitLabel)} (${formatRupiah(it.lineSubtotal)})')
          .join('\n');
      final movedNames = movedItems.map((e) => e.ingredientName).join(', ');
      final movedTotal = movedItems.fold<int>(
        0,
        (sum, e) => sum + e.lineTotalWithShipping,
      );

      final msgToOrig = remainingOrigItems.isNotEmpty
          ? 'Halo kak, terkait kendala stok $movedNames, untuk item $movedNames kami alihkan ke toko lain ya kak. Pesanan bahan lainnya (${remainingOrigItems.map((e) => e.ingredientName).join(', ')}) tetap lanjut. Terima kasih kak.'
          : 'Halo kak, terkait kendala stok $movedNames, pesanan $movedNames kami alihkan ke toko lain ya kak. Terima kasih banyak infonya.';

      final repScheduleLine = run.deadlineHour <= 0.1
          ? 'sesuai jadwal toko'
          : 'sebelum ${formatHour(run.deadlineHour)}';
      final msgToRep =
          'Halo ${repStore.name}, kami dari ${profile.businessName} ingin memesan tambahan (kode #${newHash.substring(0, 8)}).\n'
          'Pengiriman: $repScheduleLine.\n\n'
          'Daftar Pesanan:\n'
          '$movedSummary\n\n'
          'Total: ${formatRupiah(movedTotal)}\n\n'
          'Alamat Pengiriman:\n'
          '${profile.fullDeliveryAddress}\n'
          'Penerima: ${profile.ownerName}\n\n'
          'Mohon konfirmasi ketersediaan & kesiapannya ya kak, terima kasih.';

      final addedBubbles = <StoreChatMessage>[];
      final isTg = profile.whatsappMode == WhatsAppMode.telegram;

      if (isTg) {
        final origChat = _liveTelegramChatByStoreId[origStoreId] ??
            telegramChatIdForStore(origStoreId);
        if (origChat != null && origChat.isNotEmpty) {
          await TelegramChannelAdapter.sendMessage(
            chatId: origChat,
            text: msgToOrig,
          );
        }
        final repChat = _liveTelegramChatByStoreId[repStore.id] ??
            telegramChatIdForStore(repStore.id);
        if (repChat != null && repChat.isNotEmpty) {
          _liveTelegramChatByStoreId[repStore.id] = repChat;
          _liveTelegramStoreIdByChat[repChat] = repStore.id;
          await TelegramChannelAdapter.sendMessage(
            chatId: repChat,
            text: msgToRep,
          );
        }
        _startTelegramPolling();
      }

      addedBubbles.add(
        StoreChatMessage(
          id: _nextId('msg'),
          storeId: origStoreId,
          storeName: origStoreName,
          fromAgent: true,
          isBindingOrder: false,
          text: msgToOrig,
          channelCode: isTg ? 'telegram' : 'sim',
          timestampLabel: _nowTimeString(),
        ),
      );
      addedBubbles.add(
        StoreChatMessage(
          id: _nextId('msg'),
          storeId: repStore.id,
          storeName: repStore.name,
          fromAgent: true,
          isBindingOrder: true,
          text: msgToRep,
          channelCode: isTg ? 'telegram' : 'sim',
          timestampLabel: _nowTimeString(),
        ),
      );

      // Update activeRun, shoppingListText & orderHistory with the new store split
      final updatedRun = ProcurementRun(
        runId: run.runId,
        idempotencyKey: run.idempotencyKey,
        rawOrderText: run.rawOrderText,
        menuName: run.menuName,
        portions: run.portions,
        deadlineHour: run.deadlineHour,
        scenario: run.scenario,
        priceBands: run.priceBands,
        needs: run.needs,
        quotes: run.quotes,
        negotiations: run.negotiations,
        items: newItems,
        totalSpend: newTotalSpend,
        baselineSpend: run.baselineSpend,
        exceedsDailyCap: newTotalSpend > profile.dailySpendCap,
        breakdown: newBreakdown,
        rescueOptions: run.rescueOptions,
        rescueCombos: run.rescueCombos,
        appliedRescueIds: run.appliedRescueIds,
        cartHash: newHash,
        approvalStatus: run.approvalStatus,
        mismatch: run.mismatch,
        includesRecipeChangeL2: run.includesRecipeChangeL2,
        aiExplanation: run.aiExplanation,
        recommendedStoreIds: newItems.map((e) => e.storeId).toSet(),
        selectedStoreIds: {...run.selectedStoreIds, repStore.id},
        gate1Approved: run.gate1Approved,
        chatTranscript: [...run.chatTranscript, ...addedBubbles],
        activeChannelCode: run.activeChannelCode,
        channelFallbackNotice: run.channelFallbackNotice,
        purchaseFormatOverrides: run.purchaseFormatOverrides,
      );
      activeRun = updatedRun;
      shoppingListText = _generateShoppingListFor(updatedRun);
      await _persistOrderRecord(updatedRun, ApprovalStatus.confirmed);

      isSendingTelegram = false;
      postOrderStatusNote =
          '$movedNames dialihkan dari $origStoreName → ${repStore.name}! Pesanan otomatis dikirim ke ${repStore.name}.';
      liveAgentEventBanner = postOrderStatusNote;
      liveAgentEventIsAlert = false;
      snackbarMessage =
          '$movedNames berhasil dialihkan & dipesan ke ${repStore.name}!';
      notifyListeners();
      return;
    }

    // 3) CANCEL-ITEM INTENT (e.g., "susu kentalnya gak usah / batal aja")
    final lowerTrimmed = trimmed.toLowerCase();
    const cancelKeywords = [
      'gak usah',
      'ga usah',
      'nggak usah',
      'tidak usah',
      'batalkan',
      'batal aja',
      'cancel',
      'skip aja',
      'hapus aja',
    ];
    if (cancelKeywords.any(lowerTrimmed.contains) && run.items.length > 1) {
      final searchCorpus =
          '$lowerTrimmed ${(postOrderStatusNote ?? '').toLowerCase()}';
      final origItems =
          run.items.where((it) => it.storeId == origStoreId).toList();
      final toCancel = origItems.where((it) {
        final nameLower = it.ingredientName.toLowerCase();
        final words =
            nameLower.split(RegExp(r'\s+')).where((w) => w.length >= 3);
        return searchCorpus.contains(nameLower) ||
            words.any((w) => searchCorpus.contains(w));
      }).toList();

      if (toCancel.isNotEmpty && toCancel.length < run.items.length) {
        final cancelKeys = toCancel.map((e) => e.ingredientKey).toSet();
        final remaining = run.items
            .where((it) =>
                !(it.storeId == origStoreId &&
                    cancelKeys.contains(it.ingredientKey)))
            .toList();
        final newTotalSpend = remaining.fold<int>(
          0,
          (sum, e) => sum + e.lineTotalWithShipping,
        );
        final newBreakdown = DeterministicEngine.computePortionCost(
          items: remaining,
          portions: run.portions,
          fixedCostPerPortion: run.breakdown.fixedCostPerPortion,
          sellPricePerPortion: run.breakdown.sellPricePerPortion,
          maxCostRatio: profile.maxCostRatio,
        );
        final newHash = DeterministicEngine.computeCartHash(
          items: remaining,
          portions: run.portions,
          sellPrice: run.breakdown.sellPricePerPortion,
          appliedRescueIds: run.appliedRescueIds,
        );
        final cancelledNames = toCancel.map((e) => e.ingredientName).join(', ');
        final msgText =
            'Baik kak, untuk $cancelledNames tidak jadi dulu ya kak. Pesanan bahan lainnya tetap lanjut. Terima kasih kak.';
        final isTg = profile.whatsappMode == WhatsAppMode.telegram;
        final origChat = _liveTelegramChatByStoreId[origStoreId] ??
            telegramChatIdForStore(origStoreId) ??
            _activeTelegramChatId;
        if (isTg && origChat != null && origChat.isNotEmpty) {
          await TelegramChannelAdapter.sendMessage(
            chatId: origChat,
            text: msgText,
          );
          _startTelegramPolling();
        }
        final bubble = StoreChatMessage(
          id: _nextId('msg'),
          storeId: origStoreId,
          storeName: origStoreName,
          fromAgent: true,
          isBindingOrder: false,
          text: msgText,
          channelCode: isTg ? 'telegram' : 'sim',
          timestampLabel: _nowTimeString(),
        );
        final updatedRun = ProcurementRun(
          runId: run.runId,
          idempotencyKey: run.idempotencyKey,
          rawOrderText: run.rawOrderText,
          menuName: run.menuName,
          portions: run.portions,
          deadlineHour: run.deadlineHour,
          scenario: run.scenario,
          priceBands: run.priceBands,
          needs: run.needs,
          quotes: run.quotes,
          negotiations: run.negotiations,
          items: remaining,
          totalSpend: newTotalSpend,
          baselineSpend: run.baselineSpend,
          exceedsDailyCap: newTotalSpend > profile.dailySpendCap,
          breakdown: newBreakdown,
          rescueOptions: run.rescueOptions,
          rescueCombos: run.rescueCombos,
          appliedRescueIds: run.appliedRescueIds,
          cartHash: newHash,
          approvalStatus: run.approvalStatus,
          mismatch: run.mismatch,
          includesRecipeChangeL2: run.includesRecipeChangeL2,
          aiExplanation: run.aiExplanation,
          recommendedStoreIds: remaining.map((e) => e.storeId).toSet(),
          selectedStoreIds: run.selectedStoreIds,
          gate1Approved: run.gate1Approved,
          chatTranscript: [...run.chatTranscript, bubble],
          activeChannelCode: run.activeChannelCode,
          channelFallbackNotice: run.channelFallbackNotice,
          purchaseFormatOverrides: run.purchaseFormatOverrides,
        );
        activeRun = updatedRun;
        shoppingListText = _generateShoppingListFor(updatedRun);
        await _persistOrderRecord(updatedRun, ApprovalStatus.confirmed);
        isSendingTelegram = false;
        postOrderStatusNote =
            '$cancelledNames dibatalkan sesuai instruksi Anda. Pesanan lainnya tetap lanjut.';
        liveAgentEventBanner = postOrderStatusNote;
        liveAgentEventIsAlert = false;
        snackbarMessage = '$cancelledNames dihapus dari pesanan & dikabari ke $origStoreName.';
        notifyListeners();
        return;
      }
    }

    // 4) NATURAL REPLY / FOLLOW-UP FLOW (e.g. "gak papa telat dikit", "hati-hati di jalan", "apel kurang 0.5 kg")
    final aiRes = await _aiService.composeOwnerComplaintToStore(
      storeName: origStoreName,
      ownerComplaint: trimmed,
      orderCode: orderCode,
      orderSummary: '${run.portions} ${run.menuName}',
      latestStoreMessage: postOrderStatusNote ?? '',
    );
    final politeText = switch (aiRes) {
      AiSuccess<String>(:final data) when data.trim().isNotEmpty => data.trim(),
      _ =>
        'Halo kak, terkait pesanan #$orderCode dari pemilik warung: $trimmed. Terima kasih kak.',
    };

    final chatId = _liveTelegramChatByStoreId[origStoreId] ??
        telegramChatIdForStore(origStoreId) ??
        _activeTelegramChatId;
    if (profile.whatsappMode == WhatsAppMode.telegram &&
        chatId != null &&
        chatId.isNotEmpty) {
      await TelegramChannelAdapter.sendMessage(
        chatId: chatId,
        text: politeText,
      );
      _startTelegramPolling();
    }

    final bubble = StoreChatMessage(
      id: _nextId('msg'),
      storeId: origStoreId,
      storeName: origStoreName,
      fromAgent: true,
      isBindingOrder: false,
      text: politeText,
      channelCode:
          profile.whatsappMode == WhatsAppMode.telegram ? 'telegram' : 'sim',
      timestampLabel: _nowTimeString(),
    );

    isSendingTelegram = false;
    postOrderStatusNote =
        'Pesan diteruskan ke $origStoreName. Agen terus memantau balasan toko.';
    liveAgentEventBanner = postOrderStatusNote;
    liveAgentEventIsAlert = false;
    activeRun = activeRun!.copyWith(
      chatTranscript: [...activeRun!.chatTranscript, bubble],
    );
    snackbarMessage = 'Pesan diteruskan ke $origStoreName via agen.';
    notifyListeners();
  }

  /// Applies an incoming Telegram message only when its chat belongs to a
  /// registered supplier in Kelola Toko Langganan.
  Future<bool> handleIncomingTelegramMessage(
      TelegramIncomingMessage msg) async {
    // Direct store contacts and chats mapped from a live Gate 1 inquiry are
    // both valid only while that store remains in Kelola Toko Langganan.
    final resolvedStore = subscribedStoreForTelegramChat(msg.chatId);
    if (resolvedStore == null) {
      _appendTrace(
        'parse_telegram_reply (WHITELIST)',
        AutonomyLevel.l0,
        TraceStatus.blocked,
        'Balasan Telegram dari chat asing ditolak',
        'Chat ${msg.chatId} (${msg.senderName}) tidak terdaftar di Kelola Toko Langganan.',
      );
      snackbarMessage =
          'Balasan Telegram dari chat ${msg.chatId} ditolak: tidak ada di Toko Langganan.';
      notifyListeners();
      return false;
    }
    await _applyLiveTelegramReply(msg);
    return true;
  }

  /// Polls Telegram Bot API for fresh store replies and applies them live.
  Future<void> pollTelegramRepliesNow({bool silent = false}) async {
    if (isCheckingTelegram || activeRun == null) return;
    if (!TelegramChannelAdapter.isConfigured()) {
      if (!silent) {
        snackbarMessage = 'Token Telegram belum diatur.';
        notifyListeners();
      }
      return;
    }

    isCheckingTelegram = true;
    if (!silent) notifyListeners();

    try {
      final incoming = await TelegramChannelAdapter.pollIncomingReplies(
        afterUpdateId: _lastTelegramUpdateId,
      );

      if (incoming.isEmpty) {
        if (!silent) {
          snackbarMessage = 'Belum ada balasan baru di Telegram.';
        }
        return;
      }

      for (final msg in incoming) {
        if (msg.updateId > _lastTelegramUpdateId) {
          _lastTelegramUpdateId = msg.updateId;
        }
        final accepted = await handleIncomingTelegramMessage(msg);
        if (accepted) {
          _activeTelegramChatId ??= msg.chatId;
        }
      }
    } finally {
      isCheckingTelegram = false;
      notifyListeners();
    }
  }

  String _activeChatSessionId(ProcurementRun run) =>
      'chat_${run.idempotencyKey}';

  /// Snapshots the active run's chat transcript into persistent [chatHistorySessions]
  /// so the user can browse past chat sessions by date in the Riwayat Chat screen.
  Future<void> syncActiveChatToHistory() async {
    final run = activeRun;
    if (run == null || run.chatTranscript.isEmpty) return;
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final dayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final dateLabel =
        '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year} • ${_nowTimeString()}';
    final storeNames = <String>[];
    for (final m in run.chatTranscript) {
      if (m.storeName.trim().isNotEmpty && !storeNames.contains(m.storeName)) {
        storeNames.add(m.storeName);
      }
    }
    final sessionId = _activeChatSessionId(run);
    final session = ChatHistorySession(
      id: sessionId,
      dateLabel: dateLabel,
      dayKey: dayKey,
      title: '${run.portions} porsi ${run.menuName}',
      storeNames: storeNames,
      messages: List<StoreChatMessage>.from(run.chatTranscript),
    );
    final idx = chatHistorySessions.indexWhere((s) => s.id == sessionId);
    if (idx >= 0) {
      chatHistorySessions[idx] = session;
    } else {
      chatHistorySessions.insert(0, session);
    }
    if (chatHistorySessions.length > 40) {
      chatHistorySessions = chatHistorySessions.sublist(0, 40);
    }
    await _storage.saveChatHistorySessions(chatHistorySessions);
    notifyListeners();
  }

  /// Deletes the selected chat history sessions. If the currently active
  /// session is included, clears the active chat transcript as well.
  Future<void> deleteChatHistorySessions(Set<String> sessionIds) async {
    if (sessionIds.isEmpty) return;
    chatHistorySessions = chatHistorySessions
        .where((s) => !sessionIds.contains(s.id))
        .toList();
    await _storage.saveChatHistorySessions(chatHistorySessions);
    final run = activeRun;
    if (run != null && sessionIds.contains(_activeChatSessionId(run))) {
      clearChatHistory();
    } else {
      snackbarMessage = '${sessionIds.length} riwayat chat dihapus.';
      notifyListeners();
    }
  }

  void clearChatHistory() {
    stopTelegramPolling();
    _liveQuotesByKey.clear();
    _finalizedLiveKeys.clear();
    _outOfStockLiveKeys.clear();
    _liveNegotiationRoundByStore.clear();
    _liveFinalizedStoreIds.clear();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    liveReplyCount = 0;
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;
    if (activeRun != null) {
      activeRun = activeRun!.copyWith(
        chatTranscript: const [],
        clearFallbackNotice: true,
      );
    }
    snackbarMessage = 'Riwayat chat toko dikosongkan.';
    notifyListeners();
  }

  /// Sends a real follow-up / negotiation message to Telegram from Step 3.
  Future<void> sendCustomTelegramMessage(
    String rawText, {
    String? storeId,
  }) async {
    final text = rawText.trim();
    final run = activeRun;
    if (text.isEmpty || run == null || isSendingTelegram) return;

    final targetStore = storeId == null
        ? null
        : subscribedStores.where((s) => s.id == storeId).firstOrNull;
    final builtInTarget = targetStore != null && _isBuiltInStore(targetStore);
    final String? targetChat = targetStore == null
        ? _activeTelegramChatId
        : telegramChatIdForStore(targetStore.id);
    if (targetStore != null && !builtInTarget && targetChat == null) {
      snackbarMessage =
          'Chat ID Telegram untuk ${targetStore.name} tidak valid/tidak terdaftar.';
      notifyListeners();
      return;
    }

    isSendingTelegram = true;
    notifyListeners();

    final result = await TelegramChannelAdapter.sendMessage(
      chatId: targetChat,
      text: text,
    );

    isSendingTelegram = false;
    switch (result) {
      case SentTelegram(:final chatId):
        _activeTelegramChatId = chatId;
        if (targetStore != null) {
          _liveTelegramChatByStoreId[targetStore.id] = chatId;
          _liveTelegramStoreIdByChat[chatId] = targetStore.id;
        }
        final bubble = StoreChatMessage(
          id: _nextId('msg'),
          storeId: targetStore?.id ?? 'telegram_live',
          storeName: targetStore?.name ?? 'Toko Telegram (Live)',
          fromAgent: true,
          isBindingOrder: false,
          text: text,
          channelCode: 'telegram',
          timestampLabel: _nowTimeString(),
        );
        activeRun = run.copyWith(
          chatTranscript: [...run.chatTranscript, bubble],
          channelFallbackNotice:
              'Pesan terkirim ke Telegram (chat $chatId). Menunggu balasan...',
        );
        _startTelegramPolling();
        snackbarMessage = 'Pesan terkirim ke Telegram!';
        break;
      case FallbackToSim(:final reason):
        snackbarMessage = reason;
        break;
    }
    notifyListeners();
  }

  Future<void> _applyLiveTelegramReply(TelegramIncomingMessage msg) async {
    final run = activeRun;
    if (run == null) return;

    final resolvedStore = subscribedStoreForTelegramChat(msg.chatId);
    final liveStore = resolvedStore ??
        StoreProfile(
          id: 'telegram_live',
          name: '${msg.senderName} (Telegram)',
          phoneWa: msg.chatId,
          reliabilityScore: 0.98,
          defaultDeliveryHour: 5.5,
          defaultShippingFee: 0,
          note: 'Penawaran real-time dari Telegram.',
        );
    final liveStoreId = liveStore.id;
    final liveStoreName = liveStore.name;

    final timeLabel = DateFormat('HH:mm').format(msg.timestamp);
    final (isInjected, injectionNote) =
        DeterministicEngine.detectPromptInjection(msg.text);

    if (isInjected) {
      final blockedBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: false,
        isBindingOrder: false,
        text:
            '${msg.text}\n[DIBLOKIR: instruksi tersembunyi diabaikan sebagai data]',
        channelCode: 'telegram',
        timestampLabel: timeLabel,
      );
      _appendTrace(
        'parse_telegram_reply (SECURITY)',
        AutonomyLevel.l0,
        TraceStatus.blocked,
        'Balasan Telegram mencurigakan diblokir!',
        injectionNote ??
            'Instruksi manipulatif ditolak oleh guard deterministik.',
      );
      activeRun = run.copyWith(
        chatTranscript: [...run.chatTranscript, blockedBubble],
        channelFallbackNotice:
            'Keamanan aktif: balasan berbahaya dari Telegram diblokir.',
      );
      snackbarMessage =
          'Keamanan aktif: balasan manipulatif di Telegram diblokir!';
      return;
    }

    // STRICT GUARD 1: If the order is ALREADY FINISHED (isOrderReceived) OR this
    // specific store was already marked received & closed, NEVER reply, NEVER
    // re-negotiate, and NEVER mutate the basket! Archive passively and return.
    if (isOrderReceived ||
        receivedStoreIds.contains(liveStoreId) ||
        run.approvalStatus == ApprovalStatus.cancelled) {
      final archivedBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: false,
        isBindingOrder: false,
        text: msg.text,
        channelCode: 'telegram',
        timestampLabel: timeLabel,
      );
      activeRun = run.copyWith(
        chatTranscript: [...run.chatTranscript, archivedBubble],
      );
      _appendTrace(
        'telegram_ignored_closed',
        AutonomyLevel.l0,
        TraceStatus.ok,
        'Pesan diabaikan — sesi pesanan dengan $liveStoreName sudah selesai',
        'Agen tidak membalas atau menawar lagi karena pesanan telah selesai.',
      );
      notifyListeners();
      return;
    }

    // STRICT GUARD 2: Post-confirmation (after Gate 2) monitoring — order is on
    // the way. NEVER fall through to price parsing or counter-offering!
    if (run.approvalStatus == ApprovalStatus.confirmed) {
      final incomingBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: false,
        isBindingOrder: false,
        text: msg.text,
        channelCode: 'telegram',
        timestampLabel: timeLabel,
      );
      final lower = msg.text.toLowerCase();
      const issueKeywords = [
        'habis',
        'kosong',
        'kendala',
        'maaf',
        'telat',
        'terlambat',
        'tidak bisa',
        'gak bisa',
        'ga bisa',
        'nggak bisa',
        'batal',
        'cancel',
        'naik',
        'kurang',
        'rusak',
        'masalah',
      ];
      const okKeywords = [
        'siap',
        'baik',
        'oke',
        'ok',
        'diproses',
        'disiapkan',
        'meluncur',
        'otw',
        'dikirim',
        'beres',
        'lanjut',
        'terima kasih',
        'makasih',
      ];
      final hasIssue = issueKeywords.any(lower.contains);
      final isRoutineOk = !hasIssue && okKeywords.any(lower.contains);

      final updatedTranscript = [...run.chatTranscript, incomingBubble];

      if (isRoutineOk) {
        // 0 Gemini tokens used!
        awaitingStorePostConfirm = false;
        postOrderStatusNote =
            '$liveStoreName mengonfirmasi pesanan siap diproses: "${msg.text}"';
        liveAgentEventBanner = postOrderStatusNote;
        liveAgentEventIsAlert = false;
        activeRun = run.copyWith(chatTranscript: updatedTranscript);
        _addNotification(
          NotificationItem(
            id: _nextId('notif'),
            title: 'Pesanan Dikonfirmasi $liveStoreName',
            subtitle: msg.text,
            timeAgo: 'Baru saja',
            isUnread: true,
            category: 'Pesanan',
          ),
        );
        if (notificationsEnabled) {
          LocalNotificationService.showAgentAlert(
            title: 'Pesanan Dikonfirmasi $liveStoreName',
            body: msg.text,
          );
        }
        notifyListeners();
        return;
      }

      // Seller reported an issue or follow-up question post-G2: reply politely
      // and immediately push a native phone notification to the owner.
      final aiIssueRes = await _aiService.composePostOrderIssueReply(
        storeName: liveStoreName,
        sellerReply: msg.text,
        orderSummary: '${run.portions} ${run.menuName}',
      );
      final replyText = switch (aiIssueRes) {
        AiSuccess<String>(:final data) when data.trim().isNotEmpty =>
          data.trim(),
        _ =>
          'Baik kak, terima kasih infonya. Kendala tersebut segera saya sampaikan ke pemilik warung ya, nanti kami kabari lagi.',
      };
      await TelegramChannelAdapter.sendMessage(
        chatId: msg.chatId,
        text: replyText,
      );
      final agentReplyBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: true,
        isBindingOrder: false,
        text: replyText,
        channelCode: 'telegram',
        timestampLabel: _nowTimeString(),
      );
      postOrderStatusNote = 'Kendala dari $liveStoreName: "${msg.text}"';
      liveAgentEventBanner = postOrderStatusNote;
      liveAgentEventIsAlert = true;
      activeRun = run.copyWith(
        chatTranscript: [...updatedTranscript, agentReplyBubble],
      );
      _addNotification(
        NotificationItem(
          id: _nextId('notif'),
          title: 'Kendala Pesanan dari $liveStoreName!',
          subtitle: msg.text,
          timeAgo: 'Baru saja',
          isUnread: true,
          category: 'Margin',
        ),
      );
      if (notificationsEnabled) {
        LocalNotificationService.showAgentAlert(
          title: 'Kendala dari $liveStoreName!',
          body: '${msg.text} — Buka Jinawi untuk menindaklanjuti.',
        );
      }
      snackbarMessage = 'Kendala dari $liveStoreName! Cek Chat Toko.';
      notifyListeners();
      return;
    }

    // STRICT GUARD 3: If negotiation is already finished (or this specific store
    // already finalized its prices and the owner is currently reviewing Step 2/3),
    // do NOT reopen negotiation or send counter-offers automatically!
    if (liveNegotiationFinished ||
        _liveFinalizedStoreIds.contains(liveStoreId)) {
      final lateBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: false,
        isBindingOrder: false,
        text: msg.text,
        channelCode: 'telegram',
        timestampLabel: timeLabel,
      );
      activeRun = run.copyWith(
        chatTranscript: [...run.chatTranscript, lateBubble],
      );
      _appendTrace(
        'telegram_ignored_finalized',
        AutonomyLevel.l0,
        TraceStatus.ok,
        'Pesan tambahan dari $liveStoreName dicatat (negosiasi sudah selesai)',
        'Agen tidak menawar ulang karena negosiasi toko ini sudah final.',
      );
      notifyListeners();
      return;
    }

    // Parse prices via Gemini AI first, then deterministic regex fallback
    final expectedKeys = run.needs.map((n) => n.key).toList();
    final aiRes = await _aiService.parseLiveStoreReply(
      rawReply: msg.text,
      expectedIngredientKeys: expectedKeys,
    );

    List<LiveStoreQuoteItemAi> parsedItems = const [];
    int shippingFee = 0;
    double deliveryHour = 5.5;
    String parserLabel = 'Parser Deterministik';
    bool aiSecurityFlag = false;
    bool aiIsFinal = false;
    bool aiFinalizedOthers = false;

    switch (aiRes) {
      case AiSuccess<ParsedLiveStoreReplyAi>(:final data, :final modelUsed):
        aiSecurityFlag = data.securityFlag;
        aiIsFinal = data.isPriceFinal;
        aiFinalizedOthers = data.finalizedOtherItems;
        parsedItems = data.items;
        shippingFee = data.shippingFee;
        deliveryHour = data.deliveryHour;
        parserLabel = 'Telegram Live ($modelUsed)';
        break;
      case AiError<ParsedLiveStoreReplyAi>():
        break;
    }

    final localIsFinal = _detectFinalPriceReply(msg.text);
    final localFinalizedOthers = _detectOtherItemsFinalized(msg.text);
    final finalizedOthers = aiFinalizedOthers || localFinalizedOthers;
    final storeSaysFinal = aiIsFinal || (localIsFinal && !localFinalizedOthers);

    if (aiSecurityFlag) {
      final blockedBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: false,
        isBindingOrder: false,
        text: '${msg.text}\n[DIBLOKIR AI: indikasi instruksi tersembunyi]',
        channelCode: 'telegram',
        timestampLabel: timeLabel,
      );
      _appendTrace(
        'parse_telegram_reply (SECURITY)',
        AutonomyLevel.l0,
        TraceStatus.blocked,
        'Balasan Telegram ditandai berbahaya oleh AI',
        'Teks diperlakukan sebagai data pasif dan tidak mengubah keranjang.',
      );
      activeRun = run.copyWith(
        chatTranscript: [...run.chatTranscript, blockedBubble],
      );
      snackbarMessage = 'Balasan Telegram mencurigakan diblokir!';
      return;
    }

    // Deterministic fallback if AI returned no items or failed
    if (parsedItems.isEmpty) {
      final det = _parseLiveReplyDeterministic(msg.text, run.needs);
      parsedItems = det.items;
      if (shippingFee == 0) {
        shippingFee = det.shippingFee;
      }
      if (deliveryHour == 5.5 && det.deliveryHour != 5.5) {
        deliveryHour = det.deliveryHour;
      }
      parserLabel = 'Telegram Live (Deterministik)';
    }

    // Helper: apply a newly stated shippingFee across all existing quotes of this store
    bool updatedStoreShipping = false;
    if (shippingFee > 0) {
      final storePrefixForShip = '$liveStoreId::';
      for (final entry in _liveQuotesByKey.entries.toList()) {
        if (!entry.key.startsWith(storePrefixForShip)) continue;
        final existing = entry.value;
        if (existing.shippingFee == shippingFee) continue;
        final (newLandedTotal, newIsLate, newLandedScore) =
            DeterministicEngine.computeLandedCost(
          unitPrice: existing.unitPrice,
          quantityKg: existing.requestedKg,
          shippingFee: shippingFee,
          deliveryHour: existing.deliveryHour,
          deadlineHour: run.deadlineHour,
          reliabilityScore: existing.store.reliabilityScore,
          weights: profile.weights,
        );
        _liveQuotesByKey[entry.key] = StoreQuote(
          id: existing.id,
          store: existing.store,
          ingredientKey: existing.ingredientKey,
          ingredientName: existing.ingredientName,
          unitPrice: existing.unitPrice,
          availableKg: existing.availableKg,
          requestedKg: existing.requestedKg,
          shippingFee: shippingFee,
          deliveryHour: existing.deliveryHour,
          rawChatReply: existing.rawChatReply,
          priceBandStatus: existing.priceBandStatus,
          landedTotal: newLandedTotal,
          landedScore: newLandedScore,
          isLate: newIsLate,
          parsedByLabel: existing.parsedByLabel,
        );
        updatedStoreShipping = true;
      }
    }

    final liveBubble = StoreChatMessage(
      id: _nextId('msg'),
      storeId: liveStoreId,
      storeName: liveStoreName,
      fromAgent: false,
      isBindingOrder: false,
      text: msg.text,
      channelCode: 'telegram',
      timestampLabel: timeLabel,
    );

    final updatedTranscript = [...run.chatTranscript, liveBubble];
    liveReplyCount += 1;

    if (parsedItems.isEmpty) {
      // If seller mentioned shipping fee (e.g. "udah fix dan ongkirnya 20rb"),
      // recalculate the basket immediately so the real shipping fee is applied.
      if (updatedStoreShipping) {
        activeRun = run.copyWith(chatTranscript: updatedTranscript);
        _executeDeterministicRun(
          rawOrderText: run.rawOrderText,
          scenario: run.scenario,
          appliedRescueIds: run.appliedRescueIds,
          preserveNotice: false,
          preserveGate1: true,
          formatOverrides: run.purchaseFormatOverrides,
        );
      }

      // Plain conversational reply (e.g. "harga sudah pas / tidak bisa kurang")
      if (storeSaysFinal) {
        final storePrefixFinal = '$liveStoreId::';
        for (final k in _liveQuotesByKey.keys
            .where((k) => k.startsWith(storePrefixFinal))) {
          _finalizedLiveKeys.add(k);
        }
        final allDone = _markLiveStoreFinal(liveStoreId);
        const closingText =
            'Baik kak, terima kasih infonya. Saya konfirmasi dulu ke pemilik warung ya, nanti segera saya kabari untuk jadinya.';
        await TelegramChannelAdapter.sendMessage(
          chatId: msg.chatId,
          text: closingText,
        );
        final ackBubble = StoreChatMessage(
          id: _nextId('msg'),
          storeId: liveStoreId,
          storeName: liveStoreName,
          fromAgent: true,
          isBindingOrder: false,
          text: closingText,
          channelCode: 'telegram',
          timestampLabel: _nowTimeString(),
        );
        final statusText = allDone
            ? 'Harga sudah final dari $liveStoreName${shippingFee > 0 ? ' (ongkir ${formatRupiah(shippingFee)})' : ''}. Silakan cek Margin untuk mengambil keputusan.'
            : 'Harga dari $liveStoreName sudah final${shippingFee > 0 ? ' (ongkir ${formatRupiah(shippingFee)})' : ''}. Menunggu balasan toko lain...';
        liveAgentEventBanner = statusText;
        liveAgentEventIsAlert = false;
        final baseRun = activeRun ?? run;
        activeRun = baseRun.copyWith(
          chatTranscript: [...updatedTranscript, ackBubble],
          channelFallbackNotice: statusText,
        );
        _addNotification(
          NotificationItem(
            id: _nextId('notif'),
            title: allDone
                ? 'Negosiasi selesai — Harga final dari $liveStoreName'
                : 'Harga final dari $liveStoreName',
            subtitle: statusText,
            timeAgo: 'Baru saja',
            isUnread: true,
            category: 'Negosiasi',
          ),
        );
        _appendTrace(
          'negotiate_live_final',
          AutonomyLevel.l1,
          TraceStatus.ok,
          'Toko menyatakan harga sudah final',
          'Agen menghentikan tawar-menawar dengan $liveStoreName dan menyerahkan keputusan ke pemilik.',
        );
        snackbarMessage = allDone
            ? 'Harga sudah fix dari toko! Silakan lanjut ke Margin.'
            : 'Harga dari $liveStoreName sudah fix. Menunggu toko lain...';
        notifyListeners();
        return;
      }

      // Smart conversational reply for non-price messages (e.g. "kirim ke mana?", "bentar cek stok", "gak bisa jam segitu")
      final sellerLower = msg.text.toLowerCase();
      final isScheduleConflict = RegExp(
        r'(gak|ga|nggak|tidak|tdk|blm|belum)\s+bisa.*(jam|pagi|antar|kirim|subuh)'
        r'|(bisanya|baru\s+bisa)\s*(antar|kirim)?\s*jam'
        r'|(terlambat|telat|terlalu\s+pagi|belum\s+buka)',
        caseSensitive: false,
      ).hasMatch(sellerLower);

      final storeHistory = updatedTranscript
          .where((m) => m.storeId == liveStoreId)
          .toList();
      final recentLines = storeHistory
          .skip(math.max(0, storeHistory.length - 6))
          .map((m) => '${m.fromAgent ? 'Pembeli' : 'Penjual'}: ${m.text}')
          .join('\n');
      final orderSummary = run.needs
          .map((n) => '${n.name} ${formatKg(n.quantityKg)}')
          .join(', ');
      final locParts = profile.fullDeliveryAddress;
      final nowDt = DateTime.now();
      final nowClock =
          '${nowDt.hour.toString().padLeft(2, '0')}:${nowDt.minute.toString().padLeft(2, '0')}';
      final contextualRes = await _aiService.composeContextualStoreReply(
        sellerReply: msg.text,
        businessName: profile.businessName,
        locationLabel: locParts,
        orderSummary: orderSummary,
        deadlineLabel: deliveryScheduleLabel(run.deadlineHour),
        recentHistory: recentLines,
        currentTimeLabel: nowClock,
        businessOpenHourLabel: formatHour(profile.businessOpenHour),
        estimatedDayLabel: estimatedDeliveryDayLabel(),
      );

      final nextTranscript = List<StoreChatMessage>.from(updatedTranscript);
      String? sentReply;
      if (contextualRes case AiSuccess<String>(:final data)) {
        final cleanReply = data
            .replaceAll(
              RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true),
              '',
            )
            .trim();
        if (cleanReply.isNotEmpty) {
          sentReply = cleanReply;
        }
      }
      if (sentReply == null && isScheduleConflict) {
        sentReply =
            'Baik kak, info jam kirimnya saya catat dulu ya. Sebentar saya konfirmasi ke pemilik usaha apakah jam tersebut cocok.';
      }
      if (sentReply != null) {
        final sendRes = await TelegramChannelAdapter.sendMessage(
          chatId: msg.chatId,
          text: sentReply,
        );
        if (sendRes is SentTelegram) {
          nextTranscript.add(
            StoreChatMessage(
              id: _nextId('msg'),
              storeId: liveStoreId,
              storeName: liveStoreName,
              fromAgent: true,
              isBindingOrder: false,
              text: sentReply,
              channelCode: 'telegram',
              timestampLabel: _nowTimeString(),
            ),
          );
        }
      }

      if (isScheduleConflict) {
        final alertBody =
            '$liveStoreName mengabarkan kendala waktu kirim: "${msg.text}". Agen tidak mengambil keputusan sendiri — silakan konfirmasi apakah jam tersebut cocok.';
        liveAgentEventBanner =
            'Konfirmasi Jam Kirim ($liveStoreName): "${msg.text}"';
        liveAgentEventIsAlert = true;
        _addNotification(
          NotificationItem(
            id: _nextId('notif'),
            title: 'Konfirmasi Jam Kirim — $liveStoreName',
            subtitle: alertBody,
            timeAgo: 'Baru saja',
            isUnread: true,
            category: 'Negosiasi',
          ),
        );
        if (notificationsEnabled) {
          unawaited(
            LocalNotificationService.showAgentAlert(
              title: 'Konfirmasi Jam Kirim ($liveStoreName)',
              body: alertBody,
            ),
          );
        }
        snackbarMessage =
            '$liveStoreName mengusulkan jam kirim berbeda — butuh konfirmasi Anda.';
      }

      activeRun = run.copyWith(
        chatTranscript: nextTranscript,
        channelFallbackNotice: 'Agen membalas chat dari $liveStoreName.',
      );
      _appendTrace(
        'parse_telegram_reply',
        AutonomyLevel.l0,
        TraceStatus.ok,
        'Balasan kontekstual ke $liveStoreName',
        msg.text,
      );
      notifyListeners();
      return;
    }

    final updatedNames = <String>[];
    final outOfStockNames = <String>[];
    final newlyFinalNames = <String>[];
    final newlyNegotiableKeys = <String>{};
    final storePrefix = '$liveStoreId::';

    if (!storeSaysFinal) {
      // A fresh negotiable reply reopens this store's negotiation if it had
      // previously been marked final.
      _liveFinalizedStoreIds.remove(liveStoreId);
      liveNegotiationFinished = false;
      pendingNegotiationFinishAlert = false;
    }

    for (final item in parsedItems) {
      final matchedNeed = run.needs
          .where((n) =>
              n.key == item.ingredientKey ||
              DeterministicEngine.normalizeIngredientKey(n.name) ==
                  DeterministicEngine.normalizeIngredientKey(
                      item.ingredientKey))
          .firstOrNull;
      if (matchedNeed == null) continue;
      final liveKey = _liveQuoteKey(liveStoreId, matchedNeed.key);

      if (item.outOfStock || item.availableKg <= 0) {
        _liveQuotesByKey.remove(liveKey);
        _finalizedLiveKeys.add(liveKey);
        _outOfStockLiveKeys.add(liveKey);
        outOfStockNames.add(matchedNeed.name);
        continue;
      }

      _outOfStockLiveKeys.remove(liveKey);
      if (item.isFinal) {
        _finalizedLiveKeys.add(liveKey);
        newlyFinalNames.add(matchedNeed.name);
      } else {
        // Store offered a new negotiable price -> keep negotiating this item!
        _finalizedLiveKeys.remove(liveKey);
        newlyNegotiableKeys.add(matchedNeed.key);
      }

      final band = run.priceBands[matchedNeed.key];
      final status = DeterministicEngine.checkPriceBand(item.unitPrice, band);
      final (landedTotal, isLate, landedScore) =
          DeterministicEngine.computeLandedCost(
        unitPrice: item.unitPrice,
        quantityKg: matchedNeed.quantityKg,
        shippingFee: shippingFee,
        deliveryHour: deliveryHour,
        deadlineHour: run.deadlineHour,
        reliabilityScore: liveStore.reliabilityScore,
        weights: profile.weights,
      );

      _liveQuotesByKey[liveKey] = StoreQuote(
        id: _nextId('live_q'),
        store: liveStore,
        ingredientKey: matchedNeed.key,
        ingredientName: matchedNeed.name,
        unitPrice: item.unitPrice,
        availableKg: item.availableKg,
        requestedKg: matchedNeed.quantityKg,
        shippingFee: shippingFee,
        deliveryHour: deliveryHour,
        rawChatReply: msg.text,
        priceBandStatus: status,
        landedTotal: landedTotal,
        landedScore: landedScore,
        isLate: isLate,
        parsedByLabel: parserLabel,
      );
      updatedNames.add(
        '${matchedNeed.name} ${formatRupiah(item.unitPrice)}/kg',
      );
    }

    // If seller said "selain itu sudah fix" / "yang lain pas", lock all OTHER items
    // belonging to this store only (other stores keep negotiating independently).
    if (finalizedOthers && newlyNegotiableKeys.isNotEmpty) {
      for (final entry in _liveQuotesByKey.entries) {
        if (!entry.key.startsWith(storePrefix)) continue;
        if (!newlyNegotiableKeys.contains(entry.value.ingredientKey)) {
          _finalizedLiveKeys.add(entry.key);
          if (!newlyFinalNames.contains(entry.value.ingredientName)) {
            newlyFinalNames.add(entry.value.ingredientName);
          }
        }
      }
    }

    // If the entire message was global final AND no item was explicitly marked negotiable
    if (storeSaysFinal && newlyNegotiableKeys.isEmpty) {
      for (final k in _liveQuotesByKey.keys
          .where((k) => k.startsWith(storePrefix))) {
        _finalizedLiveKeys.add(k);
      }
    }

    // Recalculate entire basket, portion cost, margin, and cartHash deterministically!
    activeRun = run.copyWith(
      chatTranscript: updatedTranscript,
      channelFallbackNotice:
          'Balasan dari ${msg.senderName} diproses (${updatedNames.length} harga, ${outOfStockNames.length} kosong).',
    );
    _executeDeterministicRun(
      rawOrderText: run.rawOrderText,
      scenario: run.scenario,
      appliedRescueIds: run.appliedRescueIds,
      preserveNotice: false,
      preserveGate1: true,
      formatOverrides: run.purchaseFormatOverrides,
    );

    if (outOfStockNames.isNotEmpty) {
      final rerouteNote =
          '${outOfStockNames.join(', ')} kosong di ${msg.senderName} — agen otomatis alihkan ke toko alternatif & akumulasi margin.';
      liveAgentEventBanner = rerouteNote;
      liveAgentEventIsAlert = true;
      _appendTrace(
        'reroute_out_of_stock',
        AutonomyLevel.l1,
        TraceStatus.warn,
        'Bahan habis dialihkan ke toko lain',
        rerouteNote,
      );
      _addNotification(
        NotificationItem(
          id: _nextId('notif'),
          title: 'Bahan habis dialihkan ke toko lain',
          subtitle: rerouteNote,
          timeAgo: 'Baru saja',
          isUnread: true,
          category: 'Stok',
        ),
      );
    }

    _appendTrace(
      'parse_telegram_reply (LIVE)',
      AutonomyLevel.l0,
      TraceStatus.ok,
      'Harga real-time diperbarui dari ${msg.senderName}',
      '${updatedNames.join(' • ')} • Ongkir ${formatRupiah(shippingFee)} • Antar ${formatHour(deliveryHour)} ($parserLabel).',
    );

    // --- AUTONOMOUS PER-STORE NEGOTIATION LOOP ---
    // Separate stores negotiate independently: each store keeps its own round
    // counter and finalization state, and polling only stops once every active
    // live store has finished.
    final latestRun = activeRun;
    if (latestRun == null) return;

    final negotiableQuotes = _liveQuotesByKey.values
        .where(
          (q) =>
              q.store.id == liveStoreId &&
              !_finalizedLiveKeys
                  .contains(_liveQuoteKey(q.store.id, q.ingredientKey)),
        )
        .toList();

    final maxLiveRounds = math.max(profile.maxCounterRounds, 4);
    final storeFinalized = negotiableQuotes.isEmpty ||
        (storeSaysFinal && newlyNegotiableKeys.isEmpty);
    final storeRound = _liveNegotiationRoundByStore[liveStoreId] ?? 0;

    if (storeFinalized || storeRound >= maxLiveRounds) {
      final allDone = _markLiveStoreFinal(liveStoreId);
      final statusNote = allDone
          ? (storeFinalized
              ? 'Semua harga sudah final dari ${msg.senderName}. Silakan lanjut ke Margin untuk mengambil keputusan.'
              : 'Negosiasi selesai. Harga terbaik sudah dicatat — silakan lanjut ke Margin untuk keputusan Anda.')
          : 'Harga dari $liveStoreName sudah final. Menunggu balasan toko lain...';
      liveAgentEventBanner = statusNote;
      liveAgentEventIsAlert = false;

      const ackMsg =
          'Baik kak, terima kasih banyak infonya. Saya konfirmasi dulu ke pemilik warung ya, nanti segera saya kabari untuk jadinya.';
      await TelegramChannelAdapter.sendMessage(
        chatId: msg.chatId,
        text: ackMsg,
      );
      final ackBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: true,
        isBindingOrder: false,
        text: ackMsg,
        channelCode: 'telegram',
        timestampLabel: _nowTimeString(),
      );
      activeRun = latestRun.copyWith(
        chatTranscript: [...latestRun.chatTranscript, ackBubble],
        channelFallbackNotice: statusNote,
      );
      _addNotification(
        NotificationItem(
          id: _nextId('notif'),
          title: allDone
              ? 'Negosiasi selesai — Harga final dari ${msg.senderName}'
              : 'Harga final dari $liveStoreName',
          subtitle: statusNote,
          timeAgo: 'Baru saja',
          isUnread: true,
          category: 'Negosiasi',
        ),
      );
      snackbarMessage = allDone
          ? 'Negosiasi selesai! Silakan lanjut ke Margin.'
          : 'Harga dari $liveStoreName sudah fix. Menunggu toko lain...';
      notifyListeners();
      return;
    }

    // Keep negotiating ONLY this store's non-final items with natural
    // human-like phrasing (ZERO emojis!). Never propose a price >= seller's price!
    final roundForThisStore = storeRound + 1;
    final targetProposals = <String>[];
    for (final q in negotiableQuotes.take(4)) {
      final band = latestRun.priceBands[q.ingredientKey];
      final rawFloor = (band != null && band.isAvailable)
          ? band.minPrice
          : (q.unitPrice * 0.80).round();
      // Never let reference floor push our counter-offer ABOVE seller's price
      final floor = math.min(rawFloor, q.unitPrice - 500);
      final discountFactor = roundForThisStore == 1 ? 0.90 : 0.95;
      final rawTarget = ((q.unitPrice * discountFactor) / 500).round() * 500;
      final safeTarget = math.min(math.max(rawTarget, floor), q.unitPrice - 500);
      if (safeTarget >= 1000 && safeTarget < q.unitPrice) {
        targetProposals
            .add('${q.ingredientName} ${formatRupiah(safeTarget)}/kg');
      } else {
        // Already at or below floor — lock this item instead of countering higher
        _finalizedLiveKeys.add(_liveQuoteKey(q.store.id, q.ingredientKey));
      }
    }

    if (targetProposals.isEmpty) {
      final allDone = _markLiveStoreFinal(liveStoreId);
      final statusNote = allDone
          ? 'Harga terbaik sudah dicatat dari $liveStoreName. Silakan lanjut ke Margin untuk mengambil keputusan.'
          : 'Harga dari $liveStoreName sudah final. Menunggu balasan toko lain...';
      liveAgentEventBanner = statusNote;
      liveAgentEventIsAlert = false;
      const ackMsg =
          'Baik kak, terima kasih banyak infonya. Saya konfirmasi dulu ke pemilik warung ya, nanti segera saya kabari untuk jadinya.';
      await TelegramChannelAdapter.sendMessage(
        chatId: msg.chatId,
        text: ackMsg,
      );
      final ackBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: true,
        isBindingOrder: false,
        text: ackMsg,
        channelCode: 'telegram',
        timestampLabel: _nowTimeString(),
      );
      activeRun = latestRun.copyWith(
        chatTranscript: [...latestRun.chatTranscript, ackBubble],
        channelFallbackNotice: statusNote,
      );
      notifyListeners();
      return;
    }

    _liveNegotiationRoundByStore[liveStoreId] = roundForThisStore;
    liveNegotiationRound = _liveNegotiationRoundByStore.values.fold<int>(
      0,
      math.max,
    );

    final proposalText = targetProposals.join(', ');
    final storeChatHistory = latestRun.chatTranscript
        .where((m) => m.storeId == liveStoreId)
        .toList();
    final recentHistoryStr = storeChatHistory
        .skip(math.max(0, storeChatHistory.length - 6))
        .map((m) => '${m.fromAgent ? 'Pembeli' : 'Penjual'}: ${m.text}')
        .join('\n');
    String counterMsg;
    final composed = await _aiService.composeNaturalNegotiationReply(
      sellerReply: msg.text,
      targetOffers: targetProposals,
      acceptedFixedItems: newlyFinalNames,
      round: roundForThisStore,
      recentHistory: recentHistoryStr,
    );
    switch (composed) {
      case AiSuccess<String>(:final data):
        counterMsg = data
            .replaceAll(
                RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]',
                    unicode: true),
                '')
            .trim();
        break;
      case AiError<String>():
        final fixedPrefix = newlyFinalNames.isNotEmpty
            ? 'Oke siap kak, yang lain saya ikut harga itu ya. '
            : 'Terima kasih kak infonya. ';
        counterMsg =
            '${fixedPrefix}Untuk $proposalText apa masih bisa dibantu kurang sedikit lagi kak?';
        break;
    }

    final sendRes = await TelegramChannelAdapter.sendMessage(
      chatId: msg.chatId,
      text: counterMsg,
    );
    if (sendRes is SentTelegram) {
      final counterBubble = StoreChatMessage(
        id: _nextId('msg'),
        storeId: liveStoreId,
        storeName: liveStoreName,
        fromAgent: true,
        isBindingOrder: false,
        text: counterMsg,
        channelCode: 'telegram',
        timestampLabel: _nowTimeString(),
      );
      final bannerMsg =
          'Agen menawar ke $liveStoreName (${negotiableQuotes.length} bahan belum fix, putaran $roundForThisStore): $proposalText';
      liveAgentEventBanner = bannerMsg;
      liveAgentEventIsAlert = false;
      activeRun = latestRun.copyWith(
        chatTranscript: [...latestRun.chatTranscript, counterBubble],
        channelFallbackNotice: bannerMsg,
      );
      _addNotification(
        NotificationItem(
          id: _nextId('notif'),
          title:
              'Agen menawar ke ${msg.senderName} (Putaran $roundForThisStore)',
          subtitle: proposalText,
          timeAgo: 'Baru saja',
          isUnread: true,
          category: 'Negosiasi',
        ),
      );
      snackbarMessage =
          'Agen mengirim penawaran balik putaran $roundForThisStore!';
      _appendTrace(
        'negotiate_live_counter',
        AutonomyLevel.l1,
        TraceStatus.ok,
        'Agen menawar $liveStoreName putaran $roundForThisStore (${negotiableQuotes.length} bahan)',
        proposalText,
      );
    }
    notifyListeners();
  }

  bool _detectOtherItemsFinalized(String raw) {
    final lower = raw.toLowerCase();
    final hasOtherRef = lower.contains('selain itu') ||
        lower.contains('selain ') ||
        lower.contains('yang lain') ||
        lower.contains('yg lain') ||
        lower.contains('sisanya') ||
        lower.contains('hanya ');
    final hasFix = lower.contains('fix') ||
        lower.contains('pas') ||
        lower.contains('nett') ||
        lower.contains('mentok') ||
        lower.contains('tidak bisa kurang') ||
        lower.contains('gak bisa kurang') ||
        lower.contains('ga bisa kurang');
    return hasOtherRef && hasFix;
  }

  bool _detectFinalPriceReply(String raw) {
    final lower = raw.toLowerCase();
    const keywords = [
      'fix',
      'final',
      'finis',
      'finish',
      'harga pas',
      'sudah pas',
      'udah pas',
      'sdh pas',
      'nett',
      'net ',
      'mentok',
      'tidak bisa',
      'gak bisa',
      'ga bisa',
      'nggak bisa',
      'gabisa',
      'harga mati',
      'paling murah',
      'deal',
    ];
    if (keywords.any(lower.contains)) return true;
    return RegExp(
      r'(uda+h|suda+h|sdh)\s+(fix|pas|net+|mentok)'
      r'|(ga+k?|ngga+k?|tidak|tdk)\s+bisa',
      caseSensitive: false,
    ).hasMatch(lower);
  }

  ParsedLiveStoreReplyAi _parseLiveReplyDeterministic(
    String raw,
    List<IngredientNeed> needs,
  ) {
    final lower = raw.toLowerCase();
    final items = <LiveStoreQuoteItemAi>[];

    int parsePriceToken(String numStr, bool hasRb) {
      final cleaned = numStr.replaceAll('.', '').replaceAll(',', '');
      final val = int.tryParse(cleaned) ?? 0;
      if (val <= 0) return 0;
      if (hasRb && val < 1000) return val * 1000;
      if (val < 500) return val * 1000;
      return val;
    }

    int shippingFee = 0;
    final shipRegex = RegExp(
      r'ongkir(?:nya)?[^0-9]{0,10}(\d+(?:[.,]\d+)?)\s*(rb|ribu|k)?',
      caseSensitive: false,
    );
    final shipMatch = shipRegex.firstMatch(lower);
    if (shipMatch != null) {
      shippingFee =
          parsePriceToken(shipMatch.group(1)!, shipMatch.group(2) != null);
    }

    // Strip shipping-fee phrase before parsing ingredient prices so "ongkirnya 20rb"
    // is NEVER mistaken for an ingredient's price!
    final textWithoutShipping = lower.replaceAll(shipRegex, ' ');

    // Match each ingredient keyword followed by a number
    final keywordMap = <String, List<String>>{
      'ayam': ['ayam', 'daging'],
      'beras': ['beras'],
      'cabai_rawit': ['cabai rawit', 'cabe rawit', 'cabai', 'cabe'],
      'cabai_keriting': ['keriting'],
      'telur_ayam': ['telur', 'telor'],
      'minyak_goreng': ['minyak'],
      'bawang_merah': ['bawang'],
    };

    for (final need in needs) {
      final aliases = keywordMap[need.key] ?? [need.name.toLowerCase()];
      for (final alias in aliases) {
        final pattern = RegExp(
          '${RegExp.escape(alias)}[^0-9]{0,18}(\\d+(?:[.,]\\d+)?)\\s*(rb|ribu|k)?',
          caseSensitive: false,
        );
        final m = pattern.firstMatch(textWithoutShipping);
        if (m != null) {
          final price = parsePriceToken(m.group(1)!, m.group(2) != null);
          if (price >= 1000) {
            items.add(
              LiveStoreQuoteItemAi(
                ingredientKey: need.key,
                unitPrice: price,
                availableKg: 999.0,
              ),
            );
            break;
          }
        }
      }
    }

    // Fallback: single price without ingredient name applies to first need
    // ONLY if the message is NOT a final/rejection message and has a price outside ongkir.
    if (items.isEmpty && needs.isNotEmpty && !_detectFinalPriceReply(lower)) {
      final m = RegExp(r'(\d+(?:[.,]\d+)?)\s*(rb|ribu|k|/kg)')
          .firstMatch(textWithoutShipping);
      if (m != null) {
        final price = parsePriceToken(m.group(1)!, m.group(2) != '/kg');
        if (price >= 1000) {
          items.add(
            LiveStoreQuoteItemAi(
              ingredientKey: needs.first.key,
              unitPrice: price,
              availableKg: 999.0,
            ),
          );
        }
      }
    }

    double deliveryHour = 5.5;
    final timeMatch =
        RegExp(r'(?:krm|kirim|antar|jam)\s*(\d{1,2})[.:](\d{2})')
            .firstMatch(lower);
    if (timeMatch != null) {
      final h = int.tryParse(timeMatch.group(1)!) ?? 5;
      final min = int.tryParse(timeMatch.group(2)!) ?? 30;
      deliveryHour = h + (min / 60.0);
    }

    return ParsedLiveStoreReplyAi(
      items: items,
      shippingFee: shippingFee,
      deliveryHour: deliveryHour,
      securityFlag: false,
      summary: 'Ekstraksi deterministik balasan Telegram',
    );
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

  /// Mengembalikan seluruh data lokal (profil, toko langganan, resep, riwayat,
  /// notifikasi, dan preferensi) ke kondisi contoh awal.
  Future<void> resetAllLocalData() async {
    stopTelegramPolling();
    _clearLiveRunState();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    _lastTelegramUpdateId = 0;
    _activeTelegramChatId = null;
    liveReplyCount = 0;
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;
    _activeOverrideRecipe = null;
    _activeOverridePortions = null;
    _activeOverrideDeadline = null;
    editableNeeds = [];
    needsConfirmedByUser = false;
    policy.resetIdempotency();

    await _storage.resetAll();
    darkTheme = false;
    language = AppI18n.indonesian;
    AppI18n.language = language;
    notificationsEnabled = true;
    profile = const BusinessProfile();
    subscribedStores = List<StoreProfile>.from(MockStoreSimulator.stores);
    recipes = List<Recipe>.from(MockStoreSimulator.defaultRecipes);
    catalog = List<IngredientCatalogItem>.from(MockStoreSimulator.catalogItems);
    orderHistory = List<OrderRecord>.from(MockStoreSimulator.seedOrders);
    notifications =
        List<NotificationItem>.from(MockStoreSimulator.seedNotifications);
    selectedCategory = null;
    searchQuery = '';
    orderPromptText = '';
    selectedScenario = ScenarioType.aNormal;
    selectedAnalyticsRange = AnalyticsRange.days7;
    aiInsightStreaming = false;
    aiInsightText = null;
    aiInsightError = null;
    manualReplyState = const ManualReplyParseState();
    draftRecipeState = const DraftRecipeState();
    shoppingListText = null;
    marketAlerts = const [];
    liveMarketPrices = const [];
    marketUpdatedAtLabel = null;
    hasUserRunAgent = false;
    lastAiOrderSummary = null;

    _syncPolicyWhitelist();
    _executeDeterministicRun(
      rawOrderText:
          'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00.',
      scenario: ScenarioType.aNormal,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
    await _storage.saveOrders(orderHistory);
    await _storage.saveRecipes(recipes);
    await _storage.saveSubscribedStores(subscribedStores);
    snackbarMessage = 'Data lokal dikembalikan ke kondisi awal.';
    notifyListeners();
  }

  void resetFlow() {
    stopTelegramPolling();
    _clearLiveRunState();
    _liveTelegramChatByStoreId.clear();
    _liveTelegramStoreIdByChat.clear();
    _activeOverrideRecipe = null;
    _activeOverridePortions = null;
    _activeOverrideDeadline = null;
    editableNeeds = [];
    needsConfirmedByUser = false;
    liveReplyCount = 0;
    liveNegotiationRound = 0;
    liveNegotiationFinished = false;
    pendingNegotiationFinishAlert = false;
    liveAgentEventBanner = null;
    liveAgentEventIsAlert = false;
    hasUserRunAgent = false;
    lastAiOrderSummary = null;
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
        final capitalized = prompt[0].toUpperCase() + prompt.substring(1);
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
    final cleanedGrams = gramsText?.replaceAll(RegExp(r'[^0-9.,]'), '');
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
    final prompt = '$portions porsi ${recipe.menuName}';
    orderPromptText = prompt;
    shoppingListText = null;
    _activeOverrideRecipe = recipe;
    _activeOverridePortions = portions;
    _activeOverrideDeadline = 0.0;
    deliveryTimeConfirmedByUser = false;
    hasUserRunAgent = true;
    needsConfirmedByUser = false;
    lastAiOrderSummary =
        'Resep "${recipe.menuName}" ($portions porsi) siap ditinjau bahannya.';
    _executeDeterministicRun(
      rawOrderText: prompt,
      scenario: selectedScenario,
      appliedRescueIds: const {},
      preserveNotice: false,
    );
    final run = activeRun;
    if (run != null) {
      editableNeeds = _buildStockAwareEditableNeeds(run.needs);
    }
    notifyListeners();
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
      baselineSpend: run.baselineSpend,
      costPerPortion: run.breakdown.totalCostPerPortion,
      costRatioPercent: (run.breakdown.costRatio * 1000).round() / 10.0,
      status: status,
      cartHashShort:
          run.cartHash.substring(0, math.min(8, run.cartHash.length)),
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