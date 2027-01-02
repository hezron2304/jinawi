import 'package:flutter/material.dart' hide Text;
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class MenuRecipesScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onBack;
  final ValueChanged<Recipe> onOpenRecipeDetail;

  const MenuRecipesScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenRecipeDetail,
  });

  @override
  State<MenuRecipesScreen> createState() => _MenuRecipesScreenState();
}

enum _MenuFilter { all, underFive, verified }

class _MenuRecipesScreenState extends State<MenuRecipesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _sheetOpen = false;
  String _query = '';
  _MenuFilter _filter = _MenuFilter.all;

  @override
  void initState() {
    super.initState();
    if (widget.controller.draftRecipeState.isEditorVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openRecipeSheet());
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openRecipeSheet() {
    if (_sheetOpen) return;
    _sheetOpen = true;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _RecipeBottomSheet(controller: widget.controller),
    ).whenComplete(() {
      _sheetOpen = false;
      if (widget.controller.draftRecipeState.isEditorVisible) {
        widget.controller.closeDraftRecipeEditor();
      }
    });
  }

  List<Recipe> _filteredRecipes(List<Recipe> all) {
    final q = _query.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery = q.isEmpty || r.menuName.toLowerCase().contains(q);
      if (!matchesQuery) return false;

      return switch (_filter) {
        _MenuFilter.all => true,
        _MenuFilter.underFive => r.ingredients.length < 5,
        _MenuFilter.verified => r.ingredients.every(
            (i) => DeterministicEngine.hasReferencePriceBand(i.key),
          ),
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final allRecipes = c.recipes;
    final filtered = _filteredRecipes(allRecipes);
    final showSearchAndFilter = allRecipes.length > 5;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          // Top App Bar padat + Aksi utama (+) di kanan atas
          Container(
            padding: EdgeInsets.fromLTRB(
              8,
              MediaQuery.of(context).padding.top + 8,
              16,
              12,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Color(0xFF111827),
                    size: 22,
                  ),
                  tooltip: tr('Kembali'),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Menu & Resep',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Text(
                  '${allRecipes.length} menu',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 36,
                  child: FilledButton.icon(
                    onPressed: _openRecipeSheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: JinawiColors.emeraldPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Buat Menu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search bar & Filter Chips (muncul otomatis jika menu > 5)
          if (showSearchAndFilter)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 38,
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF111827),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cari nama menu...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF9CA3AF),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: Color(0xFF6B7280),
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 16),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: const Color(0xFFF3F4F6),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipItem(
                          label: 'Semua',
                          selected: _filter == _MenuFilter.all,
                          onTap: () => setState(() => _filter = _MenuFilter.all),
                        ),
                        const SizedBox(width: 6),
                        _FilterChipItem(
                          label: 'Bahan < 5',
                          selected: _filter == _MenuFilter.underFive,
                          onTap: () =>
                              setState(() => _filter = _MenuFilter.underFive),
                        ),
                        const SizedBox(width: 6),
                        _FilterChipItem(
                          label: 'Terpantau Lengkap',
                          selected: _filter == _MenuFilter.verified,
                          onTap: () =>
                              setState(() => _filter = _MenuFilter.verified),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Responsive Grid: Mobile 1 kolom, Tablet/Desktop multi-kolom
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      allRecipes.isEmpty
                          ? 'Belum ada menu tersimpan.'
                          : 'Menu tidak ditemukan.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: isMobile
                            ? const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisExtent: 230,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              )
                            : const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisExtent: 235,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final recipe = filtered[index];
                          return _FoodMenuSquareCard(
                            recipe: recipe,
                            onTap: () => widget.onOpenRecipeDetail(recipe),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? JinawiColors.emeraldPrimary.withValues(alpha: 0.1)
              : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected
                ? JinawiColors.emeraldPrimary
                : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? JinawiColors.emeraldPrimary
                : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
}

class _FoodMenuSquareCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _FoodMenuSquareCard({
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF0F0F0), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto di atas
            SizedBox(
              height: 115,
              width: double.infinity,
              child: Image.asset(
                JinawiAssets.recipeImage(recipe),
                fit: BoxFit.cover,
              ),
            ),

            // Area teks di bawah
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Judul & jumlah bahan
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.menuName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${recipe.ingredients.length} bahan resep',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),

                    // Baris Bawah: Harga BOLD + Tombol Aksi Bulat
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatRupiah(recipe.fixedCostPerPortion),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF111827),
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const Text(
                                'biaya tetap / porsi',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: JinawiColors.emeraldPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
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
  }
}

