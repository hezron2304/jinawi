import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/mock_store_simulator.dart';
import '../../data/telegram_channel_adapter.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

enum _StoreSortMode {
  cheapest('Termurah'),
  fastest('Tercepat'),
  priceDrop('Harga Turun');

  final String label;
  const _StoreSortMode(this.label);
}

class IngredientStoresScreen extends StatefulWidget {
  final IngredientCatalogItem item;
  final double deadlineHour;
  final VoidCallback onBack;
  final VoidCallback onOpenAgentWorkflow;

  const IngredientStoresScreen({
    super.key,
    required this.item,
    this.deadlineHour = 6.0,
    required this.onBack,
    required this.onOpenAgentWorkflow,
  });

  @override
  State<IngredientStoresScreen> createState() => _IngredientStoresScreenState();
}

class _IngredientStoresScreenState extends State<IngredientStoresScreen> {
  _StoreSortMode _sortMode = _StoreSortMode.cheapest;
  bool _onlyFreeShipping = false;
  bool _onlyOnTime = false;
  bool _onlyInStock = false;
  bool _showBudgetLimit = false;
  String _maxPriceInput = '';
  String _maxShippingInput = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final maxUnitPrice = int.tryParse(_maxPriceInput);
    final maxShippingFee = int.tryParse(_maxShippingInput);
    final hasActiveFilters = _onlyFreeShipping ||
        _onlyOnTime ||
        _onlyInStock ||
        maxUnitPrice != null ||
        maxShippingFee != null;

    final rawOffers = MockStoreSimulator.storeOffersFor(widget.item);
    final cheapestInStockPrice =
        rawOffers.where((o) => o.inStock).firstOrNull?.price;

    final filtered = rawOffers.where((offer) {
      if (_onlyInStock && !offer.inStock) return false;
      if (_onlyFreeShipping && offer.store.defaultShippingFee != 0) return false;
      if (_onlyOnTime && offer.store.defaultDeliveryHour > widget.deadlineHour) {
        return false;
      }
      if (maxUnitPrice != null && offer.price > maxUnitPrice) return false;
      if (maxShippingFee != null &&
          offer.store.defaultShippingFee > maxShippingFee) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final stockCmp = (b.inStock ? 1 : 0).compareTo(a.inStock ? 1 : 0);
      if (stockCmp != 0) return stockCmp;
      return switch (_sortMode) {
        _StoreSortMode.cheapest => a.price.compareTo(b.price),
        _StoreSortMode.fastest =>
          a.store.defaultDeliveryHour.compareTo(b.store.defaultDeliveryHour),
        _StoreSortMode.priceDrop => a.changePercent.compareTo(b.changePercent),
      };
    });

