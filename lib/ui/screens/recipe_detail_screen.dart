import 'package:flutter/material.dart' hide Text;
import '../../data/mock_store_simulator.dart';
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/category_artwork.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final int sellPricePerPortion;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<int> onOrder;
  final ValueChanged<int>? onSaveSellPrice;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.sellPricePerPortion,
    required this.onBack,
    required this.onEdit,
    required this.onDelete,
    required this.onOrder,
    this.onSaveSellPrice,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int _portions = 150;
  late int _simSellPrice;
  bool _calcExpanded = true;
  late final TextEditingController _portionCtrl;

  @override
  void initState() {
    super.initState();
    _simSellPrice = widget.sellPricePerPortion;
    _portionCtrl = TextEditingController(text: '$_portions');
  }

  @override
  void dispose() {
    _portionCtrl.dispose();
    super.dispose();
  }

  int _estimateRealisticUnitPrice(String name, IngredientCategory category) {
    final lower = name.toLowerCase();
    if (lower.contains('air') ||
        lower.contains('mineral') ||
        lower.contains('es batu') ||
        lower == 'es' ||
        lower.startsWith('es ')) {
      return 2500;
    }
    if (lower.contains('garam')) return 8000;
    if (lower.contains('tepung') || lower.contains('terigu')) return 13000;
    if (lower.contains('beras') || lower.contains('nasi')) return 14500;
    if (lower.contains('gula')) return 17500;
    if (lower.contains('minyak')) return 18000;
    if (lower.contains('susu') || lower.contains('kental')) return 26000;
    if (lower.contains('jeruk')) return 22000;
    if (lower.contains('apel') ||
        lower.contains('mangga') ||
        lower.contains('alpukat') ||
        lower.contains('naga')) {
      return 28000;
    }
    if (lower.contains('pisang') ||
        lower.contains('semangka') ||
        lower.contains('nanas')) {
      return 16000;
    }
    if (lower.contains('kopi') || lower.contains('cokelat')) return 65000;
    if (lower.contains('teh') || lower.contains('sirup')) return 28000;
    if (lower.contains('tahu') || lower.contains('tempe')) return 16000;
    if (lower.contains('tomat') ||
        lower.contains('wortel') ||
        lower.contains('kentang') ||
        lower.contains('kol') ||
        lower.contains('timun') ||
        lower.contains('sawi') ||
        lower.contains('bayam') ||
        lower.contains('kangkung')) {
      return 14000;
    }
    if (lower.contains('telur')) return 29000;
    if (lower.contains('ayam') || lower.contains('bebek')) return 38000;
    if (lower.contains('ikan') ||
        lower.contains('lele') ||
        lower.contains('tongkol')) {
      return 32000;
    }
    if (lower.contains('udang') || lower.contains('cumi')) return 75000;
    if (lower.contains('sapi') ||
        lower.contains('kambing') ||
        lower.contains('kerbau')) {
      return 135000;
    }
    if (lower.contains('bawang')) return 38000;
    if (lower.contains('cabai') || lower.contains('cabe')) return 55000;

    return switch (category) {
      IngredientCategory.sayur => 14000,
      IngredientCategory.beras => 14500,
      IngredientCategory.minyak => 18000,
      IngredientCategory.telur => 29000,
      IngredientCategory.daging => 45000,
      IngredientCategory.lainnya => 15000,
    };
  }

  void _setPortions(int value) {
    final clamped = value.clamp(1, 5000);
    setState(() {
      _portions = clamped;
      _portionCtrl.text = '$clamped';
      _portionCtrl.selection = TextSelection.collapsed(
        offset: _portionCtrl.text.length,
      );
    });
  }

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
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Builder(
                  builder: (context) {
                    // Built-in HPP & Margin Calculator for this menu
                    final catalogByKey = {
                      for (final cat in MockStoreSimulator.catalogItems)
                        cat.key: cat.todayAvgPrice,
                    };
                    var estIngPerPortion = 0.0;
                    for (final ing in widget.recipe.ingredients) {
                      final unitPrice = (catalogByKey[ing.key] ??
                              _estimateRealisticUnitPrice(
                                ing.displayName,
                                ing.category,
                              ))
                          .toDouble();
                      estIngPerPortion +=
                          (ing.gramsPerPortion / 1000.0) * unitPrice;
                    }
                    final estHpp =
                        estIngPerPortion.round() + widget.recipe.fixedCostPerPortion;
                    final estProfit = _simSellPrice - estHpp;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: JinawiColors.emeraldPrimary
                              .withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () =>
                                setState(() => _calcExpanded = !_calcExpanded),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              color: const Color(0xFFEBF6ED),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calculate_rounded,
                                    size: 20,
                                    color: JinawiColors.emeraldPrimary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Kalkulator HPP & Margin Menu',
                                      style: tt.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: JinawiColors.emeraldDark,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _calcExpanded
                                        ? Icons.keyboard_arrow_down_rounded
                                        : Icons.keyboard_arrow_up_rounded,
                                    size: 22,
                                    color: JinawiColors.emeraldDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_calcExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          children: [
                                            Text(
                                              'Estimasi HPP',
                                              style: tt.labelSmall?.copyWith(
                                                color: cs.onSurfaceVariant,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              formatRupiah(estHpp),
                                              style: tt.titleLarge?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 21,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 40,
                                        color: cs.outline.withValues(alpha: 0.25),
                                      ),
                                      Expanded(
                                        child: Column(
                                          children: [
                                            Text(
                                              'Estimasi Untung',
                                              style: tt.labelSmall?.copyWith(
                                                color: cs.onSurfaceVariant,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              formatRupiah(estProfit),
                                              style: tt.titleLarge?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 21,
                                                color: estProfit >= 0
                                                    ? JinawiColors.emeraldPrimary
                                                    : cs.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEBF6ED),
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Harga Jual',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: tt.labelLarge?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: JinawiColors.emeraldDark,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              '${formatRupiah(_simSellPrice)} /porsi',
                                              maxLines: 1,
                                              style: tt.titleSmall?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: cs.onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        InkWell(
                                          onTap: () => setState(
                                            () => _simSellPrice =
                                                (_simSellPrice - 1000)
                                                    .clamp(2000, 500000),
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(50),
                                          child: const Padding(
                                            padding: EdgeInsets.all(2),
                                            child: Icon(
                                              Icons.remove_circle_outline,
                                              size: 20,
                                              color: JinawiColors.emeraldPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        InkWell(
                                          onTap: () => setState(
                                            () => _simSellPrice =
                                                (_simSellPrice + 1000)
                                                    .clamp(2000, 500000),
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(50),
                                          child: const Padding(
                                            padding: EdgeInsets.all(2),
                                            child: Icon(
                                              Icons.add_circle_outline,
                                              size: 20,
                                              color: JinawiColors.emeraldPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (widget.onSaveSellPrice != null &&
                                      _simSellPrice !=
                                          widget.sellPricePerPortion) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 38,
                                      child: FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              JinawiColors.emeraldPrimary,
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: () =>
                                            widget.onSaveSellPrice!(
                                                _simSellPrice),
                                        child: const Text(
                                          'Simpan Harga Jual Menu Ini',
                                          style: TextStyle(fontSize: 12.5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Biaya tetap/porsi',
                                  style: tt.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatRupiah(
                                      widget.recipe.fixedCostPerPortion),
                                  style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: cs.outline.withValues(alpha: 0.25),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Harga jual/porsi',
                                  style: tt.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatRupiah(widget.sellPricePerPortion),
                                  style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Portion Stepper (clean pill without box icon)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5EE),
                        borderRadius: BorderRadius.circular(24),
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
                              Material(
                                color: cs.surface,
                                shape: CircleBorder(
                                  side: BorderSide(color: cs.outline),
                                ),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _setPortions(_portions - 1),
                                  child: const SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: Icon(Icons.remove_rounded, size: 15),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 52,
                                height: 30,
                                child: TextField(
                                  controller: _portionCtrl,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: tt.titleSmall?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: cs.primary,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 5,
                                    ),
                                    filled: true,
                                    fillColor: cs.surface.withValues(alpha: 0.7),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: cs.outline.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: cs.outline.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    final parsed = int.tryParse(
                                      v.replaceAll(RegExp(r'[^0-9]'), ''),
                                    );
                                    if (parsed != null && parsed >= 1) {
                                      setState(() {
                                        _portions = parsed.clamp(1, 5000);
                                      });
                                    }
                                  },
                                  onSubmitted: (_) => _setPortions(_portions),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Material(
                                color: cs.primary,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _setPortions(_portions + 1),
                                  child: const SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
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

              ...List.generate(widget.recipe.ingredients.length, (index) {
                final ing = widget.recipe.ingredients[index];
                final hasRef =
                    DeterministicEngine.hasReferencePriceBand(ing.key);
                final totalKg = (ing.gramsPerPortion * _portions) / 1000.0;
                final gText = ing.gramsPerPortion % 1.0 == 0.0
                    ? '${ing.gramsPerPortion.toInt()} g'
                    : '${ing.gramsPerPortion.toStringAsFixed(1)} g';

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          CommodityIllustration(
                            name: ing.displayName,
                            category: ing.category,
                            size: 44,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ing.displayName,
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 6,
                                  runSpacing: 2,
                                  children: [
                                    Text('$gText / porsi', style: tt.bodySmall),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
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
                                          hasRef
                                              ? 'Pita rujukan'
                                              : 'Tanpa rujukan',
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
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              formatKg(totalKg),
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < widget.recipe.ingredients.length - 1)
                      Divider(
                        height: 1,
                        thickness: 0.8,
                        indent: 76,
                        endIndent: 20,
                        color: cs.outline.withValues(alpha: 0.25),
                      ),
                  ],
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