class _RecipeBottomSheet extends StatelessWidget {
  final JinawiController controller;
  const _RecipeBottomSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final draft = controller.draftRecipeState;
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final viewInsets = MediaQuery.of(context).viewInsets.bottom;

        if (!draft.isEditorVisible) {
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 24 + viewInsets),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Buat Menu Baru',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: Color(0xFF6B7280),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: draft.promptInput,
                  onChanged: controller.updateDraftMenuPrompt,
                  style:
                      const TextStyle(fontSize: 14, color: Color(0xFF111827)),
                  decoration: InputDecoration(
                    labelText: tr('Nama Menu'),
                    hintText: tr('Contoh: Nasi Goreng, Soto Ayam, Mie Goreng'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                  ),
                ),
                if (draft.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    draft.errorMessage!,
                    style: tt.bodySmall?.copyWith(
                      color: cs.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: draft.isDrafting
                              ? null
                              : controller.requestAiRecipeDraft,
                          style: FilledButton.styleFrom(
                            backgroundColor: JinawiColors.emeraldPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: draft.isDrafting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Ekstrak dari Teks (AI)',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: draft.isDrafting
                            ? null
                            : controller.startBlankRecipeEditor,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF111827),
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Input Manual',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          maxChildSize: 0.95,
          builder: (ctx, scrollCtrl) => Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + viewInsets),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          draft.editingRecipeId != null
                              ? 'Ubah Resep'
                              : 'Koreksi Draf Resep',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: JinawiColors.goldTertiary
                                .withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: tt.labelSmall != null
                              ? Text(
                                  'L2',
                                  style: tt.labelSmall!
                                      .copyWith(fontWeight: FontWeight.w700),
                                )
                              : const Text('L2'),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        controller.closeDraftRecipeEditor();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const Divider(height: 16, color: Color(0xFFE5E7EB)),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      if (draft.aiNote != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFF4B5563),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  draft.aiNote!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      TextFormField(
                        key: ValueKey(
                            'menu_${draft.editingRecipeId}_${draft.isAiGenerated}'),
                        initialValue: draft.menuName,
                        onChanged: controller.updateDraftMenuName,
                        decoration: InputDecoration(
                          labelText: tr('Nama Menu'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        key: ValueKey(
                            'cost_${draft.editingRecipeId}_${draft.isAiGenerated}'),
                        initialValue: draft.fixedCostText,
                        keyboardType: TextInputType.number,
                        onChanged: controller.updateDraftFixedCost,
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          labelText: tr('Biaya tetap bumbu/kemasan/porsi (Rp)'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daftar Bahan per 1 Porsi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: controller.addDraftIngredientRow,
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('Tambah Bahan'),
                          ),
                        ],
                      ),
                      ...draft.ingredients.map(
                        (row) => Container(
                          key: ValueKey(row.id),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 16,
                                    child: TextFormField(
                                      initialValue: row.name,
                                      onChanged: (v) =>
                                          controller.updateDraftIngredientRow(
                                        row.id,
                                        name: v,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: tr('Nama bahan'),
                                        isDense: true,
                                        fillColor: Colors.white,
                                        filled: true,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    flex: 8,
                                    child: TextFormField(
                                      initialValue: row.gramsText,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      style: const TextStyle(
                                        fontFeatures: [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                      onChanged: (v) =>
                                          controller.updateDraftIngredientRow(
                                        row.id,
                                        gramsText: v,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: tr('gram'),
                                        isDense: true,
                                        fillColor: Colors.white,
                                        filled: true,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        controller.removeDraftIngredientRow(
                                            row.id),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: cs.error,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children:
                                      IngredientCategory.values.map((cat) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Text(
                                          cat.label,
                                          style:
                                              const TextStyle(fontSize: 10.5),
                                        ),
                                        selected: row.category == cat,
                                        onSelected: (_) =>
                                            controller.updateDraftIngredientRow(
                                          row.id,
                                          category: cat,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (draft.errorMessage != null)
                        Text(
                          draft.errorMessage!,
                          style: tt.bodySmall?.copyWith(
                            color: cs.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await controller.saveDraftRecipe();
                      if (context.mounted &&
                          !controller.draftRecipeState.isEditorVisible) {
                        Navigator.pop(context);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: JinawiColors.emeraldPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text(
                      'Simpan ke Daftar Menu (L2)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}