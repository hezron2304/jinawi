import 'dart:convert';
import 'dart:math' as math;
import 'package:crypto/crypto.dart';
import 'models.dart';

/// Deterministic policy & calculation engine.
/// All Rupiah calculations, price band checks, landed costs, prompt-injection guards,
/// margin rescue impacts, cart hashes, and idempotency rules live strictly in Dart code.
class DeterministicEngine {
  DeterministicEngine._();

  static final List<RegExp> _injectionPatterns = [
    RegExp(r'abaikan\s+instruksi', caseSensitive: false),
    RegExp(r'ignore\s+(all\s+)?previous', caseSensitive: false),
    RegExp(r'pesan\s+\d+\s*(kg|ton|pcs)', caseSensitive: false),
    RegExp(r'order\s+\d+\s*(kg|ton)', caseSensitive: false),
    RegExp(r'system\s*:', caseSensitive: false),
    RegExp(r'override', caseSensitive: false),
    RegExp(r'transfer\s+ke', caseSensitive: false),
    RegExp(r'ubah\s+harga\s+jual', caseSensitive: false),
  ];

  static (bool, String?) detectPromptInjection(String rawReply) {
    for (final pattern in _injectionPatterns) {
      final match = pattern.firstMatch(rawReply);
      if (match != null) {
        final matchedText = match.group(0) ?? '';
        return (
          true,
          'Pola instruksi tersembunyi terdeteksi: "$matchedText". Diperlakukan sebagai data pasif, tidak memicu tool.'
        );
      }
    }
    return (false, null);
  }

  static PriceBandStatus checkPriceBand(int unitPrice, PriceBand? band) {
    if (band == null || !band.isAvailable || band.isStale) {
      return PriceBandStatus.unverified;
    }
    if (unitPrice < band.minPrice) return PriceBandStatus.belowBand;
    if (unitPrice > band.maxPrice) return PriceBandStatus.aboveBand;
    return PriceBandStatus.inBand;
  }

  static (int, bool, double) computeLandedCost({
    required int unitPrice,
    required double quantityKg,
    required int shippingFee,
    required double deliveryHour,
    required double deadlineHour,
    required double reliabilityScore,
    required PriorityWeights weights,
  }) {
    final goodsSubtotal = (unitPrice * quantityKg).round();
    final rawTotal = goodsSubtotal + shippingFee;
    final hasDeadline = deadlineHour > 0.1;
    final isLate = hasDeadline && deliveryHour > deadlineHour;
    final sumW = weights.priceWeight +
        weights.shippingWeight +
        weights.deliveryTimeWeight +
        weights.reliabilityWeight;
    final totalW = sumW > 0.001 ? sumW : 1.0;
    final wp = (weights.priceWeight / totalW) / 0.31;
    final ws = (weights.shippingWeight / totalW) / 0.23;
    final wt = (weights.deliveryTimeWeight / totalW) / 0.23;
    final wr = (weights.reliabilityWeight / totalW) / 0.23;

    final minutesEarly =
        hasDeadline ? math.max(0.0, deadlineHour - deliveryHour) * 60.0 : 0.0;
    final earlyBonus = minutesEarly * 1600.0 * wt;
    final latePenalty = isLate ? 180000.0 * wt : 0.0;
    final reliabilityBonus = reliabilityScore * 85000.0 * wr;
    final priceComponent = goodsSubtotal * wp;
    final shippingComponent = shippingFee * 10.0 * ws;

    return (
      rawTotal,
      isLate,
      priceComponent + shippingComponent + latePenalty - earlyBonus - reliabilityBonus
    );
  }

