import 'package:flutter/material.dart' hide Text;
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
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

class _MenuRecipesScreenState extends State<MenuRecipesScreen> {
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller.draftRecipeState.isEditorVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openRecipeSheet());
    }
  }

  void _openRecipeSheet() {
    if (_sheetOpen) return;
    _sheetOpen = true;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _RecipeBottomSheet(controller: widget.controller),
    ).whenComplete(() {
      _sheetOpen = false;
      if (widget.controller.draftRecipeState.isEditorVisible) {
        widget.controller.closeDraftRecipeEditor();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRecipeSheet,
        icon: const Icon(Icons.auto_awesome_rounded, size: 19),
        label: const Text('Draf AI'),
      ),
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Menu & Resep',
            subtitle: 'Setup sekali • agen otomatis hitung kebutuhan belanja',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Menu Tersimpan (${c.recipes.length})',
                          style: tt.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Ketuk kartu untuk resep',
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: c.recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = c.recipes[index];
                    return _FoodMenuGridCard(
                      recipe: recipe,
                      onTap: () => widget.onOpenRecipeDetail(recipe),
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

class _FoodMenuGridCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _FoodMenuGridCard({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final refCount = recipe.ingredients
        .where((i) => DeterministicEngine.hasReferencePriceBand(i.key))
        .length;
    final unrefCount = recipe.ingredients.length - refCount;

    return Material(
      color: cs.surface,
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.65)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                    JinawiAssets.recipeImage(recipe),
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
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        '${recipe.ingredients.length} bahan',
                        style: tt.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          color: JinawiColors.emeraldDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.menuName,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tetap ${formatRupiah(recipe.fixedCostPerPortion)}/porsi',
                          style: tt.labelSmall,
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
                              Icon(
                                unrefCount == 0
                                    ? Icons.verified_user_rounded
                                    : Icons.check_circle_rounded,
                                size: 13,
                                color: unrefCount == 0
                                    ? cs.primary
                                    : JinawiColors.goldTertiary,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  unrefCount == 0
                                      ? '$refCount pita'
                                      : '$refCount/${recipe.ingredients.length} pita',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      tt.labelSmall?.copyWith(fontSize: 10.5),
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
            padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + viewInsets),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.auto_awesome_rounded,
                          color: cs.primary, size: 21),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Menu dengan Draf AI',
                            style: tt.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Ketik nama makanan, lalu koreksi takarannya',
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: draft.promptInput,
                  onChanged: controller.updateDraftMenuPrompt,
                  decoration: InputDecoration(
                    hintText: tr('Contoh: Nasi Goreng, Soto Ayam, Mie Goreng'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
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
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: draft.isDrafting
                              ? null
                              : controller.requestAiRecipeDraft,
                          icon: draft.isDrafting
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: cs.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: Text(
                            draft.isDrafting ? 'Menyusun...' : 'Susun Draf AI',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: draft.isDrafting
                            ? null
                            : controller.startBlankRecipeEditor,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Manual'),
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
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: JinawiColors.goldTertiary
                                .withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'L2',
                            style: tt.labelSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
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
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      if (draft.aiNote != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_rounded,
                                  color: cs.primary, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  draft.aiNote!,
                                  style: tt.bodySmall?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      TextFormField(
                        key: ValueKey('menu_${draft.editingRecipeId}_${draft.isAiGenerated}'),
                        initialValue: draft.menuName,
                        onChanged: controller.updateDraftMenuName,
                        decoration: InputDecoration(
                          labelText: tr('Nama Menu'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        key: ValueKey('cost_${draft.editingRecipeId}_${draft.isAiGenerated}'),
                        initialValue: draft.fixedCostText,
                        keyboardType: TextInputType.number,
                        onChanged: controller.updateDraftFixedCost,
                        decoration: InputDecoration(
                          labelText: tr('Biaya tetap bumbu/kemasan/porsi (Rp)'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daftar Bahan per 1 Porsi',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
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
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outline.withValues(alpha: 0.8),
                            ),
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
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                      onChanged: (v) =>
                                          controller.updateDraftIngredientRow(
                                        row.id,
                                        gramsText: v,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: tr('gram'),
                                        isDense: true,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        controller.removeDraftIngredientRow(
                                            row.id),
                                    icon: Icon(Icons.delete_outline_rounded,
                                        color: cs.error),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: IngredientCategory.values.map((cat) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Text(
                                          cat.label,
                                          style: const TextStyle(fontSize: 10.5),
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
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await controller.saveDraftRecipe();
                      if (context.mounted &&
                          !controller.draftRecipeState.isEditorVisible) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text('Simpan ke Daftar Menu (L2)'),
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

