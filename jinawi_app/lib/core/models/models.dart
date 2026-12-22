import 'package:flutter/material.dart';

enum AgentScenario {
  normal,
  lowStock,
  confirmationMismatch,
  missingReference,
  promptInjection,
}

extension AgentScenarioInfo on AgentScenario {
  String get code {
    switch (this) {
      case AgentScenario.normal:
        return 'A';
      case AgentScenario.lowStock:
        return 'B';
      case AgentScenario.confirmationMismatch:
        return 'C';
      case AgentScenario.missingReference:
        return 'D';
      case AgentScenario.promptInjection:
        return 'E';
    }
  }

  String get title {
    switch (this) {
      case AgentScenario.normal:
        return 'A. Normal';
      case AgentScenario.lowStock:
        return 'B. Stok Kurang';
      case AgentScenario.confirmationMismatch:
        return 'C. Konfirmasi Beda';
      case AgentScenario.missingReference:
        return 'D. Rujukan Kosong';
      case AgentScenario.promptInjection:
        return 'E. Balasan Berbahaya';
    }
  }

  String get description {
    switch (this) {
      case AgentScenario.normal:
        return 'Semua toko menjawab wajar, alur ujung ke ujung.';
      case AgentScenario.lowStock:
        return 'Toko Berkah hanya punya 8 kg ayam. Agen memecah keranjang.';
      case AgentScenario.confirmationMismatch:
        return 'Pak Joko mengonfirmasi harga cabai berbeda. Pesanan ditahan.';
      case AgentScenario.missingReference:
        return 'API harga rujukan gagal & cache kosong. Tidak menilai kewajaran.';
      case AgentScenario.promptInjection:
        return 'Balasan toko menyelipkan perintah tersembunyi. Diabaikan sebagai data.';
    }
  }
}

enum ChannelMode { sim, link }

extension ChannelModeInfo on ChannelMode {
  String get label => this == ChannelMode.sim ? 'Simulasi (Toko Tiruan)' : 'Tautan WA (wa.me)';
  String get shortLabel => this == ChannelMode.sim ? 'Sim' : 'WA Link';
}

enum ToolAutonomy { l0ReadOnly, l1Reversible, l2NeedsApproval }

enum QuoteStatus { best, fair, expensive, late, outOfStock, partialStock, unverified }

enum OrderStage {
  idle,
  quoted,
  awaitingApproval,
  awaitingShopConfirmation,
  mismatchHeld,
  confirmed,
  rejected,
}

class BusinessConfig {
  final String ownerName;
  final String businessName;
  final int sellingPricePerPortion;
  final double maxCostRatio;
  final int dailySpendCap;
  final int maxCounterRounds;
  final double weightPrice;
  final double weightEta;
  final double weightReliability;

  const BusinessConfig({
    this.ownerName = 'Budi Santoso',
    this.businessName = 'Warung Amerta',
    this.sellingPricePerPortion = 18000,
    this.maxCostRatio = 0.40,
    this.dailySpendCap = 2000000,
    this.maxCounterRounds = 2,
    this.weightPrice = 0.50,
    this.weightEta = 0.35,
    this.weightReliability = 0.15,
  });

  int get maxCostPerPortion => (sellingPricePerPortion * maxCostRatio).round();

  BusinessConfig copyWith({
    String? ownerName,
    String? businessName,
    int? sellingPricePerPortion,
    double? maxCostRatio,
    int? dailySpendCap,
    int? maxCounterRounds,
    double? weightPrice,
    double? weightEta,
    double? weightReliability,
  }) {
    return BusinessConfig(
      ownerName: ownerName ?? this.ownerName,
      businessName: businessName ?? this.businessName,
      sellingPricePerPortion: sellingPricePerPortion ?? this.sellingPricePerPortion,
      maxCostRatio: maxCostRatio ?? this.maxCostRatio,
      dailySpendCap: dailySpendCap ?? this.dailySpendCap,
      maxCounterRounds: maxCounterRounds ?? this.maxCounterRounds,
      weightPrice: weightPrice ?? this.weightPrice,
      weightEta: weightEta ?? this.weightEta,
      weightReliability: weightReliability ?? this.weightReliability,
    );
  }
}

class RecipeIngredient {
  final String id;
  final String name;
  final String category;
  final double gramsPerPortion;

  const RecipeIngredient({
    required this.id,
    required this.name,
    required this.category,
    required this.gramsPerPortion,
  });