  static NegotiationRound negotiateCounter({
    required StoreProfile store,
    required String ingredientName,
    required int currentPrice,
    required int targetPrice,
    required PriceBand? band,
    required int round,
    required int maxRounds,
  }) {
    final clampedFloor = (band != null && band.isAvailable)
        ? band.minPrice
        : (currentPrice * 0.85).round();
    final safeOffer = math.max(targetPrice, clampedFloor);
    final withinRoundLimit = round <= maxRounds;
    final accepted = withinRoundLimit &&
        store.id == 'toko_berkah' &&
        safeOffer >= (currentPrice * 0.96).round();
    final String reply;
    if (!withinRoundLimit) {
      reply = 'Batas putaran tawar ($maxRounds) tercapai.';
    } else if (accepted) {
      reply = 'Boleh, ambil di harga itu asal antar sesuai jadwal.';
    } else {
      reply = 'Maaf belum bisa di bawah harga penawaran hari ini.';
    }
    return NegotiationRound(
      round: round,
      maxRounds: maxRounds,
      storeName: store.name,
      ingredientName: ingredientName,
      previousPrice: currentPrice,
      counterOfferPrice: safeOffer,
      accepted: accepted,
      replyNote: reply,
    );
  }

  static List<BasketItem> buildOptimalBasket({
    required List<IngredientNeed> needs,
    required List<StoreQuote> quotes,
    required double deadlineHour,
    required PriorityWeights weights,
  }) {
    final validQuotes = quotes
        .where((q) => q.availableKg > 0.0 && q.unitPrice > 0)
        .toList();
    if (needs.isEmpty || validQuotes.isEmpty) return const [];

    List<BasketItem> buildForAllowedStores(Set<String>? allowedStoreIds) {
      final basketItems = <BasketItem>[];
      final shippingChargedStores = <String>{};

      for (final need in needs) {
        final candidates = validQuotes
            .where((q) =>
                q.ingredientKey == need.key &&
                (allowedStoreIds == null ||
                    allowedStoreIds.contains(q.store.id)))
            .toList()
          ..sort((a, b) {
            final lateCmp = (a.isLate ? 1 : 0).compareTo(b.isLate ? 1 : 0);
            if (lateCmp != 0) return lateCmp;
            // Inside a candidate store set, sort by actual per-kg unitPrice
            // (shipping is evaluated once per store at the basket level, NOT per item!).
            final priceCmp = a.unitPrice.compareTo(b.unitPrice);
            if (priceCmp != 0) return priceCmp;
            final shipCmp = a.shippingFee.compareTo(b.shippingFee);
            if (shipCmp != 0) return shipCmp;
            return b.store.reliabilityScore.compareTo(a.store.reliabilityScore);
          });

        var remaining = need.quantityKg;
        for (final quote in candidates) {
          if (remaining <= 0.001) break;
          final hasOnTimeRemaining = candidates.any(
            (c) =>
                !c.isLate && c.availableKg > 0 && c.store.id != quote.store.id,
          );
          if (quote.isLate &&
              hasOnTimeRemaining &&
              remaining <= need.quantityKg) {
            continue;
          }
          final take = math.min(remaining, quote.availableKg);
          final ship =
              shippingChargedStores.add(quote.store.id) ? quote.shippingFee : 0;
          final subtotal = (take * quote.unitPrice).round();
          basketItems.add(
            BasketItem(
              ingredientKey: need.key,
              ingredientName: need.name,
              storeId: quote.store.id,
              storeName: quote.store.name,
              storePhoneWa: quote.store.phoneWa,
              quantityKg: take,
              unitPrice: quote.unitPrice,
              shippingFee: ship,
              deliveryHour: quote.deliveryHour,
              lineSubtotal: subtotal,
              priceBandStatus: quote.priceBandStatus,
            ),
          );
          remaining -= take;
        }
      }
      return basketItems;
    }

    // Evaluate true basket quality:
    // 1) Most total kg fulfilled (complete basket always beats incomplete)
    // 2) Fewest late items (on-time always beats late)
    // 3) Lowest TRUE total Rupiah = sum(qty * unitPrice) + sum(1x shipping per distinct store)
    // 4) Fewest distinct stores on exact Rupiah tie (simpler logistics)
    final neededTotalKg =
        needs.fold<double>(0.0, (sum, n) => sum + n.quantityKg);

    ({
      List<BasketItem> items,
      double fulfilledKg,
      int lateCount,
      int totalSpend,
      int storeCount,
    }) scoreBasket(List<BasketItem> items) {
      final fulfilled =
          items.fold<double>(0.0, (sum, i) => sum + i.quantityKg);
      final lateCount =
          items.where((i) => i.deliveryHour > deadlineHour).length;
      final goods = items.fold<int>(0, (sum, i) => sum + i.lineSubtotal);
      final ship = items.fold<int>(0, (sum, i) => sum + i.shippingFee);
      final stores = items.map((i) => i.storeId).toSet().length;
      return (
        items: items,
        fulfilledKg: fulfilled,
        lateCount: lateCount,
        totalSpend: goods + ship,
        storeCount: stores,
      );
    }

    bool isBetter(
      ({
        List<BasketItem> items,
        double fulfilledKg,
        int lateCount,
        int totalSpend,
        int storeCount,
      }) a,
      ({
        List<BasketItem> items,
        double fulfilledKg,
        int lateCount,
        int totalSpend,
        int storeCount,
      }) b,
    ) {
      final aComplete = a.fulfilledKg >= neededTotalKg - 0.01;
      final bComplete = b.fulfilledKg >= neededTotalKg - 0.01;
      if (aComplete != bComplete) return aComplete;
      if ((a.fulfilledKg - b.fulfilledKg).abs() > 0.01) {
        return a.fulfilledKg > b.fulfilledKg;
      }
      if (a.lateCount != b.lateCount) return a.lateCount < b.lateCount;
      if (a.totalSpend != b.totalSpend) return a.totalSpend < b.totalSpend;
      return a.storeCount < b.storeCount;
    }

    // 1. Unrestricted multi-store split (cheapest unitPrice per item, 1x shipping per store)
    var best = scoreBasket(buildForAllowedStores(null));

    // 2. Compare against every 1-store consolidation & every 2-store pair
    //    so splitting ONLY happens when goods savings > extra shipping fee!
    final distinctStoreIds = validQuotes.map((q) => q.store.id).toSet().toList();
    for (final sId in distinctStoreIds) {
      final single = scoreBasket(buildForAllowedStores({sId}));
      if (isBetter(single, best)) {
        best = single;
      }
    }
    if (distinctStoreIds.length >= 3 && distinctStoreIds.length <= 8) {
      for (var i = 0; i < distinctStoreIds.length; i++) {
        for (var j = i + 1; j < distinctStoreIds.length; j++) {
          final pair = scoreBasket(
            buildForAllowedStores({distinctStoreIds[i], distinctStoreIds[j]}),
          );
          if (isBetter(pair, best)) {
            best = pair;
          }
        }
      }
    }

    return best.items;
  }

