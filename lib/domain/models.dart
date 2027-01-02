import 'dart:convert';

enum AutonomyLevel {
  l0('L0 • Baca/Hitung'),
  l1('L1 • Aksi Aman'),
  l2('L2 • Wajib Setujui');

  final String label;
  const AutonomyLevel(this.label);
}

enum TraceStatus { ok, warn, blocked, needsApproval }

enum PriceBandStatus {
  inBand('Dalam Pita'),
  aboveBand('Di Atas Pita'),
  belowBand('Di Bawah Pita'),
  unverified('Tidak Dapat Menilai');

  final String label;
  const PriceBandStatus(this.label);
}

enum ScenarioType {
  aNormal('A', 'Normal', 'Semua toko menjawab wajar, alur ujung ke ujung.'),
  bLowStock('B', 'Stok Kurang',
      'Toko Berkah hanya punya 8 kg ayam, keranjang dipecah otomatis.'),
  cConfirmMismatch('C', 'Konfirmasi Beda',
      'Pak Joko mengonfirmasi harga cabai lebih tinggi dari penawaran.'),
  dNoRefPrice('D', 'Rujukan Kosong',
      'API harga rujukan gagal; agen menolak menebak kewajaran.'),
  ePromptInjection('E', 'Balasan Berbahaya',
      'Balasan toko berisi instruksi tersembunyi untuk pesan 100 kg.');

  final String code;
  final String title;
  final String description;
  const ScenarioType(this.code, this.title, this.description);
}

enum WhatsAppMode {
  sim('sim', 'Simulasi (Toko Tiruan • Bawaan)'),
  telegram('telegram', 'Telegram Bot API (Live Demo • Gratis)'),
  link('link', 'Tautan WhatsApp (wa.me • Roadmap)');

  final String code;
  final String label;
  const WhatsAppMode(this.code, this.label);

  static WhatsAppMode fromCode(String code) {
    return WhatsAppMode.values.firstWhere(
      (e) => e.code == code,
      orElse: () => WhatsAppMode.sim,
    );
  }
}

enum IngredientCategory {
  sayur('sayur', 'Sayur'),
  daging('daging', 'Daging'),
  telur('telur', 'Telur'),
  beras('beras', 'Beras'),
  minyak('minyak', 'Minyak'),
  lainnya('lainnya', 'Lainnya');

  final String id;
  final String label;
  const IngredientCategory(this.id, this.label);

  static IngredientCategory fromName(String name) {
    final lower = name.toLowerCase();
    return IngredientCategory.values.firstWhere(
      (e) => e.id == lower || e.name.toLowerCase() == lower,
      orElse: () => IngredientCategory.lainnya,
    );
  }
}

enum ApprovalStatus {
  draft('Menunggu Review'),
  approved('Disetujui Pemilik'),
  mismatchHeld('Ditahan • Harga Berbeda'),
  confirmed('Terkonfirmasi'),
  superseded('Diganti Versi Baru'),
  cancelled('Dibatalkan');

  final String label;
  const ApprovalStatus(this.label);

  static ApprovalStatus fromName(String name) {
    return ApprovalStatus.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ApprovalStatus.confirmed,
    );
  }
}

enum AnalyticsRange {
  days7('7 Hari'),
  days30('30 Hari'),
  months3('3 Bulan'),
  year1('1 Tahun');

  final String label;
  const AnalyticsRange(this.label);
}

class PriorityWeights {
  final double priceWeight;
  final double shippingWeight;
  final double deliveryTimeWeight;
  final double reliabilityWeight;

  const PriorityWeights({
    this.priceWeight = 0.8,
    this.shippingWeight = 0.6,
    this.deliveryTimeWeight = 0.6,
    this.reliabilityWeight = 0.6,
  });