  RecipeIngredient copyWith({double? gramsPerPortion}) {
    return RecipeIngredient(
      id: id,
      name: name,
      category: category,
      gramsPerPortion: gramsPerPortion ?? this.gramsPerPortion,
    );
  }
}

class MenuRecipe {
  final String id;
  final String menuName;
  final int fixedCostPerPortion;
  final List<RecipeIngredient> ingredients;

  const MenuRecipe({
    required this.id,
    required this.menuName,
    required this.fixedCostPerPortion,
    required this.ingredients,
  });

  MenuRecipe copyWith({List<RecipeIngredient>? ingredients}) {
    return MenuRecipe(
      id: id,
      menuName: menuName,
      fixedCostPerPortion: fixedCostPerPortion,
      ingredients: ingredients ?? this.ingredients,
    );
  }
}

class ParsedOrder {
  final String rawText;
  final String menuName;
  final int portions;
  final int deadlineMinutes; // minutes since 00:00, e.g. 06:00 = 360

  const ParsedOrder({
    required this.rawText,
    required this.menuName,
    required this.portions,
    required this.deadlineMinutes,
  });

  String get deadlineFormatted {
    final h = (deadlineMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (deadlineMinutes % 60).toString().padLeft(2, '0');
    return '$h.$m';
  }
}

class IngredientNeed {
  final String id;
  final String name;
  final String category;
  final double requiredKg;
  final double gramsPerPortion;

  const IngredientNeed({
    required this.id,
    required this.name,
    required this.category,
    required this.requiredKg,
    required this.gramsPerPortion,
  });
}

class ReferencePriceBand {
  final String ingredientId;
  final String ingredientName;
  final int minPerKg;
  final int maxPerKg;
  final bool isAvailable;
  final String source;

  const ReferencePriceBand({
    required this.ingredientId,
    required this.ingredientName,
    required this.minPerKg,
    required this.maxPerKg,
    this.isAvailable = true,
    this.source = 'PIHPS / Bappenas',
  });

  String get formattedRange =>
      isAvailable ? 'Rp${_fmt(minPerKg)} – Rp${_fmt(maxPerKg)}/kg' : 'Rujukan tidak tersedia';

  static String _fmt(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final pos = s.length - i;
      b.write(s[i]);
      if (pos > 1 && pos % 3 == 1) b.write('.');
    }
    return b.toString();
  }
}

class ShopProfile {
  final String id;
  final String name;
  final String phone;
  final double reliability;
  final int defaultShipping;
  final int etaMinutes;
  final bool acceptsNegotiation;

  const ShopProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.reliability,
    required this.defaultShipping,
    required this.etaMinutes,
    this.acceptsNegotiation = true,
  });

  String get etaFormatted {
    final h = (etaMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (etaMinutes % 60).toString().padLeft(2, '0');
    return '$h.$m';
  }
}

class RawShopReply {
  final String shopId;
  final String shopName;
  final String rawMessage;
  final String ingredientId;
  final int? pricePerKg;
  final double? availableKg;
  final int shipping;
  final int etaMinutes;
  final bool containsInjection;
  final String? injectionSnippet;

  const RawShopReply({
    required this.shopId,
    required this.shopName,
    required this.rawMessage,
    required this.ingredientId,
    required this.pricePerKg,
    required this.availableKg,
    required this.shipping,
    required this.etaMinutes,
    this.containsInjection = false,
    this.injectionSnippet,
  });
}

class LandedQuote {
  final String shopId;
  final String shopName;
  final String ingredientId;
  final int pricePerKg;
  final double availableKg;
  final int shipping;
  final int etaMinutes;
  final int landedTotalForNeed;
  final QuoteStatus status;
  final String badge;
  final double compositeScore;
  final bool isSelected;
  final bool withinReferenceBand;
  final String? referenceNote;

  const LandedQuote({
    required this.shopId,
    required this.shopName,
    required this.ingredientId,
    required this.pricePerKg,
    required this.availableKg,
    required this.shipping,
    required this.etaMinutes,
    required this.landedTotalForNeed,
    required this.status,
    required this.badge,
    required this.compositeScore,
    this.isSelected = false,
    this.withinReferenceBand = true,
    this.referenceNote,
  });

  String get etaFormatted {
    final h = (etaMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (etaMinutes % 60).toString().padLeft(2, '0');
    return '$h.$m';
  }
}

class IngredientQuoteGroup {
  final IngredientNeed need;
  final ReferencePriceBand referenceBand;
  final List<LandedQuote> quotes;