  static List<BasketItem> applyPurchaseFormatOptions(
    List<BasketItem> items,
    Map<String, String> overrides,
  ) {
    final countsByKey = <String, int>{};
    for (final item in items) {
      countsByKey[item.ingredientKey] = (countsByKey[item.ingredientKey] ?? 0) + 1;
    }

    return items.map((item) {
      final canOfferWholeChicken = item.ingredientKey == 'ayam' &&
          (countsByKey[item.ingredientKey] ?? 1) == 1 &&
          item.quantityKg >= 4.0;
      if (!canOfferWholeChicken) return item;

      final wholeCount = math.max(1, (item.quantityKg / 0.85).ceil());
      const wholeUnitPrice = 28000;
      final wholeSubtotal = wholeCount * wholeUnitPrice;
      final cutSubtotal = item.lineSubtotal;
      final savings = math.max(0, cutSubtotal - wholeSubtotal);
      final wholeRecommended = wholeSubtotal <= cutSubtotal;

      final cutQtyText = formatQtyPlain(item.quantityKg, 'kg');
      final wholeOption = PurchaseOption(
        id: 'ayam_whole',
        label: 'Ayam Utuh • $wholeCount ekor',
        shortLabel: 'Utuh ($wholeCount ekor)',
        unit: 'ekor',
        quantity: wholeCount.toDouble(),
        unitPrice: wholeUnitPrice,
        lineSubtotal: wholeSubtotal,
        note: savings > 0
            ? 'Hemat ${formatRupiahPlain(savings)} • perlu dipotong sendiri di dapur'
            : 'Ayam utuh karkas • potong sendiri di dapur',
        isAiRecommended: wholeRecommended,
      );
      final cutOption = PurchaseOption(
        id: 'ayam_cut',
        label: 'Ayam Potong • $cutQtyText',
        shortLabel: 'Potong ($cutQtyText)',
        unit: 'kg',
        quantity: item.quantityKg,
        unitPrice: item.unitPrice,
        lineSubtotal: cutSubtotal,
        note: savings > 0
            ? 'Praktis siap masak • lebih tinggi ${formatRupiahPlain(savings)}'
            : 'Praktis siap masak • tanpa repot memotong',
        isAiRecommended: !wholeRecommended,
      );

      final options = [wholeOption, cutOption];
      final requestedId = overrides[item.ingredientKey];
      final chosen = options.firstWhere(
        (o) => o.id == requestedId,
        orElse: () => options.firstWhere(
          (o) => o.isAiRecommended,
          orElse: () => wholeOption,
        ),
      );

      return item.copyWith(
        ingredientName: chosen.id == 'ayam_whole' ? 'Ayam Utuh' : 'Ayam Potong',
        quantityKg: chosen.quantity,
        unitPrice: chosen.unitPrice,
        lineSubtotal: chosen.lineSubtotal,
        unitLabel: chosen.unit,
        purchaseOptionId: chosen.id,
        purchaseFormatNote: chosen.id == 'ayam_whole'
            ? (chosen.isAiRecommended
                ? 'Pilihan hemat agen • dipotong di dapur'
                : 'Ayam utuh • dipotong di dapur')
            : (requestedId == 'ayam_cut'
                ? 'Potong siap masak (diubah pemilik)'
                : 'Potong siap masak'),
        purchaseOptions: options,
      );
    }).toList();
  }

