import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import '../components/jinawi_header.dart';
import '../components/localized_text.dart';
import '../jinawi_controller.dart';
import '../localization.dart';
import '../theme/jinawi_theme.dart';

/// Kitchen inventory tracker: remaining stock entered here is automatically
/// deducted by the Jinawi AI agent when calculating shopping needs in Step 1.
class StockScreen extends StatelessWidget {
  final JinawiController controller;
  final VoidCallback onBack;

  const StockScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Combine standard catalog items + any custom stock keys entered by user
    final items = <({String key, String name, String unit})>[
      ...c.catalog.map((e) => (key: e.key, name: e.name, unit: e.unit)),
    ];
    final existingKeys = items.map((e) => e.key).toSet();
    for (final k in c.kitchenStockKg.keys) {
      if (!existingKeys.contains(k)) {
        final pretty = k
            .replaceAll('_', ' ')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
        items.add((key: k, name: pretty, unit: 'kg'));
      }
    }

    final availableCount =
        c.kitchenStockKg.values.where((qty) => qty > 0).length;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Stok Dapur',
            subtitle: 'Sisa bahan di warung • otomatis dipotong agen',
            onBack: onBack,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (availableCount > 0)
                  TextButton(
                    onPressed: c.clearKitchenStock,
                    child: const Text('Reset'),
                  ),
                IconButton(
                  onPressed: () => _showAddStockDialog(context, c),
                  icon: Icon(Icons.add_circle_outline_rounded,
                      color: cs.primary),
                  tooltip: tr('Tambah Bahan'),
                ),
              ],
            ),
          ),

          // Soft-mint info card
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF8F2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: JinawiColors.emeraldPrimary.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: JinawiColors.emeraldPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.inventory_2_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          availableCount > 0
                              ? '$availableCount bahan tersedia di dapur'
                              : 'Belum ada stok dapur dicatat',
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sisa stok di sini otomatis mengurangi jumlah belanja saat Anda membuat pesanan di Penjaga Margin.',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Clean hairline-divided stock list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 0.7,
                color: cs.outline.withValues(alpha: 0.24),
              ),
              itemBuilder: (_, idx) {
                final it = items[idx];
                final qty = c.kitchenStockKg[it.key] ?? 0.0;
                final hasStock = qty > 0;
                final qtyText = qty == qty.roundToDouble()
                    ? qty.round().toString()
                    : qty.toStringAsFixed(1).replaceAll('.', ',');

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasStock
                              ? JinawiColors.emeraldPrimary
                              : cs.outline.withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it.name,
                              style: tt.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              hasStock
                                  ? 'Tersedia di dapur'
                                  : 'Habis / belum dicatat',
                              style: tt.labelSmall?.copyWith(
                                color: hasStock
                                    ? JinawiColors.emeraldPrimary
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _QtyCircleBtn(
                        icon: Icons.remove_rounded,
                        enabled: qty > 0,
                        onTap: () => c.setKitchenStock(
                          it.key,
                          math.max(0.0, qty - 0.5),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          qtyText,
                          textAlign: TextAlign.center,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: hasStock
                                ? JinawiColors.emeraldDark
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      _QtyCircleBtn(
                        icon: Icons.add_rounded,
                        enabled: true,
                        onTap: () => c.setKitchenStock(it.key, qty + 0.5),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 24,
                        child: Text(
                          it.unit,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStockDialog(BuildContext context, JinawiController c) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        final kb = MediaQuery.of(sheetCtx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, kb + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Stok Bahan',
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: tr('Nama bahan (misal: Gula Pasir)'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: tr('Sisa stok (kg)'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: JinawiColors.emeraldPrimary,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final qty =
                        double.tryParse(qtyCtrl.text.replaceAll(',', '.')) ??
                            0.0;
                    if (name.isEmpty || qty <= 0) return;
                    final key = name
                        .toLowerCase()
                        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
                        .replaceAll(RegExp(r'^_|_$'), '');
                    c.setKitchenStock(key, qty);
                    Navigator.of(sheetCtx).pop();
                  },
                  child: const Text('Simpan Stok'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QtyCircleBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _QtyCircleBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cs.surface,
          border: Border.all(
            color: enabled
                ? cs.outline.withValues(alpha: 0.55)
                : cs.outline.withValues(alpha: 0.22),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? cs.onSurface
              : cs.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