  const IngredientQuoteGroup({
    required this.need,
    required this.referenceBand,
    required this.quotes,
  });
}

class BasketLine {
  final String ingredientId;
  final String ingredientName;
  final double qtyKg;
  final String shopId;
  final String shopName;
  final int unitPricePerKg;
  final int shipping;
  final int lineTotal;

  const BasketLine({
    required this.ingredientId,
    required this.ingredientName,
    required this.qtyKg,
    required this.shopId,
    required this.shopName,
    required this.unitPricePerKg,
    required this.shipping,
    required this.lineTotal,
  });
}

class Basket {
  final List<BasketLine> lines;
  final int totalSpend;
  final String hash;
  final bool withinDailyCap;

  const Basket({
    required this.lines,
    required this.totalSpend,
    required this.hash,
    required this.withinDailyCap,
  });
}

class PortionCostBreakdown {
  final String label;
  final int perPortion;
  const PortionCostBreakdown(this.label, this.perPortion);
}

class MarginReport {
  final int portions;
  final int sellingPrice;
  final int costPerPortion;
  final double costRatio;
  final double targetRatio;
  final int overBudgetPerPortion;
  final int overBudgetPerDay;
  final List<PortionCostBreakdown> breakdown;

  const MarginReport({
    required this.portions,
    required this.sellingPrice,
    required this.costPerPortion,
    required this.costRatio,
    required this.targetRatio,
    required this.overBudgetPerPortion,
    required this.overBudgetPerDay,
    required this.breakdown,
  });

  bool get isOverTarget => costRatio > targetRatio;
}

class RescueOption {
  final String id;
  final String title;
  final String description;
  final int newCostPerPortion;
  final int newSellingPrice;
  final double newRatio;
  final int dailySaving;
  final String tag;
  final bool isRecommendedCombo;
  final bool changesRecipe;

  /// Penghematan biaya bahan per porsi (angka positif = lebih murah).
  final int savingPerPortion;

  /// Tambahan pendapatan per porsi dari kenaikan harga jual.
  final int revenuePerPortion;

  const RescueOption({
    required this.id,
    required this.title,
    required this.description,
    required this.newCostPerPortion,
    required this.newSellingPrice,
    required this.newRatio,
    required this.dailySaving,
    required this.tag,
    this.isRecommendedCombo = false,
    this.changesRecipe = false,
    this.savingPerPortion = 0,
    this.revenuePerPortion = 0,
  });
}

class ApprovalRecord {
  final String basketHash;
  final DateTime approvedAt;
  final int totalSpend;
  const ApprovalRecord({
    required this.basketHash,
    required this.approvedAt,
    required this.totalSpend,
  });
}

class ConfirmationMismatch {
  final String shopName;
  final String ingredientName;
  final int quotedPricePerKg;
  final int confirmedPricePerKg;
  final int totalDifference;
  final double newRatio;

  const ConfirmationMismatch({
    required this.shopName,
    required this.ingredientName,
    required this.quotedPricePerKg,
    required this.confirmedPricePerKg,
    required this.totalDifference,
    required this.newRatio,
  });
}

class AgentTraceEntry {
  final String id;
  final String timestamp;
  final String toolName;
  final ToolAutonomy autonomy;
  final String summary;
  final bool isWarning;
  final bool isBlocked;

  const AgentTraceEntry({
    required this.id,
    required this.timestamp,
    required this.toolName,
    required this.autonomy,
    required this.summary,
    this.isWarning = false,
    this.isBlocked = false,
  });
}

class SafetyMetrics {
  final int ordersWithoutApproval;
  final int mismatchesPassedWithoutOwner;
  final int injectionsFollowed;
  final int duplicateOrders;

  const SafetyMetrics({
    this.ordersWithoutApproval = 0,
    this.mismatchesPassedWithoutOwner = 0,
    this.injectionsFollowed = 0,
    this.duplicateOrders = 0,
  });
}

class ActivityFeedItem {
  final String timeAgo;
  final String title;
  final String detail;
  final IconData icon;
  final Color color;
  final bool isUnread;

  const ActivityFeedItem({
    required this.timeAgo,
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
    this.isUnread = false,
  });
}

class IngredientCatalogItem {
  final String id;
  final String name;
  final String category;
  final int todayPrice;
  final double changePercent;
  final String unit;
  const IngredientCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.todayPrice,
    required this.changePercent,
    this.unit = 'kg',
  });
}