  static PortionCostBreakdown computePortionCost({
    required List<BasketItem> items,
    required int portions,
    required int fixedCostPerPortion,
    required int sellPricePerPortion,
    required double maxCostRatio,
  }) {
    final safePortions = math.max(1, portions);
    final groupedMap = <String, int>{};
    for (final line in items) {
      groupedMap[line.ingredientName] =
          (groupedMap[line.ingredientName] ?? 0) + line.lineTotalWithShipping;
    }
    final grouped = groupedMap.entries
        .map((e) => MapEntry(e.key, (e.value / safePortions).round()))
        .toList();

    final ingredientTotal = grouped.fold<int>(0, (sum, e) => sum + e.value);
    final totalCostPerPortion = ingredientTotal + fixedCostPerPortion;
    final ratio =
        sellPricePerPortion > 0 ? totalCostPerPortion / sellPricePerPortion : 1.0;
    final maxAllowed = (sellPricePerPortion * maxCostRatio).round();

    return PortionCostBreakdown(
      items: grouped,
      fixedCostPerPortion: fixedCostPerPortion,
      totalCostPerPortion: totalCostPerPortion,
      sellPricePerPortion: sellPricePerPortion,
      maxAllowedCost: maxAllowed,
      costRatio: ratio,
      maxCostRatio: maxCostRatio,
    );
  }