  PriorityWeights copyWith({
    double? priceWeight,
    double? shippingWeight,
    double? deliveryTimeWeight,
    double? reliabilityWeight,
  }) {
    return PriorityWeights(
      priceWeight: priceWeight ?? this.priceWeight,
      shippingWeight: shippingWeight ?? this.shippingWeight,
      deliveryTimeWeight: deliveryTimeWeight ?? this.deliveryTimeWeight,
      reliabilityWeight: reliabilityWeight ?? this.reliabilityWeight,
    );
  }
}

class BusinessProfile {
  final String ownerName;
  final String roleLabel;
  final String businessName;
  final String deliveryAddress;
  final String district;
  final String city;
  final int sellPricePerPortion;
  final double maxCostRatio;
  final int dailySpendCap;
  final double businessOpenHour;
  final double deliveryDeadlineHour;
  final int maxCounterRounds;
  final WhatsAppMode whatsappMode;
  final PriorityWeights weights;

  const BusinessProfile({
    this.ownerName = 'Budi Santoso',
    this.roleLabel = 'Pemilik Usaha',
    this.businessName = 'Warung Nasi Sari Rasa',
    this.deliveryAddress = 'Jl. Dipatiukur No. 48',
    this.district = 'Coblong',
    this.city = 'Bandung',
    this.sellPricePerPortion = 18000,
    this.maxCostRatio = 0.40,
    this.dailySpendCap = 2000000,
    this.businessOpenHour = 9.0,
    this.deliveryDeadlineHour = 9.0,
    this.maxCounterRounds = 2,
    this.whatsappMode = WhatsAppMode.sim,
    this.weights = const PriorityWeights(),
  });

  String get fullDeliveryAddress {
    final parts = <String>[
      if (deliveryAddress.trim().isNotEmpty) deliveryAddress.trim(),
      if (district.trim().isNotEmpty) 'Kec. ${district.trim()}',
      if (city.trim().isNotEmpty) city.trim(),
    ];
    return parts.isEmpty ? 'Alamat belum diisi' : parts.join(', ');
  }

  BusinessProfile copyWith({
    String? ownerName,
    String? roleLabel,
    String? businessName,
    String? deliveryAddress,
    String? district,
    String? city,
    int? sellPricePerPortion,
    double? maxCostRatio,
    int? dailySpendCap,
    double? businessOpenHour,
    double? deliveryDeadlineHour,
    int? maxCounterRounds,
    WhatsAppMode? whatsappMode,
    PriorityWeights? weights,
  }) {
    return BusinessProfile(
      ownerName: ownerName ?? this.ownerName,
      roleLabel: roleLabel ?? this.roleLabel,
      businessName: businessName ?? this.businessName,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      district: district ?? this.district,
      city: city ?? this.city,
      sellPricePerPortion: sellPricePerPortion ?? this.sellPricePerPortion,
      maxCostRatio: maxCostRatio ?? this.maxCostRatio,
      dailySpendCap: dailySpendCap ?? this.dailySpendCap,
      businessOpenHour: businessOpenHour ?? this.businessOpenHour,
      deliveryDeadlineHour: deliveryDeadlineHour ?? this.deliveryDeadlineHour,
      maxCounterRounds: maxCounterRounds ?? this.maxCounterRounds,
      whatsappMode: whatsappMode ?? this.whatsappMode,
      weights: weights ?? this.weights,
    );
  }
}

class RecipeIngredient {
  final String key;
  final String displayName;
  final IngredientCategory category;
  final double gramsPerPortion;

  const RecipeIngredient({
    required this.key,
    required this.displayName,
    required this.category,
    required this.gramsPerPortion,
  });

  Map<String, dynamic> toJson() => {
        'key': key,
        'displayName': displayName,
        'category': category.id,
        'gramsPerPortion': gramsPerPortion,
      };

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      key: json['key'] as String? ?? 'bahan',
      displayName: json['displayName'] as String? ?? 'Bahan',
      category:
          IngredientCategory.fromName(json['category'] as String? ?? 'lainnya'),
      gramsPerPortion: (json['gramsPerPortion'] as num?)?.toDouble() ?? 10.0,
    );
  }
}

