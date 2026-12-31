import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:url_launcher/url_launcher.dart';
import '../../data/mock_store_simulator.dart';
import '../../data/telegram_channel_adapter.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class _StrategyLineItem {
  final String ingredientName;
  final double quantityKg;
  final String storeName;
  final int unitPrice;
  final int subtotal;
  final double shortKg;

  const _StrategyLineItem({
    required this.ingredientName,
    required this.quantityKg,
    required this.storeName,
    required this.unitPrice,
    required this.subtotal,
    this.shortKg = 0.0,
  });
}

class _BasketStrategy {
  final String id;
  final String title;
  final String subtitle;
  final List<String> storeNames;
  final String primaryPhoneWa;
  final bool isSplit;
  final int goodsTotal;
  final int shippingTotal;
  final int grandTotal;
  final String deliveryRangeLabel;
  final bool hasLateDelivery;
  final bool hasShortStock;
  final List<_StrategyLineItem> lines;
  final bool isCheapestComplete;
  final bool isMostPractical;
  final int deltaVsCheapest;

  const _BasketStrategy({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.storeNames,
    required this.primaryPhoneWa,
    required this.isSplit,
    required this.goodsTotal,
    required this.shippingTotal,
    required this.grandTotal,
    required this.deliveryRangeLabel,
    required this.hasLateDelivery,
    required this.hasShortStock,
    required this.lines,
    this.isCheapestComplete = false,
    this.isMostPractical = false,
    this.deltaVsCheapest = 0,
  });

  _BasketStrategy copyWith({
    bool? isCheapestComplete,
    bool? isMostPractical,
    int? deltaVsCheapest,
  }) {
    return _BasketStrategy(
      id: id,
      title: title,
      subtitle: subtitle,
      storeNames: storeNames,
      primaryPhoneWa: primaryPhoneWa,
      isSplit: isSplit,
      goodsTotal: goodsTotal,
      shippingTotal: shippingTotal,
      grandTotal: grandTotal,
      deliveryRangeLabel: deliveryRangeLabel,
      hasLateDelivery: hasLateDelivery,
      hasShortStock: hasShortStock,
      lines: lines,
      isCheapestComplete: isCheapestComplete ?? this.isCheapestComplete,
      isMostPractical: isMostPractical ?? this.isMostPractical,
      deltaVsCheapest: deltaVsCheapest ?? this.deltaVsCheapest,
    );
  }
}

class QuoteCompareScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onBack;
  final VoidCallback onOpenAgentWorkflow;

  const QuoteCompareScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenAgentWorkflow,
  });

  @override
  State<QuoteCompareScreen> createState() => _QuoteCompareScreenState();
}