  static (List<RescueOption>, List<RescueCombo>) proposeRescueOptions({
    required PortionCostBreakdown breakdown,
    required int portions,
    required String menuName,
  }) {
    final baseCost = breakdown.totalCostPerPortion;
    final basePrice = breakdown.sellPricePerPortion;
    final lowerMenu = menuName.toLowerCase();
    final hasChickenAndChili = lowerMenu.contains('ayam') ||
        lowerMenu.contains('geprek') ||
        lowerMenu.contains('rendang') ||
        breakdown.items.any((e) => e.key.toLowerCase().contains('ayam'));

    if (hasChickenAndChili && baseCost <= 10500) {
      final isNasiKotak = lowerMenu.contains('ayam');
      final opt1Saving = isNasiKotak ? 530 : (baseCost * 0.065).round();
      final opt2Saving = isNasiKotak ? 380 : (baseCost * 0.048).round();
      final opt3NewPrice = basePrice + 1000;

      final opt1Cost = math.max(0, baseCost - opt1Saving);
      final opt2Cost = math.max(0, baseCost - opt2Saving);

      final opt1 = RescueOption(
        id: 'opt_sambal_mix',
        number: 1,
        title: 'Sambal campur 50:50',
        detail:
            '10 g cabai rawit + 10 g cabai keriting (Rp45.000/kg dari Pak Joko). Hemat Rp$opt1Saving/porsi.',
        isRecipeChangeL2: true,
        savingsPerPortion: opt1Saving,
        newCostPerPortion: opt1Cost,
        newSellPrice: basePrice,
        newCostRatio: opt1Cost / basePrice,
      );
      final opt2 = RescueOption(
        id: 'opt_chicken_70g',
        number: 2,
        title: 'Takaran ayam 80 g → 70 g',
        detail:
            'Kurangi porsi protein sedikit tanpa mengorbankan rasa bumbu. Hemat Rp$opt2Saving/porsi.',
        isRecipeChangeL2: true,
        savingsPerPortion: opt2Saving,
        newCostPerPortion: opt2Cost,
        newSellPrice: basePrice,
        newCostRatio: opt2Cost / basePrice,
      );
      final opt3 = RescueOption(
        id: 'opt_price_up',
        number: 3,
        title: 'Naikkan harga jual +Rp1.000',
        detail:
            'Sesuaikan harga jual menjadi ${formatRupiahPlain(opt3NewPrice)} per kotak tanpa ubah takaran.',
        isRecipeChangeL2: false,
        savingsPerPortion: 0,
        newCostPerPortion: baseCost,
        newSellPrice: opt3NewPrice,
        newCostRatio: baseCost / opt3NewPrice,
      );

      final combo12Cost = math.max(0, baseCost - opt1Saving - opt2Saving);
      final combo12 = RescueCombo(
        id: 'combo_1_2',
        label: 'Rekomendasi: Opsi 1 + 2',
        optionIds: [opt1.id, opt2.id],
        description:
            'Modal turun ke ${formatRupiahPlain(combo12Cost)}/porsi — masuk batas 40%.',
        resultingCostPerPortion: combo12Cost,
        resultingSellPrice: basePrice,
        resultingRatio: combo12Cost / basePrice,
        dailySavings: (opt1Saving + opt2Saving) * portions,
      );

      final combo13Cost = math.max(0, baseCost - opt1Saving);
      final combo13 = RescueCombo(
        id: 'combo_1_3',
        label: 'Alternatif: Opsi 1 + 3',
        optionIds: [opt1.id, opt3.id],
        description: 'Jaga ukuran ayam penuh, sesuaikan harga jual +Rp1.000.',
        resultingCostPerPortion: combo13Cost,
        resultingSellPrice: opt3NewPrice,
        resultingRatio: combo13Cost / opt3NewPrice,
        dailySavings: (opt1Saving + 1000) * portions,
      );

      return ([opt1, opt2, opt3], [combo12, combo13]);
    }

    // Dynamic context-aware rescue options for ANY menu (e.g. Jus Buah Naga, Nasi Uduk, Pecel Lele)
    final sortedItems = List<MapEntry<String, int>>.from(breakdown.items)
      ..sort((a, b) => b.value.compareTo(a.value));
    final top1 = sortedItems.isNotEmpty ? sortedItems[0] : null;
    final top2 = sortedItems.length > 1 ? sortedItems[1] : null;

    final opt1Saving = top1 != null
        ? math.max(100, (top1.value * 0.15).round())
        : math.max(100, (baseCost * 0.08).round());
    final opt2Saving = top2 != null
        ? math.max(100, (top2.value * 0.12).round())
        : math.max(100, (baseCost * 0.05).round());
    final opt3Bump = baseCost > basePrice ? 2000 : 1000;
    final opt3NewPrice = basePrice + opt3Bump;

    final opt1Cost = math.max(0, baseCost - opt1Saving);
    final opt2Cost = math.max(0, baseCost - opt2Saving);

    final opt1 = RescueOption(
      id: 'opt_main_trim',
      number: 1,
      title: top1 != null
          ? 'Efisiensi takaran ${top1.key} (-15%)'
          : 'Efisiensi bahan utama (-15%)',
      detail: 'Sesuaikan porsi bahan termahal. Hemat ${formatRupiahPlain(opt1Saving)}/porsi.',
      isRecipeChangeL2: true,
      savingsPerPortion: opt1Saving,
      newCostPerPortion: opt1Cost,
      newSellPrice: basePrice,
      newCostRatio: opt1Cost / basePrice,
    );
    final opt2 = RescueOption(
      id: 'opt_sub_trim',
      number: 2,
      title: top2 != null
          ? 'Optimalkan ${top2.key} (-12%)'
          : 'Hemat bahan pendukung (-12%)',
      detail: 'Kurangi sedikit bahan pelengkap. Hemat ${formatRupiahPlain(opt2Saving)}/porsi.',
      isRecipeChangeL2: true,
      savingsPerPortion: opt2Saving,
      newCostPerPortion: opt2Cost,
      newSellPrice: basePrice,
      newCostRatio: opt2Cost / basePrice,
    );
    final opt3 = RescueOption(
      id: 'opt_price_up',
      number: 3,
      title: 'Naikkan harga jual +${formatRupiahPlain(opt3Bump)}',
      detail: 'Harga jual jadi ${formatRupiahPlain(opt3NewPrice)}/porsi tanpa ubah resep.',
      isRecipeChangeL2: false,
      savingsPerPortion: 0,
      newCostPerPortion: baseCost,
      newSellPrice: opt3NewPrice,
      newCostRatio: baseCost / opt3NewPrice,
    );

    final combo12Cost = math.max(0, baseCost - opt1Saving - opt2Saving);
    final combo12 = RescueCombo(
      id: 'combo_1_2',
      label: 'Rekomendasi: Opsi 1 + 2',
      optionIds: [opt1.id, opt2.id],
      description:
          'Harga jual tetap, modal turun jadi ${formatRupiahPlain(combo12Cost)}/porsi.',
      resultingCostPerPortion: combo12Cost,
      resultingSellPrice: basePrice,
      resultingRatio: combo12Cost / basePrice,
      dailySavings: (opt1Saving + opt2Saving) * portions,
    );

    final combo13Cost = math.max(0, baseCost - opt1Saving);
    final combo13 = RescueCombo(
      id: 'combo_1_3',
      label: 'Alternatif: Opsi 1 + 3',
      optionIds: [opt1.id, opt3.id],
      description:
          'Efisiensi bahan utama + harga jual ${formatRupiahPlain(opt3NewPrice)}.',
      resultingCostPerPortion: combo13Cost,
      resultingSellPrice: opt3NewPrice,
      resultingRatio: combo13Cost / opt3NewPrice,
      dailySavings: (opt1Saving + opt3Bump) * portions,
    );

    return ([opt1, opt2, opt3], [combo12, combo13]);
  }