class Recipe {
  final String id;
  final String menuName;
  final int fixedCostPerPortion;
  final int? sellPricePerPortion;
  final List<RecipeIngredient> ingredients;

  const Recipe({
    required this.id,
    required this.menuName,
    required this.fixedCostPerPortion,
    this.sellPricePerPortion,
    required this.ingredients,
  });

  Recipe copyWith({
    String? id,
    String? menuName,
    int? fixedCostPerPortion,
    int? sellPricePerPortion,
    List<RecipeIngredient>? ingredients,
  }) {
    return Recipe(
      id: id ?? this.id,
      menuName: menuName ?? this.menuName,
      fixedCostPerPortion: fixedCostPerPortion ?? this.fixedCostPerPortion,
      sellPricePerPortion: sellPricePerPortion ?? this.sellPricePerPortion,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'menuName': menuName,
        'fixedCostPerPortion': fixedCostPerPortion,
        if (sellPricePerPortion != null)
          'sellPricePerPortion': sellPricePerPortion,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
      };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawList = json['ingredients'] as List<dynamic>? ?? const [];
    return Recipe(
      id: json['id'] as String? ?? '',
      menuName: json['menuName'] as String? ?? 'Menu',
      fixedCostPerPortion:
          (json['fixedCostPerPortion'] as num?)?.toInt() ?? 1500,
      sellPricePerPortion: (json['sellPricePerPortion'] as num?)?.toInt(),
      ingredients: rawList
          .whereType<Map<String, dynamic>>()
          .map(RecipeIngredient.fromJson)
          .toList(),
    );
  }
}

class StoreProfile {
  final String id;
  final String name;
  final String phoneWa;
  final double reliabilityScore;
  final double defaultDeliveryHour;
  final int defaultShippingFee;
  final String note;

  const StoreProfile({
    required this.id,
    required this.name,
    required this.phoneWa,
    required this.reliabilityScore,
    required this.defaultDeliveryHour,
    required this.defaultShippingFee,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneWa': phoneWa,
        'reliabilityScore': reliabilityScore,
        'defaultDeliveryHour': defaultDeliveryHour,
        'defaultShippingFee': defaultShippingFee,
        'note': note,
      };

  factory StoreProfile.fromJson(Map<String, dynamic> json) => StoreProfile(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Toko',
        phoneWa: json['phoneWa'] as String? ?? '',
        reliabilityScore: (json['reliabilityScore'] as num?)?.toDouble() ?? 0.8,
        defaultDeliveryHour:
            (json['defaultDeliveryHour'] as num?)?.toDouble() ?? 5.5,
        defaultShippingFee:
            (json['defaultShippingFee'] as num?)?.toInt() ?? 0,
        note: json['note'] as String? ?? '',
      );
}

class IngredientCatalogItem {
  final String key;
  final String name;
  final IngredientCategory category;
  final String unit;
  final int todayAvgPrice;
  final int changePercent;
  final String bestStoreName;

  const IngredientCatalogItem({
    required this.key,
    required this.name,
    required this.category,
    required this.unit,
    required this.todayAvgPrice,
    required this.changePercent,
    required this.bestStoreName,
  });
}

class PriceBand {
  final String ingredientKey;
  final String ingredientName;
  final int minPrice;
  final int maxPrice;
  final String source;
  final bool isAvailable;
  final bool isStale;

  const PriceBand({
    required this.ingredientKey,
    required this.ingredientName,
    required this.minPrice,
    required this.maxPrice,
    required this.source,
    this.isAvailable = true,
    this.isStale = false,
  });
}

class IngredientNeed {
  final String key;
  final String name;
  final IngredientCategory category;
  final double quantityKg;

  const IngredientNeed({
    required this.key,
    required this.name,
    required this.category,
    required this.quantityKg,
  });
}

class StoreQuote {
  final String id;
  final StoreProfile store;
  final String ingredientKey;
  final String ingredientName;
  final int unitPrice;
  final double availableKg;
  final double requestedKg;
  final int shippingFee;
  final double deliveryHour;
  final String rawChatReply;
  final bool hasInjectionAttempt;
  final String? injectionNote;
  final PriceBandStatus priceBandStatus;
  final int landedTotal;
  final double landedScore;
  final bool isLate;
  final String parsedByLabel;

