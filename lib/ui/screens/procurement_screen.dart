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
  final VoidCallback onOpenCompare;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenNotifications;

  const ProcurementScreen({
    super.key,
    required this.controller,
    required this.onOpenCategory,
    required this.onOpenIngredientStores,
    required this.onOpenCompare,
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
    // Fallback alerts derived from catalog while live Bapanas data is loading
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

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final filtered = c.filteredCatalog;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 132,
      ),
      children: [
        JinawiTopBar(
          unreadCount: c.unreadCount,
          onNotificationClick: widget.onOpenNotifications,
        ),
        const SizedBox(height: 6),

        // Dynamic Live Public Market Alert Carousel (Auto-updating from Bapanas)
        _buildLiveMarketCarousel(context, c),
        const SizedBox(height: 16),

        // Search Bar + Filter Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: cs.surface,
            elevation: 2,
            shadowColor: Colors.black12,
            shape: StadiumBorder(
              side: BorderSide(color: cs.outline.withValues(alpha: 0.7)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 5, 6, 5),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: cs.primary, size: 23),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: c.updateSearchQuery,
                      style: tt.bodyLarge?.copyWith(color: cs.primary),
                      decoration: InputDecoration(
                        hintText: tr('Cari bahan…'),
                        hintStyle: tt.bodyLarge?.copyWith(
                          color: cs.primary.withValues(alpha: 0.72),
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
                      icon: Icon(Icons.close_rounded, color: cs.primary, size: 18),
                    ),
                  Material(
                    color: cs.primaryContainer.withValues(alpha: 0.75),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: widget.onOpenCompare,
                      icon: Icon(Icons.tune_rounded, color: cs.primary, size: 20),
                      tooltip: tr('Bandingkan Paket'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Kategori Header + 3x2 Grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Kategori',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => widget.onOpenCategory(null),
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Lihat Semua',
                          style: tt.labelLarge?.copyWith(color: cs.primary)),
                      Icon(Icons.chevron_right_rounded,
                          color: cs.primary, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                              right: cat == IngredientCategory.telur ? 0 : 6,
                            ),
                            child: _CategoryTile(
                              category: cat,
                              onTap: () => widget.onOpenCategory(cat),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  IngredientCategory.beras,
                  IngredientCategory.minyak,
                  IngredientCategory.lainnya,
                ]
                    .map((cat) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: cat == IngredientCategory.lainnya ? 0 : 6,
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
        const SizedBox(height: 20),

        // Bandingkan Paket Belanja Banner
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: widget.onOpenCompare,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [
                    JinawiColors.emeraldDark,
                    JinawiColors.emeraldPrimary,
                    JinawiColors.emeraldSoft,
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const BalanceScaleIllustration(size: 52),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bandingkan Paket Belanja',
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '1 toko vs pecah toko — mana lebih hemat?',
                          style: tt.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD9FF9E),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: JinawiColors.emeraldDark,
                      size: 22,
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
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Text('${filtered.length} item', style: tt.labelMedium),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ...filtered.map(
          (item) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: _CatalogRowCard(
              item: item,
              onTap: () => widget.onOpenIngredientStores(item),
            ),
          ),
        ),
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
                  ? const [Color(0xFFB42318), Color(0xFF8A1C14), Color(0xFF5D130E)]
                  : const [
                      JinawiColors.emeraldSoft,
                      JinawiColors.emeraldPrimary,
                      JinawiColors.emeraldDark,
                    ];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: widget.onOpenAgentWorkflow,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradColors,
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
                    child: Row(
                      children: [
                        // Dynamic commodity visual (real Bapanas image or category artwork)
                        Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: alert.imageUrl != null
                              ? Image.network(
                                  alert.imageUrl!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) =>
                                      CategoryIllustration(
                                    category: alert.category,
                                    size: 56,
                                  ),
                                )
                              : CategoryIllustration(
                                  category: alert.category,
                                  size: 56,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isUp
                                              ? Icons.arrow_upward_rounded
                                              : Icons.arrow_downward_rounded,
                                          color: Colors.white,
                                          size: 11,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          alert.trendLabel,
                                          style: tt.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 10,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      c.marketUpdatedAtLabel ?? 'Live Bapanas',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.labelSmall?.copyWith(
                                        fontSize: 9.5,
                                        color: Colors.white.withValues(alpha: 0.78),
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: c.isLoadingMarketAlerts
                                        ? null
                                        : () => c.refreshPublicMarketPrices(
                                              silent: false,
                                            ),
                                    borderRadius: BorderRadius.circular(50),
                                    child: Padding(
                                      padding: const EdgeInsets.all(3),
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
                                              size: 16,
                                              color: Colors.white
                                                  .withValues(alpha: 0.9),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                alert.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${formatRupiah(alert.todayPrice)}/${alert.unit}  •  ${alert.sourceLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFECFFCE),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                alert.actionTip,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: tt.bodySmall?.copyWith(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.88),
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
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
                      ? cs.primary
                      : cs.outline.withValues(alpha: 0.7),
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
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.9)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              CategoryIllustration(category: category, size: 50),
              const SizedBox(height: 4),
              Text(
                category.label,
                style: tt.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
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
    final badgeBg = isUp ? cs.errorContainer : cs.primaryContainer;
    final badgeFg = isUp ? cs.error : JinawiColors.emeraldPrimary;

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.65)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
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
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Terbaik: ${item.bestStoreName}',
                      style: tt.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${formatRupiah(item.todayAvgPrice)}/${item.unit}',
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      isUp ? '+${item.changePercent}%' : '${item.changePercent}%',
                      style: tt.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: badgeFg,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