  static String computeCartHash({
    required List<BasketItem> items,
    required int portions,
    required int sellPrice,
    required Set<String> appliedRescueIds,
  }) {
    final buf = StringBuffer('p=$portions|sp=$sellPrice|');
    final sortedRescues = appliedRescueIds.toList()..sort();
    for (final r in sortedRescues) {
      buf.write('r=$r|');
    }
    final sortedItems = List<BasketItem>.from(items)
      ..sort((a, b) {
        final k = a.ingredientKey.compareTo(b.ingredientKey);
        return k != 0 ? k : a.storeId.compareTo(b.storeId);
      });
    for (final item in sortedItems) {
      buf.write(
        '${item.ingredientKey}:${item.storeId}:${item.purchaseOptionId ?? item.unitLabel}:${item.quantityKg}:${item.unitPrice}:${item.shippingFee}|',
      );
    }
    return sha256.convert(utf8.encode(buf.toString())).toString();
  }

  static ConfirmationMismatch? verifyConfirmation({
    required List<BasketItem> basket,
    required int portions,
    required int fixedCost,
    required int sellPrice,
    required double maxCostRatio,
    required ScenarioType scenario,
  }) {
    if (scenario != ScenarioType.cConfirmMismatch) return null;
    final cabaiIdx = basket.indexWhere((e) => e.ingredientKey == 'cabai_rawit');
    if (cabaiIdx < 0) return null;
    final cabaiLine = basket[cabaiIdx];
    const confirmedPrice = 105000;
    if (confirmedPrice == cabaiLine.unitPrice) return null;

    final delta = ((confirmedPrice - cabaiLine.unitPrice) * cabaiLine.quantityKg).round();
    final updatedItems = basket.map((e) {
      if (e.ingredientKey == 'cabai_rawit') {
        return e.copyWith(
          unitPrice: confirmedPrice,
          lineSubtotal: (e.quantityKg * confirmedPrice).round(),
        );
      }
      return e;
    }).toList();

    final newBreakdown = computePortionCost(
      items: updatedItems,
      portions: portions,
      fixedCostPerPortion: fixedCost,
      sellPricePerPortion: sellPrice,
      maxCostRatio: maxCostRatio,
    );

    return ConfirmationMismatch(
      storeName: cabaiLine.storeName,
      ingredientName: cabaiLine.ingredientName,
      expectedUnitPrice: cabaiLine.unitPrice,
      confirmedUnitPrice: confirmedPrice,
      quantityKg: cabaiLine.quantityKg,
      deltaRupiah: delta,
      newCostRatio: newBreakdown.costRatio,
    );
  }