class _QuoteCompareScreenState extends State<QuoteCompareScreen> {
  late String _selectedRecipeId;
  late int _portions;
  final Set<String> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    final recipes = widget.controller.recipes.isNotEmpty
        ? widget.controller.recipes
        : MockStoreSimulator.defaultRecipes;
    final activeMenu = widget.controller.activeRun?.menuName;
    _selectedRecipeId = recipes
            .where((r) =>
                activeMenu != null &&
                r.menuName.toLowerCase() == activeMenu.toLowerCase())
            .firstOrNull
            ?.id ??
        recipes.first.id;
    _portions = widget.controller.activeRun?.portions ?? 150;
  }

  List<_BasketStrategy> _buildStrategies(
    List<IngredientNeed> needs,
    List<StoreQuote> allQuotes,
  ) {
    final built = <_BasketStrategy>[];

    // 1. Optimal Split Basket
    final splitLines = <_StrategyLineItem>[];
    final splitShippingMap = <String, int>{};
    final splitHours = <double>[];
    var splitFirstPhone = '';
    var splitShort = false;
    var splitLate = false;

    for (final need in needs) {
      final candidates = allQuotes
          .where((q) => q.ingredientKey == need.key && q.availableKg > 0.0)
          .toList()
        ..sort((a, b) {
          final lateCmp = (a.isLate ? 1 : 0).compareTo(b.isLate ? 1 : 0);
          if (lateCmp != 0) return lateCmp;
          final priceCmp = a.unitPrice.compareTo(b.unitPrice);
          if (priceCmp != 0) return priceCmp;
          return a.shippingFee.compareTo(b.shippingFee);
        });

      var remaining = need.quantityKg;
      for (final q in candidates) {
        if (remaining <= 0.001) break;
        final take = math.min(remaining, q.availableKg);
        splitLines.add(
          _StrategyLineItem(
            ingredientName: need.name,
            quantityKg: take,
            storeName: q.store.name,
            unitPrice: q.unitPrice,
            subtotal: (take * q.unitPrice).round(),
          ),
        );
        splitShippingMap.putIfAbsent(q.store.name, () => q.shippingFee);
        splitHours.add(q.deliveryHour);
        if (splitFirstPhone.isEmpty) splitFirstPhone = q.store.phoneWa;
        if (q.isLate) splitLate = true;
        remaining -= take;
      }
      if (remaining > 0.01) splitShort = true;
    }

    final splitGoods = splitLines.fold<int>(0, (s, e) => s + e.subtotal);
    final splitShip = splitShippingMap.values.fold<int>(0, (s, e) => s + e);
    final splitStores = splitShippingMap.keys.toList();
    final minHr = splitHours.isEmpty ? 5.0 : splitHours.reduce(math.min);
    final maxHr = splitHours.isEmpty ? 5.0 : splitHours.reduce(math.max);
    final splitRange = minHr == maxHr
        ? formatHour(minHr)
        : '${formatHour(minHr)}–${formatHour(maxHr)}';

    built.add(
      _BasketStrategy(
        id: 'split_optimal',
        title: splitStores.length > 1
            ? 'Pecah ${splitStores.length} Toko'
            : 'Paket Terbaik (${splitStores.firstOrNull ?? ''})',
        subtitle: splitStores.join(' + '),
        storeNames: splitStores,
        primaryPhoneWa: splitFirstPhone,
        isSplit: splitStores.length > 1,
        goodsTotal: splitGoods,
        shippingTotal: splitShip,
        grandTotal: splitGoods + splitShip,
        deliveryRangeLabel: splitRange,
        hasLateDelivery: splitLate,
        hasShortStock: splitShort,
        lines: splitLines,
      ),
    );

    // 2. Single-store full baskets
    final seenStores = <String>{};
    final stores = <StoreProfile>[];
    for (final q in allQuotes) {
      if (seenStores.add(q.store.id)) stores.add(q.store);
    }

    for (final store in stores) {
      final storeQuotes =
          allQuotes.where((q) => q.store.id == store.id).toList();
      final coveredKeys = storeQuotes.map((q) => q.ingredientKey).toSet();
      if (needs.any((n) => !coveredKeys.contains(n.key))) continue;

      final sLines = <_StrategyLineItem>[];
      for (final need in needs) {
        final q =
            storeQuotes.where((e) => e.ingredientKey == need.key).firstOrNull;
        if (q == null) continue;
        final take = math.min(need.quantityKg, q.availableKg);
        final shortKg = math.max(0.0, need.quantityKg - q.availableKg);
        sLines.add(
          _StrategyLineItem(
            ingredientName: need.name,
            quantityKg: take,
            storeName: store.name,
            unitPrice: q.unitPrice,
            subtotal: (take * q.unitPrice).round(),
            shortKg: shortKg,
          ),
        );
      }
      final sGoods = sLines.fold<int>(0, (s, e) => s + e.subtotal);
      final sShip = store.defaultShippingFee;
      built.add(
        _BasketStrategy(
          id: 'single_${store.id}',
          title: '1 Toko: ${store.name}',
          subtitle: '1x pengiriman • 1x chat WhatsApp',
          storeNames: [store.name],
          primaryPhoneWa: store.phoneWa,
          isSplit: false,
          goodsTotal: sGoods,
          shippingTotal: sShip,
          grandTotal: sGoods + sShip,
          deliveryRangeLabel: formatHour(store.defaultDeliveryHour),
          hasLateDelivery: storeQuotes.any((q) => q.isLate),
          hasShortStock: sLines.any((l) => l.shortKg > 0.01),
          lines: sLines,
        ),
      );
    }

    final complete =
        built.where((s) => !s.hasShortStock && !s.hasLateDelivery).toList();
    final cheapestTotal = complete.isNotEmpty
        ? complete.map((e) => e.grandTotal).reduce(math.min)
        : (built.isNotEmpty
            ? built.map((e) => e.grandTotal).reduce(math.min)
            : 0);
    final singleComplete = complete.where((s) => !s.isSplit).toList()
      ..sort((a, b) => a.grandTotal.compareTo(b.grandTotal));
    final mostPracticalId = singleComplete.firstOrNull?.id;

    final result = built
        .map((s) => s.copyWith(
              isCheapestComplete:
                  !s.hasShortStock && !s.hasLateDelivery && s.grandTotal == cheapestTotal,
              isMostPractical: s.id == mostPracticalId,
              deltaVsCheapest: math.max(0, s.grandTotal - cheapestTotal),
            ))
        .toList()
      ..sort((a, b) {
        final sCmp =
            (a.hasShortStock ? 1 : 0).compareTo(b.hasShortStock ? 1 : 0);
        if (sCmp != 0) return sCmp;
        final lCmp =
            (a.hasLateDelivery ? 1 : 0).compareTo(b.hasLateDelivery ? 1 : 0);
        if (lCmp != 0) return lCmp;
        return a.grandTotal.compareTo(b.grandTotal);
      });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final recipes =
        c.recipes.isNotEmpty ? c.recipes : MockStoreSimulator.defaultRecipes;
    final activeRecipe =
        recipes.where((r) => r.id == _selectedRecipeId).firstOrNull ??
            recipes.first;
    final deadlineHour = c.profile.deliveryDeadlineHour;

    final needs = activeRecipe.ingredients
        .map((ing) => IngredientNeed(
              key: ing.key,
              name: ing.displayName,
              category: ing.category,
              quantityKg: (ing.gramsPerPortion * _portions) / 1000.0,
            ))
        .toList();

    final priceBands = MockStoreSimulator.referencePriceBands(
      c.selectedScenario,
      livePrices: c.liveMarketPrices,
    );
    final extraStores = c.subscribedStores
        .where(
          (s) => !MockStoreSimulator.stores.any((b) => b.id == s.id),
        )
        .toList();
    final allQuotes = MockStoreSimulator.generateQuotes(
      needs: needs,
      priceBands: priceBands,
      deadlineHour: deadlineHour,
      weights: c.profile.weights,
      scenario: c.selectedScenario,
      extraStores: extraStores,
      overrideStores: c.subscribedStores,
    ).where((q) => c.isSubscribedStore(q.store)).toList();

    final strategies = _buildStrategies(needs, allQuotes);
    final bestStrategy = strategies
            .where((s) => !s.hasShortStock && !s.hasLateDelivery)
            .firstOrNull ??
        strategies.firstOrNull;
    final bestSingle = strategies
        .where((s) => !s.isSplit && !s.hasShortStock && !s.hasLateDelivery)
        .firstOrNull;
    final splitSavings =
        (bestStrategy != null && bestSingle != null && bestStrategy.isSplit)
            ? math.max(0, bestSingle.grandTotal - bestStrategy.grandTotal)
            : 0;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              SubScreenTopBar(
                title: 'Bandingkan Paket Belanja',
                subtitle: '1 toko vs pecah toko untuk 1 keranjang menu',
                onBack: widget.onBack,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 6, 16, 98 + bottomPad),
                  children: [
                    // Recipe dropdown & portion stepper
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: cs.outline.withValues(alpha: 0.8)),
                      ),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: activeRecipe.id,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: tr('Pilih Menu'),
                              prefixIcon: Icon(Icons.restaurant_menu_rounded,
                                  color: cs.primary),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            items: recipes
                                .map((r) => DropdownMenuItem(
                                      value: r.id,
                                      child: Text(
                                        '${r.menuName} (${r.ingredients.length} bahan)',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedRecipeId = v);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Divider(
                              height: 1,
                              color: cs.outline.withValues(alpha: 0.45)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Jumlah Porsi',
                                      style: tt.labelMedium
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      '${needs.length} bahan • batas tiba ${formatHour(deadlineHour)}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => setState(() =>
                                        _portions = (_portions - 25).clamp(25, 1000)),
                                    icon: const Icon(Icons.remove_circle_outline_rounded),
                                  ),
                                  Text(
                                    '$_portions',
                                    style: tt.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => setState(() =>
                                        _portions = (_portions + 25).clamp(25, 1000)),
                                    icon: Icon(Icons.add_circle_rounded,
                                        color: cs.primary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Hero Savings Card
                    if (bestStrategy != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            colors: [
                              JinawiColors.emeraldDark,
                              JinawiColors.emeraldPrimary,
                              JinawiColors.emeraldSoft,
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.savings_rounded,
                                      color: Colors.white, size: 19),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    splitSavings > 0
                                        ? 'Pecah Toko Lebih Hemat'
                                        : 'Cukup Beli di 1 Toko',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              splitSavings > 0
                                  ? 'Hemat ${formatRupiah(splitSavings)}'
                                  : formatRupiah(bestStrategy.grandTotal),
                              style: tt.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              splitSavings > 0 && bestSingle != null
                                  ? 'Dibanding beli semua di ${bestSingle.storeNames.first} (${formatRupiah(bestSingle.grandTotal)}). Setara ±${formatRupiah(splitSavings * 30)}/bulan.'
                                  : 'Pilihan terbaik: ${bestStrategy.title} — sudah termasuk ongkir & tiba ${bestStrategy.deliveryRangeLabel}.',
                              style: tt.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pilihan Strategi (${strategies.length})',
                            style: tt.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Sudah termasuk ongkir',
                            textAlign: TextAlign.end,
                            style: tt.labelSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    ...List.generate(strategies.length, (i) {
                      final s = strategies[i];
                      final isExpanded = _expandedIds.contains(s.id);
                      final groupedByStore = <String, List<_StrategyLineItem>>{};
                      for (final l in s.lines) {
                        groupedByStore.putIfAbsent(l.storeName, () => []).add(l);
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            width: s.isCheapestComplete ? 1.6 : 1,
                            color: s.hasShortStock
                                ? cs.error.withValues(alpha: 0.55)
                                : s.isCheapestComplete
                                    ? cs.primary
                                    : cs.outline.withValues(alpha: 0.75),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: s.isCheapestComplete
                                      ? cs.primary
                                      : cs.surfaceContainerHighest,
                                  child: Text(
                                    '#${i + 1}',
                                    style: tt.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: s.isCheapestComplete
                                          ? Colors.white
                                          : cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            s.title,
                                            style: tt.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          if (s.isCheapestComplete)
                                            _Badge('Hemat', JinawiColors.emeraldPrimary),
                                          if (!s.isCheapestComplete &&
                                              s.isMostPractical)
                                            _Badge('Praktis', const Color(0xFF2E86AB)),
                                          if (s.hasShortStock)
                                            _Badge('Stok Kurang', cs.error),
                                        ],
                                      ),
                                      Text(s.subtitle, style: tt.bodySmall),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: s.hasShortStock
                                      ? null
                                      : () async {
                                          final summary = s.lines
                                              .map((l) =>
                                                  '${l.ingredientName} ${formatKg(l.quantityKg)}')
                                              .join(', ');
                                          final msg =
                                              'Halo, saya mau pesan kebutuhan $_portions ${activeRecipe.menuName}: $summary untuk besok pagi.';
                                          if (TelegramChannelAdapter
                                              .isConfigured()) {
                                            final messenger =
                                                ScaffoldMessenger.of(context);
                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Mengirim pertanyaan paket ke Telegram...',
                                                ),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                            final res =
                                                await TelegramChannelAdapter
                                                    .sendMessage(text: msg);
                                            final info = switch (res) {
                                              SentTelegram(:final note) => note,
                                              FallbackToSim(:final reason) =>
                                                reason,
                                            };
                                            messenger.showSnackBar(
                                              SnackBar(content: Text(info)),
                                            );
                                            return;
                                          }
                                          final uri = Uri.parse(
                                            'https://wa.me/${s.primaryPhoneWa}?text=${Uri.encodeComponent(msg)}',
                                          );
                                          launchUrl(
                                            uri,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        },
                                  icon: Icon(Icons.chat_rounded,
                                      color: cs.primary, size: 20),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest
                                    .withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('Total belanja',
                                                style: tt.labelMedium),
                                            if (s.deltaVsCheapest > 0 &&
                                                !s.hasShortStock)
                                              Text(
                                                '+${formatRupiah(s.deltaVsCheapest)} dari termurah',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: tt.labelSmall,
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        formatRupiah(s.grandTotal),
                                        style: tt.titleLarge?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Text(
                                          'Barang ${formatRupiah(s.goodsTotal)}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: tt.labelSmall,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        flex: 5,
                                        child: Text(
                                          s.shippingTotal == 0
                                              ? 'Gratis ongkir'
                                              : 'Ongkir +${formatRupiah(s.shippingTotal)} (${s.storeNames.length}x)',
                                          textAlign: TextAlign.end,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: tt.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: s.shippingTotal == 0
                                                ? cs.primary
                                                : const Color(0xFF2E86AB),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() {
                                if (!_expandedIds.add(s.id)) {
                                  _expandedIds.remove(s.id);
                                }
                              }),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${s.deliveryRangeLabel} • ${s.storeNames.length} toko',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.labelSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          isExpanded
                                              ? 'Tutup rincian'
                                              : 'Rincian (${s.lines.length})',
                                          style: tt.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: cs.primary,
                                          ),
                                        ),
                                        Icon(
                                          isExpanded
                                              ? Icons.expand_less_rounded
                                              : Icons.expand_more_rounded,
                                          color: cs.primary,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isExpanded)
                              ...groupedByStore.entries.map(
                                (entry) => Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: cs.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: cs.outline.withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: tt.labelMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      ...entry.value.map(
                                        (line) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 3,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${line.ingredientName} (${formatKg(line.quantityKg)})',
                                                  style: tt.bodySmall,
                                                ),
                                              ),
                                              Text(
                                                formatRupiah(line.subtotal),
                                                style: tt.labelMedium?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 14 + bottomPad),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outline.withValues(alpha: 0.55)),
                ),
              ),
              child: SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: widget.onOpenAgentWorkflow,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: const Text('Cek Margin & Setujui di Alur Agen'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color tint;

  const _Badge(this.label, this.tint);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: tint,
        ),
      ),
    );
  }
}