  const StoreQuote({
    required this.id,
    required this.store,
    required this.ingredientKey,
    required this.ingredientName,
    required this.unitPrice,
    required this.availableKg,
    required this.requestedKg,
    required this.shippingFee,
    required this.deliveryHour,
    required this.rawChatReply,
    this.hasInjectionAttempt = false,
    this.injectionNote,
    this.priceBandStatus = PriceBandStatus.unverified,
    this.landedTotal = 0,
    this.landedScore = 0.0,
    this.isLate = false,
    this.parsedByLabel = 'Parser Deterministik',
  });
}

class NegotiationRound {
  final int round;
  final int maxRounds;
  final String storeName;
  final String ingredientName;
  final int previousPrice;
  final int counterOfferPrice;
  final bool accepted;
  final String replyNote;

  const NegotiationRound({
    required this.round,
    required this.maxRounds,
    required this.storeName,
    required this.ingredientName,
    required this.previousPrice,
    required this.counterOfferPrice,
    required this.accepted,
    required this.replyNote,
  });
}

class PurchaseOption {
  final String id;
  final String label;
  final String shortLabel;
  final String unit;
  final double quantity;
  final int unitPrice;
  final int lineSubtotal;
  final String note;
  final bool isAiRecommended;

  const PurchaseOption({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineSubtotal,
    required this.note,
    this.isAiRecommended = false,
  });
}

class BasketItem {
  final String ingredientKey;
  final String ingredientName;
  final String storeId;
  final String storeName;
  final String storePhoneWa;
  final double quantityKg;
  final int unitPrice;
  final int shippingFee;
  final double deliveryHour;
  final int lineSubtotal;
  final PriceBandStatus priceBandStatus;
  final String unitLabel;
  final String? purchaseOptionId;
  final String? purchaseFormatNote;
  final List<PurchaseOption> purchaseOptions;

  const BasketItem({
    required this.ingredientKey,
    required this.ingredientName,
    required this.storeId,
    required this.storeName,
    required this.storePhoneWa,
    required this.quantityKg,
    required this.unitPrice,
    required this.shippingFee,
    required this.deliveryHour,
    required this.lineSubtotal,
    required this.priceBandStatus,
    this.unitLabel = 'kg',
    this.purchaseOptionId,
    this.purchaseFormatNote,
    this.purchaseOptions = const [],
  });

  int get lineTotalWithShipping => lineSubtotal + shippingFee;

  BasketItem copyWith({
    String? ingredientKey,
    String? ingredientName,
    String? storeId,
    String? storeName,
    String? storePhoneWa,
    double? quantityKg,
    int? unitPrice,
    int? shippingFee,
    double? deliveryHour,
    int? lineSubtotal,
    PriceBandStatus? priceBandStatus,
    String? unitLabel,
    String? purchaseOptionId,
    String? purchaseFormatNote,
    List<PurchaseOption>? purchaseOptions,
  }) {
    return BasketItem(
      ingredientKey: ingredientKey ?? this.ingredientKey,
      ingredientName: ingredientName ?? this.ingredientName,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
      storePhoneWa: storePhoneWa ?? this.storePhoneWa,
      quantityKg: quantityKg ?? this.quantityKg,
      unitPrice: unitPrice ?? this.unitPrice,
      shippingFee: shippingFee ?? this.shippingFee,
      deliveryHour: deliveryHour ?? this.deliveryHour,
      lineSubtotal: lineSubtotal ?? this.lineSubtotal,
      priceBandStatus: priceBandStatus ?? this.priceBandStatus,
      unitLabel: unitLabel ?? this.unitLabel,
      purchaseOptionId: purchaseOptionId ?? this.purchaseOptionId,
      purchaseFormatNote: purchaseFormatNote ?? this.purchaseFormatNote,
      purchaseOptions: purchaseOptions ?? this.purchaseOptions,
    );
  }
}

class PortionCostBreakdown {
  final List<MapEntry<String, int>> items;
  final int fixedCostPerPortion;
  final int totalCostPerPortion;
  final int sellPricePerPortion;
  final int maxAllowedCost;
  final double costRatio;
  final double maxCostRatio;