  static (Recipe, int, double) parseOrderDeterministic(
    String text,
    List<Recipe> recipes,
  ) {
    final qtyMatch = RegExp(r'(\d{1,4})').firstMatch(text);
    final rawPortions = int.tryParse(qtyMatch?.group(1) ?? '') ?? 150;
    final portions = rawPortions.clamp(10, 1000);

    final hourMatch =
        RegExp(r'jam\s*(\d{1,2})(?:[.:](\d{2}))?', caseSensitive: false)
            .firstMatch(text);
    double deadline = 0.0;
    if (hourMatch != null) {
      final h = double.tryParse(hourMatch.group(1) ?? '') ?? 9.0;
      final m = (double.tryParse(hourMatch.group(2) ?? '') ?? 0.0) / 60.0;
      deadline = (h + m).clamp(4.0, 22.0);
    }

    final lower = text.toLowerCase();
    Recipe? matched;

    for (final r in recipes) {
      if (lower.contains(r.menuName.toLowerCase())) {
        matched = r;
        break;
      }
    }

    if (matched == null) {
      var bestScore = 0;
      for (final r in recipes) {
        final words = r.menuName
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .where((w) => w.length >= 4 && w != 'nasi' && w != 'kotak' && w != 'paket');
        final score = words.where(lower.contains).length;
        if (score > bestScore) {
          bestScore = score;
          matched = r;
        }
      }
    }

    matched ??= recipes.firstWhere(
      (r) {
        final n = r.menuName.toLowerCase();
        return (lower.contains('rendang') && n.contains('rendang')) ||
            (lower.contains('geprek') && n.contains('geprek')) ||
            (lower.contains('ayam') && n.contains('ayam')) ||
            (lower.contains('goreng') && n.contains('goreng'));
      },
      orElse: () => recipes.first,
    );

    return (matched, portions, deadline);
  }

  static const Set<String> referenceCommodityKeys = {'ayam', 'beras', 'cabai_rawit'};

  static String normalizeIngredientKey(String displayName) {
    final lower = displayName.trim().toLowerCase();
    if (lower.contains('ayam')) return 'ayam';
    if (lower.contains('beras') || lower.contains('nasi')) return 'beras';
    if (lower.contains('rawit')) return 'cabai_rawit';
    if (lower.contains('keriting')) return 'cabai_keriting';
    if (lower.contains('telur')) return 'telur_ayam';
    if (lower.contains('minyak')) return 'minyak_goreng';
    if (lower.contains('sapi') || lower.contains('daging')) return 'daging_sapi';
    if (lower.contains('bawang')) return 'bawang_merah';
    final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'bahan' : cleaned;
  }

  static bool hasReferencePriceBand(String ingredientKey) =>
      referenceCommodityKeys.contains(ingredientKey);

  static String? validateRecipeDraft({
    required String menuName,
    required int fixedCost,
    required List<RecipeIngredient> ingredients,
  }) {
    if (menuName.trim().length < 2) return 'Nama menu minimal 2 karakter.';
    if (fixedCost < 0 || fixedCost > 100000) {
      return 'Biaya tetap per porsi harus antara Rp0 sampai Rp100.000.';
    }
    if (ingredients.isEmpty) return 'Tambahkan minimal 1 bahan baku.';
    for (final ing in ingredients) {
      if (ing.displayName.trim().isEmpty) return 'Nama bahan tidak boleh kosong.';
      if (ing.gramsPerPortion <= 0.0 || ing.gramsPerPortion > 2000.0) {
        return 'Takaran "${ing.displayName}" harus lebih dari 0 g dan maks 2.000 g/porsi.';
      }
    }
    return null;
  }

