import 'package:flutter/material.dart';
import '../../domain/models.dart';
import '../components/category_artwork.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';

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

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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

        // Price Spike Alert Banner (Cabai Merah)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: widget.onOpenAgentWorkflow,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                height: 166,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      JinawiAssets.chiliAlert,
                      fit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [0.0, 0.38, 0.72, 1.0],
                          colors: [
                            Colors.transparent,
                            JinawiColors.emeraldDark.withValues(alpha: 0.25),
                            JinawiColors.emeraldDark.withValues(alpha: 0.84),
                            JinawiColors.emeraldDark.withValues(alpha: 0.94),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 18),
                        child: FractionallySizedBox(
                          widthFactor: 0.56,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: JinawiColors.coralError,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Naik 18%',
                                      style: tt.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Cabai Merah',
                                style: tt.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 19,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Ketuk untuk cari opsi hemat di Agen →',
                                style: tt.bodySmall?.copyWith(
                                  fontSize: 11.5,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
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
                        hintText: 'Cari bahan…',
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
                      tooltip: 'Bandingkan Paket',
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kategori',
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
              InkWell(
                onTap: () => widget.onOpenCategory(null),
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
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
                              right: cat == IngredientCategory.telur ? 0 : 12,
                            ),
                            child: _CategoryTile(
                              category: cat,
                              onTap: () => widget.onOpenCategory(cat),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IngredientCategory.beras,
                  IngredientCategory.minyak,
                  IngredientCategory.lainnya,
                ]
                    .map((cat) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: cat == IngredientCategory.lainnya ? 0 : 12,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                c.selectedCategory != null
                    ? 'Bahan: ${c.selectedCategory!.label}'
                    : 'Pantauan Harga Hari Ini',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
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
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              CategoryIllustration(category: category, size: 54),
              const SizedBox(height: 6),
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