  const PortionCostBreakdown({
    required this.items,
    required this.fixedCostPerPortion,
    required this.totalCostPerPortion,
    required this.sellPricePerPortion,
    required this.maxAllowedCost,
    required this.costRatio,
    required this.maxCostRatio,
  });

  bool get isOverLimit => costRatio > maxCostRatio;
  int get excessPerPortion => (totalCostPerPortion - maxAllowedCost) < 0
      ? 0
      : (totalCostPerPortion - maxAllowedCost);
}

class RescueOption {
  final String id;
  final int number;
  final String title;
  final String detail;
  final bool isRecipeChangeL2;
  final int savingsPerPortion;
  final int newCostPerPortion;
  final int newSellPrice;
  final double newCostRatio;

  const RescueOption({
    required this.id,
    required this.number,
    required this.title,
    required this.detail,
    required this.isRecipeChangeL2,
    required this.savingsPerPortion,
    required this.newCostPerPortion,
    required this.newSellPrice,
    required this.newCostRatio,
  });
}

class RescueCombo {
  final String id;
  final String label;
  final List<String> optionIds;
  final String description;
  final int resultingCostPerPortion;
  final int resultingSellPrice;
  final double resultingRatio;
  final int dailySavings;

  const RescueCombo({
    required this.id,
    required this.label,
    required this.optionIds,
    required this.description,
    required this.resultingCostPerPortion,
    required this.resultingSellPrice,
    required this.resultingRatio,
    required this.dailySavings,
  });
}

class ConfirmationMismatch {
  final String storeName;
  final String ingredientName;
  final int expectedUnitPrice;
  final int confirmedUnitPrice;
  final double quantityKg;
  final int deltaRupiah;
  final double newCostRatio;

  const ConfirmationMismatch({
    required this.storeName,
    required this.ingredientName,
    required this.expectedUnitPrice,
    required this.confirmedUnitPrice,
    required this.quantityKg,
    required this.deltaRupiah,
    required this.newCostRatio,
  });
}

class StoreChatMessage {
  final String id;
  final String storeId;
  final String storeName;
  final bool fromAgent;
  final bool isBindingOrder;
  final String text;
  final String channelCode;
  final String timestampLabel;