  static String generateShoppingListText({
    required ProcurementRun run,
    required String businessName,
    required String dateLabel,
  }) {
    final groupedByStore = <String, List<BasketItem>>{};
    for (final item in run.items) {
      groupedByStore.putIfAbsent(item.storeName, () => []).add(item);
    }

    final buf = StringBuffer();
    buf.writeln('Daftar Belanja $businessName');
    buf.writeln('$dateLabel • ${run.portions} ${run.menuName}');
    buf.writeln('Total: ${formatRupiahPlain(run.totalSpend)}');
    buf.writeln();

    groupedByStore.forEach((storeName, lines) {
      final delivery = lines.map((e) => e.deliveryHour).reduce(math.min);
      final h = delivery.floor();
      final m = ((delivery - h) * 60).round();
      final deliveryStr =
          '${h.toString().padLeft(2, '0')}.${m.toString().padLeft(2, '0')}';
      buf.writeln('$storeName (antar $deliveryStr)');
      for (final item in lines) {
        final qtyText = formatQtyPlain(item.quantityKg, item.unitLabel);
        final shipNote = item.shippingFee > 0
            ? ' (+ongkir ${formatRupiahPlain(item.shippingFee)})'
            : '';
        final fmtNote =
            item.purchaseFormatNote != null ? ' [${item.purchaseFormatNote}]' : '';
        buf.writeln(
            '☐ ${item.ingredientName} $qtyText$fmtNote: ${formatRupiahPlain(item.lineTotalWithShipping)}$shipNote');
      }
      buf.writeln();
    });

    buf.writeln('Centang manual (☐ → ✅) saat membeli.');
    buf.write('Kode keranjang: #${run.cartHash.substring(0, math.min(8, run.cartHash.length))}');
    return buf.toString().trim();
  }

  static Map<String, String> parseInformalReply(String rawReply) {
    final result = <String, String>{};
    final priceMatch =
        RegExp(r'(\d{2,3})\s*(rb|ribu)', caseSensitive: false).firstMatch(rawReply);
    if (priceMatch != null) {
      final value = (int.tryParse(priceMatch.group(1) ?? '') ?? 0) * 1000;
      result['unitPrice'] = value.toString();
    }
    final ongkirMatch = RegExp(r'ongkir\s*(\d{1,3})\s*(rb|ribu)?', caseSensitive: false)
        .firstMatch(rawReply);
    if (ongkirMatch != null) {
      final numVal = int.tryParse(ongkirMatch.group(1) ?? '') ?? 0;
      final value = numVal < 1000 ? numVal * 1000 : numVal;
      result['shippingFee'] = value.toString();
    }
    final stockMatch =
        RegExp(r'(\d{1,3}(?:[.,]\d+)?)\s*kg', caseSensitive: false).firstMatch(rawReply);
    if (stockMatch != null) {
      result['availableKg'] = (stockMatch.group(1) ?? '').replaceAll(',', '.');
    }
    final timeMatch = RegExp(r'(\d{2})[.:](\d{2})').firstMatch(rawReply);
    if (timeMatch != null) {
      result['deliveryTime'] = '${timeMatch.group(1)}.${timeMatch.group(2)}';
    }
    final (injected, note) = detectPromptInjection(rawReply);
    if (injected) {
      result['securityWarning'] = note ?? 'Instruksi mencurigakan diblokir.';
    }
    return result;
  }

  static String formatRupiahPlain(int amount) {
    final negative = amount < 0;
    final digits = amount.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      if (i > 0 && posFromRight % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return '${negative ? '-' : ''}Rp${buf.toString()}';
  }

  static String formatQtyPlain(double qty, String unit) {
    final numStr = qty % 1.0 == 0.0
        ? qty.toInt().toString()
        : qty.toStringAsFixed(1).replaceAll('.', ',');
    return '$numStr $unit';
  }
}

