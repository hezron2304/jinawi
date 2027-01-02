import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import '../../data/public_market_price_service.dart';
import '../../domain/models.dart';
import '../components/category_artwork.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class ProcurementScreen extends StatefulWidget {
  final JinawiController controller;
  final ValueChanged<IngredientCategory?> onOpenCategory;
  final ValueChanged<IngredientCatalogItem> onOpenIngredientStores;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenNotifications;

  const ProcurementScreen({
    super.key,
    required this.controller,
    required this.onOpenCategory,
    required this.onOpenIngredientStores,
    required this.onOpenAgentWorkflow,
    required this.onOpenNotifications,
  });

  @override
  State<ProcurementScreen> createState() => _ProcurementScreenState();
}

class _ProcurementScreenState extends State<ProcurementScreen> {
  late final TextEditingController _searchCtrl;
  late final PageController _bannerPageCtrl;
  Timer? _autoSlideTimer;
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
    _bannerPageCtrl = PageController();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerPageCtrl.hasClients) return;
      final count = _effectiveAlerts(widget.controller).length;
      if (count <= 1) return;
      final next = (_bannerIndex + 1) % count;
      _bannerPageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _bannerPageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<PublicMarketAlert> _effectiveAlerts(JinawiController c) {
    if (c.marketAlerts.isNotEmpty) return c.marketAlerts;
    return c.catalog
        .where((item) => item.changePercent != 0)
        .take(5)
        .map((item) => PublicMarketAlert(
              id: item.key,
              name: item.name,
              unit: item.unit,
              todayPrice: item.todayAvgPrice,
              yesterdayPrice: item.todayAvgPrice,
              gapPercent: item.changePercent.toDouble(),
              isUp: item.changePercent > 0,
              category: item.category,
              sourceLabel: 'Pantauan Harga Pangan',
            ))
        .toList();
  }

  void _openAlertDestination(JinawiController c, PublicMarketAlert alert) {
    final lower = alert.name.toLowerCase();
    IngredientCatalogItem? matched;
    for (final item in c.catalog) {
      final itemLower = item.name.toLowerCase();
      if (lower.contains(itemLower) || itemLower.contains(lower)) {
        matched = item;
        break;
      }
      if (lower.contains('cabai rawit') && item.key == 'cabai_rawit') {
        matched = item;
        break;
      }
      if (lower.contains('cabai') && item.key == 'cabai_keriting') {
        matched = item;
        break;
      }
      if (lower.contains('ayam') && item.key == 'ayam') {
        matched = item;
        break;
      }
      if (lower.contains('sapi') && item.key == 'daging_sapi') {
        matched = item;
        break;
      }
      if (lower.contains('telur') && item.key == 'telur_ayam') {
        matched = item;
        break;
      }
      if (lower.contains('beras') && item.key == 'beras') {
        matched = item;
        break;
      }
      if (lower.contains('minyak') && item.key == 'minyak_goreng') {
        matched = item;
        break;
      }
      if (lower.contains('bawang') && item.key == 'bawang_merah') {
        matched = item;
        break;
      }
    }
    if (matched != null) {
      widget.onOpenIngredientStores(matched);
    } else {
      widget.onOpenCategory(alert.category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final filtered = c.filteredCatalog;

    // Pick best price-drop recommendation for the soft-mint Rekomendasi Belanja card
    final bestDeal = c.catalog
            .where((e) => e.changePercent < 0)
            .fold<IngredientCatalogItem?>(
              null,
              (prev, cur) => (prev == null || cur.changePercent < prev.changePercent)
                  ? cur
                  : prev,
            ) ??
        c.catalog.firstOrNull;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 132,
      ),
      children: [
        // Clean Belanja Bahan Header (NO Jinawi logo!)
        JinawiTopBar(
          title: 'Belanja Bahan',
          subtitle: 'Pantau harga & beli bahan dengan lebih bijak.',
          unreadCount: c.unreadCount,
          onNotificationClick: widget.onOpenNotifications,
        ),
        const SizedBox(height: 8),

        // Soft-tinted Live Bapanas Market Alert Card (matching Image 1)
        _buildLiveMarketCarousel(context, c),
        const SizedBox(height: 16),

        // Clean White Pill Search Bar + Soft-mint Filter Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: cs.surface,
            elevation: 2,
            shadowColor: Colors.black12,
            shape: StadiumBorder(
              side: BorderSide(color: cs.outline.withValues(alpha: 0.35)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 5, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: JinawiColors.emeraldDark,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: c.updateSearchQuery,
                      style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: tr('Cari bahan…'),
                        hintStyle: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (c.searchQuery.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        c.updateSearchQuery('');
                      },
                      icon: Icon(Icons.close_rounded,
                          color: cs.onSurfaceVariant, size: 18),
                    ),
                  Material(
                    color: const Color(0xFFE7F5EC),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => widget.onOpenCategory(null),
                      icon: const Icon(
                        Icons.tune_rounded,
                        color: JinawiColors.emeraldDark,
                        size: 20,
                      ),
                      tooltip: tr('Lihat Semua'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Kategori Bahan Header + Clean 3x2 White Tiles (matching Image 1)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Kategori Bahan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: JinawiColors.emeraldDark,
                  ),
                ),
              ),
              InkWell(
                onTap: () => widget.onOpenCategory(null),
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: tt.labelLarge?.copyWith(
                          color: JinawiColors.emeraldPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: JinawiColors.emeraldPrimary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Row(
                children: [
                  IngredientCategory.sayur,
                  IngredientCategory.daging,
                  IngredientCategory.telur,
                ]
                    .map((cat) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: cat == IngredientCategory.telur ? 0 : 8,
                            ),
                            child: _CategoryTile(
                              category: cat,
                              onTap: () => widget.onOpenCategory(cat),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IngredientCategory.beras,
                  IngredientCategory.minyak,
                  IngredientCategory.lainnya,
                ]
                    .map((cat) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: cat == IngredientCategory.lainnya ? 0 : 8,
                            ),
                            child: _CategoryTile(
                              category: cat,
                              onTap: () => widget.onOpenCategory(cat),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Soft-Mint Rekomendasi Belanja Card (matching Image 1!)
        if (bestDeal != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () => widget.onOpenIngredientStores(bestDeal),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5EC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: JinawiColors.emeraldPrimary.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: JinawiColors.emeraldPrimary,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded,
                                    color: Colors.white, size: 13),
                                SizedBox(width: 4),
                                Text(
                                  'Rekomendasi Belanja',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bestDeal.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${formatRupiah(bestDeal.todayAvgPrice)}/${bestDeal.unit}',
                                style: tt.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: JinawiColors.emeraldDark,
                                ),
                              ),
                              if (bestDeal.changePercent < 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFCFF0DA),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    '↓ ${bestDeal.changePercent.abs()}%',
                                    style: tt.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: JinawiColors.emeraldDark,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Harga sedang bagus, yuk cek sekarang!',
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 32,
                            child: FilledButton.icon(
                              onPressed: widget.onOpenAgentWorkflow,
                              style: FilledButton.styleFrom(
                                backgroundColor: JinawiColors.emeraldDark,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 0,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(Icons.auto_awesome_rounded,
                                  size: 13),
                              label: const Text(
                                'Pesan via Agen',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        JinawiAssets.ingredientImage(bestDeal.key),
                        width: 92,
                        height: 92,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        const SizedBox(height: 20),

        // Pantauan Harga Hari Ini
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  c.selectedCategory != null
                      ? 'Bahan: ${c.selectedCategory!.label}'
                      : 'Pantauan Harga Hari Ini',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              Text('${filtered.length} item', style: tt.labelMedium),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...List.generate(filtered.length, (i) {
          final item = filtered[i];
          return Column(
            children: [
              _CatalogRowCard(
                item: item,
                onTap: () => widget.onOpenIngredientStores(item),
              ),
              if (i < filtered.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.8,
                  indent: 80,
                  endIndent: 20,
                  color: cs.outline.withValues(alpha: 0.25),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildLiveMarketCarousel(BuildContext context, JinawiController c) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final alerts = _effectiveAlerts(c);
    if (alerts.isEmpty) return const SizedBox.shrink();
    final safeIdx = _bannerIndex.clamp(0, alerts.length - 1);

    return Column(
      children: [
        SizedBox(
          height: 158,
          child: PageView.builder(
            controller: _bannerPageCtrl,
            itemCount: alerts.length,
            onPageChanged: (idx) => setState(() => _bannerIndex = idx),
            itemBuilder: (_, idx) {
              final alert = alerts[idx];
              final isUp = alert.isUp;
              final gradColors = isUp
                  ? const [
                      Color(0xFFC62828),
                      Color(0xFF9E1F1F),
                      Color(0xFF7B1616),
                    ]
                  : const [
                      Color(0xFF157A42),
                      Color(0xFF0E5C31),
                      Color(0xFF094222),
                    ];
              final accentTextClr = isUp
                  ? const Color(0xFFFFD6D6)
                  : const Color(0xFFECFFCE);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () => _openAlertDestination(c, alert),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradColors,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gradColors.last.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isUp
                                        ? Icons.trending_up_rounded
                                        : Icons.trending_down_rounded,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isUp ? 'Harga Naik' : 'Harga Turun',
                                    style: tt.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              c.marketUpdatedAtLabel ?? 'Live Bapanas',
                              style: tt.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: c.isLoadingMarketAlerts
                                  ? null
                                  : () => c.refreshPublicMarketPrices(
                                        silent: false,
                                      ),
                              borderRadius: BorderRadius.circular(50),
                              child: c.isLoadingMarketAlerts
                                  ? const SizedBox(
                                      width: 13,
                                      height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.8,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      Icons.refresh_rounded,
                                      size: 15,
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 108,
                              height: 98,
                              child: ClipRect(
                                child: alert.imageUrl != null
                                    ? Transform.scale(
                                        scale: 1.42,
                                        child: Image.network(
                                          alert.imageUrl!,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, _, _) =>
                                              CommodityIllustration(
                                            name: alert.name,
                                            category: alert.category,
                                            size: 92,
                                          ),
                                        ),
                                      )
                                    : CommodityIllustration(
                                        name: alert.name,
                                        category: alert.category,
                                        size: 92,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    alert.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${formatRupiah(alert.todayPrice)}/${alert.unit}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.18),
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          child: Text(
                                            alert.trendLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: tt.labelSmall?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 10,
                                              color: accentTextClr,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Lihat Detail',
                                            style: tt.labelSmall?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 13,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (alerts.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(alerts.length, (i) {
              final active = i == safeIdx;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? JinawiColors.emeraldPrimary
                      : cs.outline.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(50),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IngredientCategory category;
  final VoidCallback onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Material(
      color: cs.surface,
      elevation: 1,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          child: Column(
            children: [
              CategoryIllustration(category: category, size: 46),
              const SizedBox(height: 5),
              Text(
                category.label,
                style: tt.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogRowCard extends StatelessWidget {
  final IngredientCatalogItem item;
  final VoidCallback onTap;

  const _CatalogRowCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isUp = item.changePercent > 0;
    final badgeBg = isUp ? cs.errorContainer : const Color(0xFFE7F5EC);
    final badgeFg = isUp ? cs.error : JinawiColors.emeraldPrimary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                JinawiAssets.ingredientImage(item.key),
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Acuan Bapanas',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatRupiah(item.todayAvgPrice)}/${item.unit}',
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    isUp ? '+${item.changePercent}%' : '${item.changePercent}%',
                    style: tt.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