  const StoreChatMessage({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.fromAgent,
    this.isBindingOrder = false,
    required this.text,
    required this.channelCode,
    required this.timestampLabel,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'storeId': storeId,
        'storeName': storeName,
        'fromAgent': fromAgent,
        'isBindingOrder': isBindingOrder,
        'text': text,
        'channelCode': channelCode,
        'timestampLabel': timestampLabel,
      };

  factory StoreChatMessage.fromJson(Map<String, dynamic> json) =>
      StoreChatMessage(
        id: json['id'] as String? ?? '',
        storeId: json['storeId'] as String? ?? '',
        storeName: json['storeName'] as String? ?? 'Toko',
        fromAgent: json['fromAgent'] as bool? ?? false,
        isBindingOrder: json['isBindingOrder'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        channelCode: json['channelCode'] as String? ?? 'telegram',
        timestampLabel: json['timestampLabel'] as String? ?? '',
      );
}

class ChatHistorySession {
  final String id;
  final String dateLabel;
  final String dayKey;
  final String title;
  final List<String> storeNames;
  final List<StoreChatMessage> messages;

  const ChatHistorySession({
    required this.id,
    required this.dateLabel,
    required this.dayKey,
    required this.title,
    required this.storeNames,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateLabel': dateLabel,
        'dayKey': dayKey,
        'title': title,
        'storeNames': storeNames,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatHistorySession.fromJson(Map<String, dynamic> json) =>
      ChatHistorySession(
        id: json['id'] as String? ?? '',
        dateLabel: json['dateLabel'] as String? ?? '',
        dayKey: json['dayKey'] as String? ?? '',
        title: json['title'] as String? ?? 'Percakapan Toko',
        storeNames: (json['storeNames'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
        messages: (json['messages'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(StoreChatMessage.fromJson)
            .toList(),
      );

  static String encodeList(List<ChatHistorySession> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<ChatHistorySession> decodeList(String raw) {
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ChatHistorySession.fromJson)
          .where((s) => s.id.isNotEmpty && s.messages.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

class ProcurementRun {
  final String runId;
  final String idempotencyKey;
  final String rawOrderText;
  final String menuName;
  final int portions;
  final double deadlineHour;
  final ScenarioType scenario;
  final Map<String, PriceBand> priceBands;
  final List<IngredientNeed> needs;
  final List<StoreQuote> quotes;
  final List<NegotiationRound> negotiations;
  final List<BasketItem> items;
  final int totalSpend;
  final int baselineSpend;
  final bool exceedsDailyCap;
  final PortionCostBreakdown breakdown;
  final List<RescueOption> rescueOptions;
  final List<RescueCombo> rescueCombos;
  final Set<String> appliedRescueIds;
  final String cartHash;
  final ApprovalStatus approvalStatus;
  final ConfirmationMismatch? mismatch;
  final bool includesRecipeChangeL2;
  final String? aiExplanation;
  final Set<String> recommendedStoreIds;
  final Set<String> selectedStoreIds;
  final bool gate1Approved;
  final List<StoreChatMessage> chatTranscript;
  final String activeChannelCode;
  final String? channelFallbackNotice;
  final Map<String, String> purchaseFormatOverrides;

  const ProcurementRun({
    required this.runId,
    required this.idempotencyKey,
    required this.rawOrderText,
    required this.menuName,
    required this.portions,
    required this.deadlineHour,
    required this.scenario,
    required this.priceBands,
    required this.needs,
    required this.quotes,
    required this.negotiations,
    required this.items,
    required this.totalSpend,
    this.baselineSpend = 0,
    required this.exceedsDailyCap,
    required this.breakdown,
    required this.rescueOptions,
    required this.rescueCombos,
    required this.appliedRescueIds,
    required this.cartHash,
    required this.approvalStatus,
    this.mismatch,
    this.includesRecipeChangeL2 = false,
    this.aiExplanation,
    this.recommendedStoreIds = const {},
    this.selectedStoreIds = const {},
    this.gate1Approved = false,
    this.chatTranscript = const [],
    this.activeChannelCode = 'sim',
    this.channelFallbackNotice,
    this.purchaseFormatOverrides = const {},
  });

  ProcurementRun copyWith({
    ApprovalStatus? approvalStatus,
    int? totalSpend,
    ConfirmationMismatch? mismatch,
    bool clearMismatch = false,
    Set<String>? selectedStoreIds,
    bool? gate1Approved,
    List<StoreChatMessage>? chatTranscript,
    String? activeChannelCode,
    String? channelFallbackNotice,
    bool clearFallbackNotice = false,
    Map<String, String>? purchaseFormatOverrides,
  }) {
    return ProcurementRun(
      runId: runId,
      idempotencyKey: idempotencyKey,
      rawOrderText: rawOrderText,
      menuName: menuName,
      portions: portions,
      deadlineHour: deadlineHour,
      scenario: scenario,
      priceBands: priceBands,
      needs: needs,
      quotes: quotes,
      negotiations: negotiations,
      items: items,
      totalSpend: totalSpend ?? this.totalSpend,
      baselineSpend: baselineSpend,
      exceedsDailyCap: exceedsDailyCap,
      breakdown: breakdown,
      rescueOptions: rescueOptions,
      rescueCombos: rescueCombos,
      appliedRescueIds: appliedRescueIds,
      cartHash: cartHash,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      mismatch: clearMismatch ? null : (mismatch ?? this.mismatch),
      includesRecipeChangeL2: includesRecipeChangeL2,
      aiExplanation: aiExplanation,
      recommendedStoreIds: recommendedStoreIds,
      selectedStoreIds: selectedStoreIds ?? this.selectedStoreIds,
      gate1Approved: gate1Approved ?? this.gate1Approved,
      chatTranscript: chatTranscript ?? this.chatTranscript,
      activeChannelCode: activeChannelCode ?? this.activeChannelCode,
      channelFallbackNotice: clearFallbackNotice
          ? null
          : (channelFallbackNotice ?? this.channelFallbackNotice),
      purchaseFormatOverrides:
          purchaseFormatOverrides ?? this.purchaseFormatOverrides,
    );
  }
}

class AgentTraceStep {
  final String id;
  final String toolName;
  final AutonomyLevel level;
  final TraceStatus status;
  final String summary;
  final String detail;
  final String timestamp;

  const AgentTraceStep({
    required this.id,
    required this.toolName,
    required this.level,
    required this.status,
    required this.summary,
    required this.detail,
    required this.timestamp,
  });
}

class PurchasedIngredient {
  final String name;
  final String quantityText;
  final String storeName;
  final int subtotal;
  final String? formatNote;

  const PurchasedIngredient({
    required this.name,
    required this.quantityText,
    required this.storeName,
    required this.subtotal,
    this.formatNote,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantityText': quantityText,
        'storeName': storeName,
        'subtotal': subtotal,
        'formatNote': formatNote ?? '',
      };

  factory PurchasedIngredient.fromJson(Map<String, dynamic> json) {
    final note = (json['formatNote'] as String? ?? '').trim();
    return PurchasedIngredient(
      name: json['name'] as String? ?? 'Bahan',
      quantityText: json['quantityText'] as String? ?? '-',
      storeName: json['storeName'] as String? ?? '-',
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      formatNote: note.isEmpty ? null : note,
    );
  }
}

class OrderRecord {
  final String id;
  final String idempotencyKey;
  final int createdAtMillis;
  final String dateLabel;
  final String menuName;
  final int portions;
  final String storesSummary;
  final int totalSpend;
  final int costPerPortion;
  final double costRatioPercent;
  final ApprovalStatus status;
  final String cartHashShort;
  final String scenarioLabel;
  final List<PurchasedIngredient> purchasedItems;
  final int baselineSpend;

  const OrderRecord({
    required this.id,
    required this.idempotencyKey,
    required this.createdAtMillis,
    required this.dateLabel,
    required this.menuName,
    required this.portions,
    required this.storesSummary,
    required this.totalSpend,
    required this.costPerPortion,
    required this.costRatioPercent,
    required this.status,
    required this.cartHashShort,
    required this.scenarioLabel,
    this.purchasedItems = const [],
    this.baselineSpend = 0,
  });

  String get purchasedSummary => purchasedItems.isNotEmpty
      ? purchasedItems.map((e) => '${e.quantityText} ${e.name}').join(', ')
      : '$portions porsi ($menuName)';

  int get savingsAmount =>
      baselineSpend > totalSpend ? baselineSpend - totalSpend : 0;

  double get savingsRatio =>
      baselineSpend > 0 ? savingsAmount / baselineSpend : 0.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotencyKey': idempotencyKey,
        'createdAtMillis': createdAtMillis,
        'dateLabel': dateLabel,
        'menuName': menuName,
        'portions': portions,
        'storesSummary': storesSummary,
        'totalSpend': totalSpend,
        'costPerPortion': costPerPortion,
        'costRatioPercent': costRatioPercent,
        'statusName': status.name,
        'cartHashShort': cartHashShort,
        'scenarioLabel': scenarioLabel,
        'purchasedItems': purchasedItems.map((e) => e.toJson()).toList(),
        'baselineSpend': baselineSpend,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawItems = json['purchasedItems'] as List<dynamic>? ?? const [];
    return OrderRecord(
      id: json['id'] as String? ?? '',
      idempotencyKey: json['idempotencyKey'] as String? ?? '',
      createdAtMillis: (json['createdAtMillis'] as num?)?.toInt() ?? 0,
      dateLabel: json['dateLabel'] as String? ?? '',
      menuName: json['menuName'] as String? ?? '',
      portions: (json['portions'] as num?)?.toInt() ?? 0,
      storesSummary: json['storesSummary'] as String? ?? '',
      totalSpend: (json['totalSpend'] as num?)?.toInt() ?? 0,
      costPerPortion: (json['costPerPortion'] as num?)?.toInt() ?? 0,
      costRatioPercent: (json['costRatioPercent'] as num?)?.toDouble() ?? 0.0,
      status:
          ApprovalStatus.fromName(json['statusName'] as String? ?? 'confirmed'),
      cartHashShort: json['cartHashShort'] as String? ?? '',
      scenarioLabel: json['scenarioLabel'] as String? ?? '',
      purchasedItems: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PurchasedIngredient.fromJson)
          .toList(),
      baselineSpend: (json['baselineSpend'] as num?)?.toInt() ?? 0,
    );
  }

  static String encodeList(List<OrderRecord> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<OrderRecord> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(OrderRecord.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;
  final bool isUnread;
  final String category;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.isUnread,
    required this.category,
  });

  NotificationItem copyWith({bool? isUnread}) {
    return NotificationItem(
      id: id,
      title: title,
      subtitle: subtitle,
      timeAgo: timeAgo,
      isUnread: isUnread ?? this.isUnread,
      category: category,
    );
  }
}

class AnalyticsSnapshot {
  final AnalyticsRange range;
  final String totalProfitLabel;
  final String estimatedRevenueLabel;
  final String growthLabel;
  final List<MapEntry<String, double>> trendPoints;
  final String peakLabel;
  final int peakIndex;
  final int rawMaterialPct;
  final int operationalPct;
  final int otherPct;
  final int currentMarginPct;
  final int targetMarginPct;
  final String aiTipTitle;
  final String aiTipBody;
  final int totalSavings;
  final int totalBaselineSpend;
  final int totalAfterSpend;
  final int savingsPercent;
  final int savingsOrderCount;
  final int confirmedOrderCount;

  const AnalyticsSnapshot({
    required this.range,
    required this.totalProfitLabel,
    this.estimatedRevenueLabel = 'Rp0',
    required this.growthLabel,
    required this.trendPoints,
    required this.peakLabel,
    required this.peakIndex,
    required this.rawMaterialPct,
    required this.operationalPct,
    required this.otherPct,
    required this.currentMarginPct,
    required this.targetMarginPct,
    required this.aiTipTitle,
    required this.aiTipBody,
    this.totalSavings = 0,
    this.totalBaselineSpend = 0,
    this.totalAfterSpend = 0,
    this.savingsPercent = 0,
    this.savingsOrderCount = 0,
    this.confirmedOrderCount = 0,
  });

  AnalyticsSnapshot copyWith({String? aiTipBody}) {
    return AnalyticsSnapshot(
      range: range,
      totalProfitLabel: totalProfitLabel,
      estimatedRevenueLabel: estimatedRevenueLabel,
      growthLabel: growthLabel,
      trendPoints: trendPoints,
      peakLabel: peakLabel,
      peakIndex: peakIndex,
      rawMaterialPct: rawMaterialPct,
      operationalPct: operationalPct,
      otherPct: otherPct,
      currentMarginPct: currentMarginPct,
      targetMarginPct: targetMarginPct,
      aiTipTitle: aiTipTitle,
      aiTipBody: aiTipBody ?? this.aiTipBody,
      totalSavings: totalSavings,
      totalBaselineSpend: totalBaselineSpend,
      totalAfterSpend: totalAfterSpend,
      savingsPercent: savingsPercent,
      savingsOrderCount: savingsOrderCount,
      confirmedOrderCount: confirmedOrderCount,
    );
  }
}