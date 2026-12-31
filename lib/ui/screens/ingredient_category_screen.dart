import 'package:flutter/material.dart' hide Text;
import '../../data/mock_store_simulator.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

class IngredientCategoryScreen extends StatefulWidget {
  final IngredientCategory? initialCategory;
  final VoidCallback onBack;
  final ValueChanged<IngredientCatalogItem> onOpenIngredientStores;

  const IngredientCategoryScreen({
    super.key,
    required this.initialCategory,
    required this.onBack,
    required this.onOpenIngredientStores,
  });

  @override
  State<IngredientCategoryScreen> createState() =>
      _IngredientCategoryScreenState();
}

class _IngredientCategoryScreenState extends State<IngredientCategoryScreen> {
  IngredientCategory? _activeCategory;

  @override
  void initState() {
    super.initState();
    _activeCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final items = _activeCategory == null
        ? MockStoreSimulator.catalogItems
        : MockStoreSimulator.catalogItems
            .where((e) => e.category == _activeCategory)
            .toList();

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: _activeCategory != null
                ? 'Bahan ${_activeCategory!.label}'
                : 'Semua Bahan',
            subtitle: 'Pilih bahan untuk cek toko, harga & status naik/turun',
            onBack: widget.onBack,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: _activeCategory == null,
                    onSelected: (_) => setState(() => _activeCategory = null),
                  ),
                ),
                ...IngredientCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.label),
                      selected: _activeCategory == cat,
                      onSelected: (_) => setState(() => _activeCategory = cat),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${items.length} jenis bahan',
                          style: tt.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Ketuk foto untuk daftar toko',
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.71,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final offers = MockStoreSimulator.storeOffersFor(item);
                    final cheapest = offers
                            .where((o) => o.inStock)
                            .firstOrNull
                            ?.price ??
                        item.todayAvgPrice;
                    final storeCount = offers.where((o) => o.inStock).length;
                    final isUp = item.changePercent > 0;
                    final isDown = item.changePercent < 0;
                    final trendBg = isUp
                        ? const Color(0xFFFCE6E4).withValues(alpha: 0.95)
                        : isDown
                            ? const Color(0xFFE1F2DA).withValues(alpha: 0.95)
                            : Colors.white.withValues(alpha: 0.92);
                    final trendFg = isUp
                        ? JinawiColors.coralError
                        : isDown
                            ? JinawiColors.emeraldPrimary
                            : JinawiColors.emeraldDark;

                    return Material(
                      color: cs.surface,
                      elevation: 1.5,
                      shadowColor: Colors.black12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: cs.outline.withValues(alpha: 0.68),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => widget.onOpenIngredientStores(item),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 116,
                              width: double.infinity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    JinawiAssets.ingredientImage(item.key),
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: trendBg,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isUp
                                                ? Icons.trending_up_rounded
                                                : isDown
                                                    ? Icons.trending_down_rounded
                                                    : Icons.trending_flat_rounded,
                                            size: 12,
                                            color: trendFg,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            isUp
                                                ? 'Naik +${item.changePercent}%'
                                                : isDown
                                                    ? 'Turun ${item.changePercent}%'
                                                    : 'Stabil',
                                            style: tt.labelSmall?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 10,
                                              color: trendFg,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 9,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: tt.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            height: 1.25,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Mulai ${formatRupiah(cheapest)}/${item.unit}',
                                          style: tt.labelMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: cs.primary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Icon(Icons.storefront_rounded,
                                                  size: 13,
                                                  color: cs.onSurfaceVariant),
                                              const SizedBox(width: 3),
                                              Flexible(
                                                child: Text(
                                                  '$storeCount toko',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: tt.labelSmall,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Lihat',
                                              style: tt.labelSmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: cs.primary,
                                              ),
                                            ),
                                            Icon(Icons.arrow_forward_rounded,
                                                size: 13, color: cs.primary),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