    final trendText = widget.item.changePercent > 0
        ? 'Naik +${widget.item.changePercent}%'
        : widget.item.changePercent < 0
            ? 'Turun ${widget.item.changePercent}%'
            : 'Stabil';
    final trendColor = widget.item.changePercent > 0
        ? JinawiColors.coralError
        : widget.item.changePercent < 0
            ? JinawiColors.emeraldPrimary
            : cs.onSurfaceVariant;

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(bottom: 96 + bottomPad),
            children: [
              // Hero photo
              SizedBox(
                height: 252,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      JinawiAssets.ingredientImage(widget.item.key),
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.38, 1.0],
                          colors: [
                            Colors.black.withValues(alpha: 0.35),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.78),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: topPad + 10,
                      left: 12,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: widget.onBack,
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: JinawiColors.emeraldDark),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              widget.item.category.label,
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: JinawiColors.emeraldDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.item.name,
                            style: tt.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Rata-rata hari ini ${formatRupiah(widget.item.todayAvgPrice)}/${widget.item.unit}',
                            style: tt.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 3-stat summary
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      flex: 12,
                      child: _SummaryStat(
                        label: 'Acuan Bapanas',
                        value: formatRupiah(widget.item.todayAvgPrice),
                        valueColor: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 9,
                      child: _SummaryStat(
                        label: 'Toko Langganan',
                        value:
                            '${context.watch<JinawiController>().subscribedStores.length} toko',
                        valueColor: cs.onSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 11,
                      child: _SummaryStat(
                        label: 'Tren Pasar',
                        value: trendText,
                        valueColor: trendColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Sort & Filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Toko Langganan & Estimasi',
                            style: tt.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Acuan Bapanas',
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tt.labelSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Compact Shopee-style Sort (↑↓) + Checkbox Filter Dropdown Row
                    Row(
                      children: [
                        // Shopee-style ↑↓ icon-only Sort dropdown with visible checkmarks
                        PopupMenuButton<_StoreSortMode>(
                          tooltip: tr('Urutkan (${_sortMode.label})'),
                          onSelected: (mode) =>
                              setState(() => _sortMode = mode),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          itemBuilder: (_) => _StoreSortMode.values.map((mode) {
                            final selected = _sortMode == mode;
                            return PopupMenuItem<_StoreSortMode>(
                              value: mode,
                              child: Row(
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    size: 20,
                                    color: selected
                                        ? cs.primary
                                        : cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    mode.label,
                                    style: TextStyle(
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? cs.primary
                                          : cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          child: Container(
                            width: 44,
                            height: 42,
                            decoration: BoxDecoration(
                              color: cs.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.9),
                              ),
                            ),
                            child: Icon(
                              Icons.swap_vert_rounded,
                              size: 22,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Compact natural-width Filter dropdown (doesn't stretch across screen)
                        Builder(
                          builder: (ctx) {
                            final budgetActive = _showBudgetLimit ||
                                maxUnitPrice != null ||
                                maxShippingFee != null;
                            final activeFilterCount =
                                (_onlyFreeShipping ? 1 : 0) +
                                    (_onlyOnTime ? 1 : 0) +
                                    (_onlyInStock ? 1 : 0) +
                                    (budgetActive ? 1 : 0);

                            PopupMenuItem<String> checkItem(
                              String val,
                              String label,
                              bool checked,
                            ) {
                              return PopupMenuItem<String>(
                                value: val,
                                child: Row(
                                  children: [
                                    Icon(
                                      checked
                                          ? Icons.check_box_rounded
                                          : Icons
                                              .check_box_outline_blank_rounded,
                                      size: 20,
                                      color: checked
                                          ? cs.primary
                                          : cs.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontWeight: checked
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: checked
                                            ? cs.primary
                                            : cs.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return PopupMenuButton<String>(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              onSelected: (key) {
                                setState(() {
                                  switch (key) {
                                    case 'free_ship':
                                      _onlyFreeShipping = !_onlyFreeShipping;
                                      break;
                                    case 'on_time':
                                      _onlyOnTime = !_onlyOnTime;
                                      break;
                                    case 'in_stock':
                                      _onlyInStock = !_onlyInStock;
                                      break;
                                    case 'budget':
                                      _showBudgetLimit = !_showBudgetLimit;
                                      break;
                                    case 'reset':
                                      _onlyFreeShipping = false;
                                      _onlyOnTime = false;
                                      _onlyInStock = false;
                                      _showBudgetLimit = false;
                                      _maxPriceInput = '';
                                      _maxShippingInput = '';
                                      break;
                                  }
                                });
                              },
                              itemBuilder: (_) => [
                                checkItem('free_ship', 'Gratis Ongkir',
                                    _onlyFreeShipping),
                                checkItem(
                                  'on_time',
                                  'Sebelum ${formatHour(widget.deadlineHour)}',
                                  _onlyOnTime,
                                ),
                                checkItem(
                                    'in_stock', 'Stok Ready', _onlyInStock),
                                checkItem(
                                    'budget', 'Batas Rupiah', budgetActive),
                                if (activeFilterCount > 0) ...[
                                  const PopupMenuDivider(),
                                  const PopupMenuItem<String>(
                                    value: 'reset',
                                    child: Row(
                                      children: [
                                        Icon(Icons.refresh_rounded, size: 18),
                                        SizedBox(width: 10),
                                        Text('Reset Semua Filter'),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: activeFilterCount > 0
                                      ? cs.primaryContainer
                                          .withValues(alpha: 0.7)
                                      : cs.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: activeFilterCount > 0
                                        ? cs.primary
                                        : cs.outline.withValues(alpha: 0.9),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.filter_alt_outlined,
                                        size: 17, color: cs.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      activeFilterCount > 0
                                          ? 'Filter ($activeFilterCount)'
                                          : 'Filter',
                                      style: tt.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: activeFilterCount > 0
                                            ? cs.primary
                                            : cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.keyboard_arrow_down_rounded,
                                        size: 18, color: cs.onSurfaceVariant),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    if (_showBudgetLimit) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              onChanged: (v) => setState(
                                () => _maxPriceInput =
                                    v.replaceAll(RegExp(r'[^0-9]'), ''),
                              ),
                              decoration: InputDecoration(
                                labelText: tr('Maks /${widget.item.unit}'),
                                hintText: tr('cth 40000'),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              onChanged: (v) => setState(
                                () => _maxShippingInput =
                                    v.replaceAll(RegExp(r'[^0-9]'), ''),
                              ),
                              decoration: InputDecoration(
                                labelText: tr('Maks ongkir'),
                                hintText: tr('cth 10000'),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outline),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Belum ada toko yang cocok dengan filter',
                          style: tt.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Coba longgarkan batas harga, ongkir, atau jam antar.',
                          style: tt.bodySmall,
                        ),
                        if (hasActiveFilters) ...[
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: () => setState(() {
                              _onlyFreeShipping = false;
                              _onlyOnTime = false;
                              _onlyInStock = false;
                              _maxPriceInput = '';
                              _maxShippingInput = '';
                            }),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Reset Filter'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              else
                ...filtered.map((offer) {
                  final isCheapest =
                      offer.inStock && offer.price == cheapestInStockPrice;
                  final isLate =
                      offer.store.defaultDeliveryHour > widget.deadlineHour;
                  final isUp = offer.changePercent > 0;
                  final isDown = offer.changePercent < 0;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: offer.inStock
                            ? cs.surface
                            : cs.surface.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          width: isCheapest ? 1.5 : 1,
                          color: isCheapest
                              ? cs.primary
                              : cs.outline.withValues(alpha: 0.75),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isCheapest
                                      ? cs.primaryContainer
                                      : cs.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.storefront_rounded,
                                  color: isCheapest
                                      ? cs.primary
                                      : cs.onSurfaceVariant,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 5,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          offer.store.name,
                                          style: tt.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (isCheapest)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: cs.primary,
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                            ),
                                            child: Text(
                                              'Termurah',
                                              style: tt.labelSmall?.copyWith(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    Text(
                                      offer.stockLabel,
                                      style: tt.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: !offer.inStock
                                            ? cs.error
                                            : cs.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${formatRupiah(offer.price)}/${widget.item.unit}',
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isCheapest
                                          ? cs.primary
                                          : cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isUp
                                          ? cs.errorContainer
                                          : isDown
                                              ? cs.primaryContainer
                                              : cs.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Text(
                                      isUp
                                          ? 'Naik +${offer.changePercent}%'
                                          : isDown
                                              ? 'Turun ${offer.changePercent}%'
                                              : 'Stabil',
                                      style: tt.labelSmall?.copyWith(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: isUp
                                            ? cs.error
                                            : isDown
                                                ? JinawiColors.emeraldPrimary
                                                : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Divider(
                            height: 1,
                            color: cs.outline.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Antar ${formatHour(offer.store.defaultDeliveryHour)}${isLate ? ' (Telat)' : ''} • '
                                  '${offer.store.defaultShippingFee == 0 ? 'Gratis ongkir' : 'Ongkir ${formatRupiah(offer.store.defaultShippingFee)}'}',
                                  style: tt.labelSmall?.copyWith(
                                    color: isLate
                                        ? cs.error
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: offer.inStock
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHighest,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: offer.inStock
                                      ? () async {
                                          final msg =
                                              'Halo ${offer.store.name}, saya mau tanya stok ${widget.item.name} harga ${formatRupiah(offer.price)}/${widget.item.unit} untuk besok pagi.';
                                          if (TelegramChannelAdapter
                                              .isConfigured()) {
                                            final messenger =
                                                ScaffoldMessenger.of(context);
                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Mengirim pertanyaan ke Telegram...',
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
                                            'https://wa.me/${offer.store.phoneWa}?text=${Uri.encodeComponent(msg)}',
                                          );
                                          launchUrl(
                                            uri,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        }
                                      : null,
                                  child: SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: Icon(
                                      Icons.chat_rounded,
                                      size: 16,
                                      color: offer.inStock
                                          ? cs.primary
                                          : cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),

          // Sticky CTA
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
                  label: const Text('Hitung Margin & Pesan via Agen'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryStat({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withValues(alpha: 0.72)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: tt.labelSmall, maxLines: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

