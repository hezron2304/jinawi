import 'package:flutter/material.dart';
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/category_artwork.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../theme/jinawi_theme.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final int sellPricePerPortion;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<int> onOrder;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.sellPricePerPortion,
    required this.onBack,
    required this.onEdit,
    required this.onDelete,
    required this.onOrder,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int _portions = 150;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final refCount = widget.recipe.ingredients
        .where((i) => DeterministicEngine.hasReferencePriceBand(i.key))
        .length;

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(bottom: 100 + bottomPad),
            children: [
              // Full-bleed food-app hero photo
              SizedBox(
                height: 290,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      JinawiAssets.recipeImage(widget.recipe),
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.45, 1.0],
                          colors: [
                            Colors.black.withValues(alpha: 0.35),
                            Colors.transparent,
                            Theme.of(context).scaffoldBackgroundColor,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: topPad + 10,
                      left: 16,
                      right: 16,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Material(
                            color: cs.surface.withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: widget.onBack,
                              icon: Icon(Icons.arrow_back_rounded,
                                  color: cs.onSurface),
                            ),
                          ),
                          Row(
                            children: [
                              Material(
                                color: cs.surface.withValues(alpha: 0.92),
                                shape: const CircleBorder(),
                                child: IconButton(
                                  onPressed: widget.onEdit,
                                  icon: Icon(Icons.edit_rounded,
                                      color: cs.primary),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: cs.surface.withValues(alpha: 0.92),
                                shape: const CircleBorder(),
                                child: IconButton(
                                  onPressed: widget.onDelete,
                                  icon: Icon(Icons.delete_outline_rounded,
                                      color: cs.error),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              '${widget.recipe.ingredients.length} bahan • $refCount terhubung pita rujukan',
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.recipe.menuName,
                            style: tt.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cs.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Biaya tetap/porsi', style: tt.labelSmall),
                                Text(
                                  formatRupiah(widget.recipe.fixedCostPerPortion),
                                  style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cs.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Harga jual/porsi', style: tt.labelSmall),
                                Text(
                                  formatRupiah(widget.sellPricePerPortion),
                                  style: tt.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Portion Stepper
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: cs.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Jumlah Produksi',
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                                Text(
                                  'Total bahan dihitung otomatis',
                                  style: tt.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 30,
                                height: 30,
                                child: Material(
                                  color: cs.surface,
                                  shape: CircleBorder(
                                    side: BorderSide(color: cs.outline),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    iconSize: 16,
                                    onPressed: () => setState(() {
                                      _portions =
                                          (_portions - 25).clamp(25, 1000);
                                    }),
                                    icon: const Icon(Icons.remove_rounded),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  '$_portions',
                                  style: tt.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: cs.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 30,
                                height: 30,
                                child: Material(
                                  color: cs.primary,
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    iconSize: 16,
                                    onPressed: () => setState(() {
                                      _portions =
                                          (_portions + 25).clamp(25, 1000);
                                    }),
                                    icon: const Icon(Icons.add_rounded,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Resep & Total Kebutuhan Bahan',
                      style:
                          tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              ...widget.recipe.ingredients.map((ing) {
                final hasRef =
                    DeterministicEngine.hasReferencePriceBand(ing.key);
                final totalKg = (ing.gramsPerPortion * _portions) / 1000.0;
                final gText = ing.gramsPerPortion % 1.0 == 0.0
                    ? '${ing.gramsPerPortion.toInt()} g'
                    : '${ing.gramsPerPortion.toStringAsFixed(1)} g';

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(18),
                      border:
                          Border.all(color: cs.outline.withValues(alpha: 0.65)),
                    ),
                    child: Row(
                      children: [
                        CategoryIllustration(category: ing.category, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ing.displayName,
                                style: tt.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Row(
                                children: [
                                  Text('$gText / porsi', style: tt.bodySmall),
                                  const SizedBox(width: 6),
                                  Icon(
                                    hasRef
                                        ? Icons.verified_user_rounded
                                        : Icons.info_rounded,
                                    size: 13,
                                    color: hasRef
                                        ? cs.primary
                                        : JinawiColors.goldTertiary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    hasRef ? 'Pita rujukan' : 'Tanpa rujukan',
                                    style: tt.labelSmall?.copyWith(
                                      color: hasRef
                                          ? cs.primary
                                          : const Color(0xFF7A5600),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            formatKg(totalKg),
                            style: tt.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: cs.primary, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Semua angka kebutuhan dihitung oleh kode deterministik sebelum agen menanyai 5 toko.',
                        style: tt.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Sticky bottom CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomPad),
              decoration: BoxDecoration(
                color: cs.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: () => widget.onOrder(_portions),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text('Cari Harga & Hitung Margin ($_portions Porsi)'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

