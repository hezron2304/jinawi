import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import 'store_chat_screen.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class AgentWorkflowScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onBack;
  final VoidCallback onOpenCompare;

  const AgentWorkflowScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenCompare,
  });

  @override
  State<AgentWorkflowScreen> createState() => _AgentWorkflowScreenState();
}

class _AgentWorkflowScreenState extends State<AgentWorkflowScreen> {
  late final TextEditingController _promptCtrl;
  late final TextEditingController _waReplyCtrl;

  /// 0 = Pesanan & Bahan, 1 = Toko (G1), 2 = Margin, 3 = Pesan Final (G2)
  int _step = 0;
  bool _ingredientsExpanded = false;
  bool _marginBreakdownExpanded = false;
  bool _storeChoiceConfirmed = false;
  bool _marginReviewed = false;
  final Set<int> _checkedItemIndexes = {};

  @override
  void initState() {
    super.initState();
    _promptCtrl = TextEditingController(text: widget.controller.orderPromptText);
    _waReplyCtrl =
        TextEditingController(text: widget.controller.manualReplyState.rawText);
    if (widget.controller.hasUserRunAgent) {
      final run = widget.controller.activeRun;
      if (run != null && run.approvalStatus == ApprovalStatus.confirmed) {
        _step = 3;
      } else if (widget.controller.needsConfirmedByUser) {
        _step = 1;
      } else {
        _step = 0;
      }
    }
  }

  @override
  void didUpdateWidget(covariant AgentWorkflowScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_promptCtrl.text != widget.controller.orderPromptText) {
      _promptCtrl.text = widget.controller.orderPromptText;
    }
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    _waReplyCtrl.dispose();
    super.dispose();
  }

  bool _isStoreStepReadyForMargin(JinawiController c, ProcurementRun run) {
    if (!run.gate1Approved) return false;
    if (run.activeChannelCode == 'telegram') {
      return c.liveNegotiationFinished || c.liveReplyCount > 0;
    }
    return true;
  }

  bool _canAccessStep(int index, JinawiController c) {
    if (index == 0) return true;
    final run = c.activeRun;
    if (!c.hasUserRunAgent || run == null) return false;
    if (index == 1) return c.needsConfirmedByUser;
    if (index == 2) {
      return c.needsConfirmedByUser &&
          _isStoreStepReadyForMargin(c, run) &&
          (_storeChoiceConfirmed || run.approvalStatus == ApprovalStatus.confirmed);
    }
    return c.needsConfirmedByUser &&
        _isStoreStepReadyForMargin(c, run) &&
        (_storeChoiceConfirmed || run.approvalStatus == ApprovalStatus.confirmed) &&
        (_marginReviewed || run.approvalStatus == ApprovalStatus.confirmed);
  }

  String _buildShareableChecklist(ProcurementRun run, JinawiController c) {
    final buffer = StringBuffer();
    buffer.writeln('Daftar Belanja ${c.profile.businessName}');
    buffer.writeln('${run.portions} ${run.menuName}');
    buffer.writeln('Total: ${formatRupiah(run.totalSpend)}');
    buffer.writeln();

    final grouped = <String, List<MapEntry<int, BasketItem>>>{};
    for (var i = 0; i < run.items.length; i++) {
      final item = run.items[i];
      grouped.putIfAbsent(item.storeName, () => []).add(MapEntry(i, item));
    }

    for (final entry in grouped.entries) {
      final delivery = formatHour(entry.value.first.value.deliveryHour);
      buffer.writeln('${entry.key} (antar $delivery)');
      for (final itemEntry in entry.value) {
        final isChecked = _checkedItemIndexes.contains(itemEntry.key);
        final mark = isChecked ? '✅' : '☐';
        final item = itemEntry.value;
        final qty = DeterministicEngine.formatQtyPlain(
          item.quantityKg,
          item.unitLabel,
        );
        final shipping = item.shippingFee > 0
            ? ' (+ongkir ${formatRupiah(item.shippingFee)})'
            : '';
        buffer.writeln(
          '$mark ${item.ingredientName} $qty: ${formatRupiah(item.lineSubtotal)}$shipping',
        );
      }
      buffer.writeln();
    }

    buffer.writeln('Kode keranjang: #${run.cartHash.substring(0, 8)}');
    return buffer.toString().trim();
  }

  Future<void> _handleRunAnalysis(JinawiController c) async {
    FocusScope.of(context).unfocus();
    await c.runProcurementFromPrompt(_promptCtrl.text);
  }

  void _openStoreChatScreen(BuildContext context, [String? storeId]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoreChatScreen(initialStoreId: storeId),
      ),
    );
  }

  void _showNegotiationFinishedDialog(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: CircleAvatar(
          radius: 22,
          backgroundColor: cs.primaryContainer,
          child: Icon(Icons.check_circle_rounded, color: cs.primary, size: 26),
        ),
        title: const Text(
          'Negosiasi Selesai',
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Harga dari toko sudah final dan tidak bisa kurang lagi. Silakan tinjau Margin untuk mengambil keputusan.',
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Belanja', style: tt.labelSmall),
                      Text(
                        formatRupiah(run.totalSpend),
                        style: tt.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Modal / Porsi', style: tt.labelSmall),
                      Text(
                        '${formatRupiah(run.breakdown.totalCostPerPortion)} (${formatPercent(run.breakdown.costRatio)})',
                        style: tt.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: run.breakdown.isOverLimit
                              ? cs.error
                              : cs.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _openStoreChatScreen(context);
            },
            child: const Text('Lihat Chat'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              if (mounted) {
                setState(() {
                  _storeChoiceConfirmed = true;
                  _step = 2;
                });
              }
            },
            child: const Text('Lanjut ke Margin'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final run = c.activeRun;

    if (!_canAccessStep(_step, c)) {
      _step = 0;
    }

    if (c.pendingNegotiationFinishAlert && run != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !c.pendingNegotiationFinishAlert) return;
        c.dismissNegotiationFinishAlert();
        _showNegotiationFinishedDialog(context, c, run);
      });
    }

    final subtitle = switch (_step) {
      0 => 'Langkah 1/4 • Tulis pesanan harianmu',
      1 => 'Langkah 2/4 • Hubungi toko & negosiasi',
      2 => 'Langkah 3/4 • Cek modal & jaga margin',
      _ => 'Langkah 4/4 • Tinjau & pesan final (G2)',
    };

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Penjaga Margin',
            subtitle: subtitle,
            onBack: () {
              if (_step > 0) {
                setState(() => _step -= 1);
              } else {
                widget.onBack();
              }
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _showToolsSheet(context, c),
                  icon: Icon(Icons.tune_rounded, color: cs.primary),
                  tooltip: tr('Simulasi & Log Agen'),
                ),
                IconButton(
                  onPressed: () {
                    c.resetFlow();
                    setState(() {
                      _step = 0;
                      _ingredientsExpanded = false;
                      _storeChoiceConfirmed = false;
                      _marginReviewed = false;
                      _checkedItemIndexes.clear();
                    });
                  },
                  icon: Icon(Icons.refresh_rounded, color: cs.primary),
                  tooltip: tr('Reset Alur'),
                ),
              ],
            ),
          ),

          _buildStepBar(context, c),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: switch (_step) {
                  0 => _buildStep0OrderPage(context, c),
                  1 => run != null
                      ? _buildStep1StoreChatPage(context, c, run)
                      : _buildStep0OrderPage(context, c),
                  2 => run != null
                      ? _buildStep2MarginPage(context, c, run)
                      : _buildStep0OrderPage(context, c),
                  _ => run != null
                      ? _buildStep3CheckoutPage(context, c, run)
                      : _buildStep0OrderPage(context, c),
                },
              ),
            ),
          ),

          if (_step > 0 && run != null) _buildBottomWizardBar(context, c, run),
        ],
      ),
    );
  }

  Widget _buildStepBar(BuildContext context, JinawiController c) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    const labels = ['Pesanan', 'Toko', 'Margin', 'Pesan'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outline.withValues(alpha: 0.75)),
        ),
        child: Row(
          children: List.generate(labels.length, (idx) {
            final isCurrent = _step == idx;
            final unlocked = _canAccessStep(idx, c);
            final isDone = idx < _step && unlocked;

            return Expanded(
              child: GestureDetector(
                onTap: unlocked ? () => setState(() => _step = idx) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: isCurrent ? cs.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isDone)
                        Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: cs.primary,
                        )
                      else
                        Container(
                          width: 16,
                          height: 16,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCurrent
                                ? cs.onPrimary.withValues(alpha: 0.22)
                                : (unlocked
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHighest),
                          ),
                          child: Text(
                            '${idx + 1}',
                            style: tt.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isCurrent
                                  ? cs.onPrimary
                                  : (unlocked
                                      ? cs.primary
                                      : cs.onSurfaceVariant
                                          .withValues(alpha: 0.55)),
                            ),
                          ),
                        ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          labels[idx],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: isCurrent || isDone
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isCurrent
                                ? cs.onPrimary
                                : (unlocked
                                    ? cs.onSurface
                                    : cs.onSurfaceVariant
                                        .withValues(alpha: 0.45)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBottomWizardBar(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    String? nextLabel;
    VoidCallback? onNext;

    if (_step == 1) {
      if (!run.gate1Approved) {
        nextLabel = 'Setujui G1 Dulu';
        onNext = null;
      } else if (run.activeChannelCode == 'telegram' &&
          !c.liveNegotiationFinished) {
        if (c.liveReplyCount == 0) {
          nextLabel = 'Menunggu Balasan Toko...';
          onNext = null;
        } else {
          nextLabel = 'Setujui Toko & ke Margin';
          onNext = () {
            c.stopTelegramPolling();
            setState(() {
              _storeChoiceConfirmed = true;
              _step = 2;
            });
          };
        }
      } else {
        nextLabel = 'Setujui Toko & ke Margin';
        onNext = () => setState(() {
              _storeChoiceConfirmed = true;
              _step = 2;
            });
      }
    } else if (_step == 2) {
      nextLabel = 'Lanjut ke Pesan Final';
      onNext = () => setState(() {
            _marginReviewed = true;
            _step = 3;
          });
    } else if (_step == 3 && run.approvalStatus == ApprovalStatus.confirmed) {
      nextLabel = 'Buat Pesanan Baru';
      onNext = () {
        c.resetFlow();
        setState(() {
          _step = 0;
          _ingredientsExpanded = false;
          _storeChoiceConfirmed = false;
          _marginReviewed = false;
          _checkedItemIndexes.clear();
        });
      };
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, math.max(12, bottomPad + 6)),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outline.withValues(alpha: 0.7)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _step -= 1),
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: const Text('Kembali'),
            ),
          ),
          if (nextLabel != null) ...[
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: onNext,
                  iconAlignment: IconAlignment.end,
                  icon: Icon(
                    _step == 3
                        ? Icons.add_rounded
                        : Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                  label: Text(
                    nextLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep0OrderPage(BuildContext context, JinawiController c) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tulis Pesananmu',
                      style:
                          tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  PopupMenuButton<Recipe>(
                    onSelected: (recipe) {
                      final sample =
                          'Besok 50 ${recipe.menuName}, sebelum jam 06.00';
                      _promptCtrl.text = sample;
                      c.updateOrderPrompt(sample);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    itemBuilder: (_) => c.recipes.map((r) {
                      return PopupMenuItem<Recipe>(
                        value: r,
                        child: Row(
                          children: [
                            Icon(Icons.restaurant_menu_rounded,
                                size: 16, color: cs.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                r.menuName,
                                overflow: TextOverflow.ellipsis,
                                style: tt.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${r.ingredients.length} bahan',
                              style: tt.labelSmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.menu_book_rounded,
                              size: 14, color: cs.primary),
                          const SizedBox(width: 5),
                          Text(
                            'Menu Tersimpan',
                            style: tt.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 16, color: cs.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promptCtrl,
                onChanged: c.updateOrderPrompt,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  hintText:
                      tr('Contoh: Besok 50 pecel lele, sebelum jam 06.00'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed:
                      c.isAgentRunning ? null : () => _handleRunAnalysis(c),
                  icon: c.isAgentRunning
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.onPrimary,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 19),
                  label: Text(
                    c.isAgentRunning
                        ? 'Jinawi AI sedang bekerja...'
                        : 'Cari Harga & Hitung Margin',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: widget.onOpenCompare,
                  icon: const Icon(Icons.storefront_rounded, size: 17),
                  label: const Text('Bandingkan Paket Toko'),
                ),
              ),
            ],
          ),
        ),
        if (c.isAgentRunning) ...[
          const SizedBox(height: 12),
          _buildAiWorkingCard(context),
        ] else if (c.hasUserRunAgent && c.editableNeeds.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildEditableNeedsCard(context, c),
        ],
      ],
    );
  }

  Widget _buildEditableNeedsCard(BuildContext context, JinawiController c) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final run = c.activeRun;
    final selectedCount = c.editableNeeds.where((e) => e.selected).length;

    return _SectionCard(
      borderColor: cs.primary.withValues(alpha: 0.45),
      borderWidth: 1.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      run != null
                          ? '${run.portions} porsi ${run.menuName}'
                          : 'Daftar Bahan Dibutuhkan',
                      style:
                          tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Centang & sesuaikan jumlah bahan yang perlu dibeli',
                      style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddIngredientDialog(context, c),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Tambah'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...c.editableNeeds.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: item.selected
                    ? cs.surfaceContainerHighest.withValues(alpha: 0.35)
                    : cs.surfaceContainerHighest.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.selected
                      ? cs.outline.withValues(alpha: 0.6)
                      : cs.outline.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: item.selected,
                      onChanged: (_) => c.toggleEditableNeed(item.key),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.name,
                      style: tt.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration:
                            item.selected ? null : TextDecoration.lineThrough,
                        color: item.selected
                            ? cs.onSurface
                            : cs.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (item.selected) ...[
                    _MiniQtyButton(
                      icon: Icons.remove_rounded,
                      onTap: () => c.updateEditableNeedQty(
                        item.key,
                        math.max(0.1, item.quantityKg - 0.5),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        formatKg(item.quantityKg),
                        style: tt.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    _MiniQtyButton(
                      icon: Icons.add_rounded,
                      onTap: () => c.updateEditableNeedQty(
                        item.key,
                        item.quantityKg + 0.5,
                      ),
                    ),
                  ] else
                    Text(
                      'Sudah ada',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: selectedCount > 0
                  ? () {
                      if (c.confirmEditableNeeds()) {
                        setState(() => _step = 1);
                      }
                    }
                  : null,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text('Konfirmasi $selectedCount Bahan & ke Toko'),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddIngredientDialog(BuildContext context, JinawiController c) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Tambah Bahan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: tr('Nama bahan (misal: Gula Pasir)'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: tr('Jumlah (kg)'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final qty =
                  double.tryParse(qtyCtrl.text.replaceAll(',', '.')) ?? 1.0;
              c.addCustomEditableNeed(nameCtrl.text, qty);
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Widget _buildAiWorkingCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return _SectionCard(
      borderColor: cs.primary.withValues(alpha: 0.6),
      borderWidth: 1.5,
      child: Row(
        children: [
          SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 3, color: cs.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jinawi AI sedang bekerja...',
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Membaca pesanan dengan Gemini, menghitung kebutuhan bahan dari resep & menyiapkan daftar toko...',
                  style: tt.bodySmall?.copyWith(height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1StoreChatPage(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => setState(
                  () => _ingredientsExpanded = !_ingredientsExpanded,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.auto_awesome_rounded,
                          color: cs.primary, size: 17),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${run.portions} porsi ${run.menuName}',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${run.needs.length} bahan • sebelum ${formatHour(run.deadlineHour)} • ketuk rincian',
                            style: tt.labelSmall?.copyWith(color: cs.primary),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _ingredientsExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              if (_ingredientsExpanded) ...[
                const SizedBox(height: 10),
                if (c.lastAiOrderSummary != null &&
                    c.lastAiOrderSummary!.trim().isNotEmpty) ...[
                  Text(
                    c.lastAiOrderSummary!,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                ],
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: run.needs.map((n) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        '${n.name}: ${formatKg(n.quantityKg)}',
                        style: tt.labelSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (!run.gate1Approved)
          _buildGate1Card(context, c, run)
        else ...[
          _buildLiveStatusBanner(context, c, run),
          const SizedBox(height: 12),
          _buildMultiStoreOverviewCard(context, c, run),
        ],
      ],
    );
  }

  Widget _buildLiveStatusBanner(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isTelegramLive = run.activeChannelCode == 'telegram';
    final bannerText = c.liveAgentEventBanner ??
        run.channelFallbackNotice ??
        'Agen sudah menghubungi ${run.selectedStoreIds.length} toko.';

    final bgColor = c.liveAgentEventIsAlert
        ? cs.errorContainer.withValues(alpha: 0.78)
        : (c.liveNegotiationFinished
            ? cs.primaryContainer.withValues(alpha: 0.85)
            : cs.secondaryContainer.withValues(alpha: 0.8));
    final fgColor = c.liveAgentEventIsAlert
        ? cs.onErrorContainer
        : (c.liveNegotiationFinished
            ? cs.primary
            : cs.onSecondaryContainer);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fgColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (c.isPollingTelegram && !c.liveNegotiationFinished)
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fgColor,
                  ),
                )
              else
                Icon(
                  c.liveNegotiationFinished
                      ? Icons.check_circle_rounded
                      : (c.liveAgentEventIsAlert
                          ? Icons.swap_horiz_rounded
                          : Icons.notifications_active_rounded),
                  size: 17,
                  color: fgColor,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  c.liveNegotiationFinished
                      ? 'Negosiasi Selesai • Harga Final'
                      : (c.liveNegotiationRound > 0
                          ? 'Agen Sedang Negosiasi (Putaran ${c.liveNegotiationRound})'
                          : 'Status Agen Real-Time'),
                  style: tt.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: fgColor,
                  ),
                ),
              ),
              if (isTelegramLive)
                InkWell(
                  onTap: c.isCheckingTelegram
                      ? null
                      : () => c.pollTelegramRepliesNow(silent: false),
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sync_rounded, size: 13, color: cs.primary),
                        const SizedBox(width: 4),
                        Text(
                          c.isCheckingTelegram ? 'Cek...' : 'Cek Balasan',
                          style: tt.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            bannerText,
            style: tt.bodySmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiStoreOverviewCard(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final selectedIds = run.selectedStoreIds.isNotEmpty
        ? run.selectedStoreIds
        : run.chatTranscript.map((m) => m.storeId).toSet();

    // Group quotes per selected store so we show REAL comparison (price, shipping, delivery time)
    final quotesByStore = <String, List<StoreQuote>>{};
    for (final q in run.quotes) {
      if (selectedIds.contains(q.store.id)) {
        quotesByStore.putIfAbsent(q.store.id, () => []).add(q);
      }
    }

    // Group recommended basket items per store
    final basketByStore = <String, List<BasketItem>>{};
    for (final it in run.items) {
      if (selectedIds.contains(it.storeId)) {
        basketByStore.putIfAbsent(it.storeId, () => []).add(it);
      }
    }

    final storeNames = <String, String>{};
    for (final s in c.subscribedStores) {
      if (selectedIds.contains(s.id)) storeNames[s.id] = s.name;
    }
    for (final m in run.chatTranscript) {
      if (selectedIds.contains(m.storeId)) storeNames[m.storeId] = m.storeName;
    }

    final storeIds = storeNames.keys.toList();
    final recommendedStoreCount = basketByStore.keys.length;

    return Column(
      children: [
        // 1. Comparison per Store (Harga, Ongkir, Jam Antar) — NO Chat buttons here!
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Penawaran Toko (${storeIds.length})',
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                'Perbandingan harga, ongkir & jam antar dari percakapan agen',
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              ...storeIds.map((sid) {
                final name = storeNames[sid] ?? sid;
                final sQuotes = quotesByStore[sid] ?? const <StoreQuote>[];
                final sBasket = basketByStore[sid] ?? const <BasketItem>[];
                final hasLiveReply = run.chatTranscript
                    .any((m) => m.storeId == sid && !m.fromAgent);
                final isTelegramStore = run.activeChannelCode == 'telegram';
                final waitingReply = isTelegramStore && !hasLiveReply;

                final sampleQuote = sQuotes.firstOrNull;
                final isLate = sampleQuote?.isLate ?? false;
                final deliveryStr = sampleQuote != null
                    ? formatHour(sampleQuote.deliveryHour)
                    : '-';
                final shippingStr = sampleQuote != null
                    ? (sampleQuote.shippingFee == 0
                        ? 'Gratis ongkir'
                        : 'Ongkir ${formatRupiah(sampleQuote.shippingFee)}')
                    : '';

                final isPicked = sBasket.isNotEmpty;
                final pickedSubtotal = sBasket.fold<int>(
                  0,
                  (sum, e) => sum + e.lineTotalWithShipping,
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: isPicked
                        ? cs.primaryContainer.withValues(alpha: 0.35)
                        : cs.surfaceContainerHighest.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isPicked
                          ? cs.primary.withValues(alpha: 0.55)
                          : cs.outline.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: tt.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _PillBadge(
                            text: waitingReply
                                ? 'Menunggu'
                                : (isLate
                                    ? 'Tiba $deliveryStr (Lewat)'
                                    : (isPicked ? 'Direkomendasikan' : 'Cadangan')),
                            bg: waitingReply
                                ? cs.surfaceContainerHighest
                                : (isLate
                                    ? cs.errorContainer
                                    : (isPicked
                                        ? cs.primaryContainer
                                        : cs.secondaryContainer)),
                            fg: waitingReply
                                ? cs.onSurfaceVariant
                                : (isLate ? cs.error : cs.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (waitingReply)
                        Text(
                          'Menunggu balasan harga & jam antar dari toko...',
                          style: tt.labelSmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        )
                      else ...[
                        Text(
                          'Antar $deliveryStr • $shippingStr',
                          style: tt.labelSmall?.copyWith(
                            color: isLate ? cs.error : cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isPicked) ...[
                          const SizedBox(height: 3),
                          Text(
                            'Dipilih untuk ${sBasket.length} bahan • ${formatRupiah(pickedSubtotal)}',
                            style: tt.labelSmall?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Concrete Agent Recommendation Summary (1 Store vs Split Stores)
        if (run.items.isNotEmpty &&
            (run.activeChannelCode != 'telegram' || c.liveReplyCount > 0))
          _SectionCard(
            borderColor: JinawiColors.emeraldPrimary.withValues(alpha: 0.55),
            borderWidth: 1.5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        size: 18, color: cs.primary),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        recommendedStoreCount > 1
                            ? 'Rekomendasi Agen: Pecah ke $recommendedStoreCount Toko'
                            : 'Rekomendasi Agen: Beli di ${run.items.first.storeName}',
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Dipilih paling efisien berdasarkan harga bahan, ongkir & ketepatan jam antar (< ${formatHour(run.deadlineHour)}):',
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                ...run.items.map((it) {
                  final qty = DeterministicEngine.formatQtyPlain(
                    it.quantityKg,
                    it.unitLabel,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${it.ingredientName} ($qty) → ${it.storeName}',
                            style: tt.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          formatRupiah(it.lineTotalWithShipping),
                          style: tt.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Estimasi Belanja',
                      style: tt.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      formatRupiah(run.totalSpend),
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildGate1Card(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final seen = <String>{};
    final distinctStores = <StoreProfile>[];
    for (final q in run.quotes) {
      if (!c.isSubscribedStore(q.store)) continue;
      if (seen.add(q.store.id)) distinctStores.add(q.store);
    }

    return _SectionCard(
      borderColor: cs.primary.withValues(alpha: 0.55),
      borderWidth: 1.8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 2,
            title: 'Gerbang 1: Hubungi Toko',
            subtitle: 'Pilih toko yang boleh ditanyai harga oleh agen',
            trailing: _PillBadge(
              text: c.profile.whatsappMode == WhatsAppMode.telegram
                  ? 'Telegram Live'
                  : 'Mode: ${c.profile.whatsappMode.code}',
              bg: cs.secondaryContainer,
              fg: cs.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ketuk toko untuk memilih atau membatalkan:',
            style: tt.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: distinctStores.map((store) {
              final selected = run.selectedStoreIds.contains(store.id);
              final suffix =
                  run.recommendedStoreIds.contains(store.id) ? ' ★' : '';
              return FilterChip(
                label: Text('${store.name}$suffix'),
                selected: selected,
                onSelected: (_) => c.toggleStoreForGate1(store.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: run.selectedStoreIds.isNotEmpty
                  ? c.approveGate1AndChatStores
                  : null,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(
                'Setujui & Hubungi ${run.selectedStoreIds.length} Toko (G1)',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Agen hanya bertanya harga & stok (belum memesan). Pemesanan final baru dikirim di Langkah 4 setelah kamu setujui.',
              style: tt.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2MarginPage(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        _buildPortionCostCard(context, run),
        const SizedBox(height: 12),
        _buildRescueOptionsCard(context, c, run),
      ],
    );
  }

  Widget _buildPortionCostCard(BuildContext context, ProcurementRun run) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bd = run.breakdown;
    final over = bd.isOverLimit;
    final visualMax =
        math.max(0.60, math.max(bd.maxCostRatio + 0.15, bd.costRatio + 0.05));
    final fillFrac = (bd.costRatio / visualMax).clamp(0.0, 1.0);
    final limitFrac = (bd.maxCostRatio / visualMax).clamp(0.05, 0.95);

    return _SectionCard(
      borderColor: over
          ? cs.error.withValues(alpha: 0.5)
          : cs.primary.withValues(alpha: 0.45),
      borderWidth: 1.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modal per Porsi',
                      style: tt.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(bd.totalCostPerPortion),
                      style: tt.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: over ? cs.error : cs.primary,
                      ),
                    ),
                    Text(
                      'Jual ${formatRupiah(bd.sellPricePerPortion)} • Batas ${formatRupiah(bd.maxAllowedCost)}',
                      style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _PillBadge(
                text: over
                    ? '${formatPercent(bd.costRatio)} • Lewat'
                    : '${formatPercent(bd.costRatio)} • Aman',
                bg: over ? cs.errorContainer : cs.primaryContainer,
                fg: over ? cs.error : cs.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 10,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  Container(
                    height: 10,
                    width: constraints.maxWidth * fillFrac,
                    decoration: BoxDecoration(
                      color: over ? cs.error : cs.primary,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth * limitFrac - 1.5,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 3,
                      color: cs.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                over
                    ? 'Lebih ${formatRupiah(bd.excessPerPortion)}/porsi'
                    : 'Aman di bawah ${(bd.maxCostRatio * 100).round()}%',
                style: tt.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: over ? cs.error : cs.primary,
                ),
              ),
              InkWell(
                onTap: () => setState(
                  () => _marginBreakdownExpanded = !_marginBreakdownExpanded,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Rincian (${bd.items.length})',
                        style: tt.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      Icon(
                        _marginBreakdownExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: cs.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_marginBreakdownExpanded) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  ...bd.items.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              e.key,
                              style: tt.labelMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            formatRupiah(e.value),
                            style: tt.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Bumbu & kemasan', style: tt.labelMedium),
                        Text(
                          formatRupiah(bd.fixedCostPerPortion),
                          style: tt.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRescueOptionsCard(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final over = run.breakdown.isOverLimit;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                over ? 'Solusi Hemat' : 'Opsi Tambahan',
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (run.appliedRescueIds.isNotEmpty)
                Text(
                  '${run.appliedRescueIds.length} dipilih',
                  style: tt.labelSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: run.rescueCombos.map((combo) {
              final active =
                  run.appliedRescueIds.length == combo.optionIds.length &&
                      run.appliedRescueIds.containsAll(combo.optionIds);
              final parts = combo.label.split(':');
              final badge = parts.length == 2 ? parts[0].trim() : 'Paket';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: combo == run.rescueCombos.last ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () => c.applyRescueCombo(combo.optionIds),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? cs.primary
                            : cs.secondaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active
                              ? cs.primary
                              : cs.primary.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              badge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: active ? cs.onPrimary : cs.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            formatPercent(combo.resultingRatio),
                            style: tt.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: active ? cs.onPrimary : cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          ...run.rescueOptions.map((opt) {
            final selected = run.appliedRescueIds.contains(opt.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () => c.toggleRescueOption(opt.id),
                borderRadius: BorderRadius.circular(13),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? cs.primaryContainer.withValues(alpha: 0.65)
                        : cs.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      width: selected ? 1.4 : 1,
                      color: selected
                          ? cs.primary
                          : cs.outline.withValues(alpha: 0.75),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 19,
                        color: selected ? cs.primary : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.title,
                              style: tt.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              opt.savingsPerPortion > 0
                                  ? 'Hemat ${formatRupiah(opt.savingsPerPortion)}/porsi'
                                  : 'Jual jadi ${formatRupiah(opt.newSellPrice)}/porsi',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? cs.primary : cs.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formatPercent(opt.newCostRatio),
                          style: tt.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: selected ? cs.onPrimary : cs.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStep3CheckoutPage(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        _buildGate2Card(context, c, run),
      ],
    );
  }

  Widget _buildGate2Card(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final shareText = _buildShareableChecklist(run, c);

    // Group items by store for clean interactive checklist
    final grouped = <String, List<MapEntry<int, BasketItem>>>{};
    for (var i = 0; i < run.items.length; i++) {
      final item = run.items[i];
      grouped.putIfAbsent(item.storeName, () => []).add(MapEntry(i, item));
    }

    return _SectionCard(
      borderWidth: 1.8,
      borderColor: switch (run.approvalStatus) {
        ApprovalStatus.confirmed => JinawiColors.emeraldPrimary,
        ApprovalStatus.mismatchHeld => cs.error,
        _ => cs.primary.withValues(alpha: 0.5),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 4,
            title: 'Gerbang 2: Pesan Final',
            subtitle: 'Periksa keranjang & total sebelum kirim pesanan final',
            isError: run.approvalStatus == ApprovalStatus.mismatchHeld,
            trailing: _PillBadge(
              text: run.approvalStatus.label,
              bg: run.approvalStatus == ApprovalStatus.mismatchHeld
                  ? cs.errorContainer
                  : cs.primaryContainer,
              fg: run.approvalStatus == ApprovalStatus.mismatchHeld
                  ? cs.error
                  : cs.primary,
            ),
          ),
          const SizedBox(height: 12),

          ...run.items.map((item) {
            final qtyDisplay = DeterministicEngine.formatQtyPlain(
              item.quantityKg,
              item.unitLabel,
            );
            final chosenOpt = item.purchaseOptions
                .where((o) => o.id == item.purchaseOptionId)
                .firstOrNull;

            return Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.fromLTRB(11, 7, 6, 8),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: item.purchaseOptions.length > 1
                      ? cs.primary.withValues(alpha: 0.24)
                      : cs.onSurfaceVariant.withValues(alpha: 0.14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.ingredientName} ($qtyDisplay)',
                              style: tt.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${item.storeName} • ${formatHour(item.deliveryHour)} • Ongkir ${formatRupiah(item.shippingFee)}',
                              style: tt.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatRupiah(item.lineTotalWithShipping),
                        style:
                            tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  if (item.purchaseOptions.length > 1) ...[
                    const SizedBox(height: 5),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: item.purchaseOptions.map((opt) {
                          final isSelected = opt.id == item.purchaseOptionId;
                          final star = opt.isAiRecommended ? ' ★' : '';
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text('${opt.shortLabel}$star'),
                              selected: isSelected,
                              onSelected: (_) {
                                if (!isSelected) {
                                  c.selectPurchaseFormat(
                                    item.ingredientKey,
                                    opt.id,
                                  );
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (chosenOpt != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        chosenOpt.note,
                        style: tt.labelSmall?.copyWith(
                          color: chosenOpt.isAiRecommended
                              ? cs.primary
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            );
          }),

          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Belanja',
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                formatRupiah(run.totalSpend),
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: run.exceedsDailyCap ? cs.error : cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.lock_rounded, size: 13, color: cs.onSurfaceVariant),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Terkunci SHA-256 (${run.cartHash.substring(0, 10)}…) • tidak pernah bayar otomatis',
                  style: tt.labelSmall?.copyWith(fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (run.mismatch != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.gpp_maybe_rounded, color: cs.error),
                      const SizedBox(width: 6),
                      Text(
                        'Konfirmasi Toko Berbeda — Ditahan!',
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${run.mismatch!.storeName} mengonfirmasi ${run.mismatch!.ingredientName} ${formatRupiah(run.mismatch!.confirmedUnitPrice)}/kg (sebelumnya ${formatRupiah(run.mismatch!.expectedUnitPrice)}/kg). Selisih ${formatRupiah(run.mismatch!.deltaRupiah)}.',
                    style: tt.bodySmall?.copyWith(color: cs.onErrorContainer),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => c.resolveMismatch(true),
                          child: const Text('Terima Selisih'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => c.resolveMismatch(false),
                          child: const Text('Batalkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: (run.approvalStatus != ApprovalStatus.confirmed &&
                        run.approvalStatus != ApprovalStatus.cancelled)
                    ? c.approveAndConfirmOrder
                    : null,
                icon: const Icon(Icons.verified_user_rounded),
                label: Text(
                  switch (run.approvalStatus) {
                    ApprovalStatus.confirmed => 'Terkonfirmasi & Tercatat (G2)',
                    ApprovalStatus.cancelled => 'Pesanan Dibatalkan',
                    _ => 'Setujui G2 & Pesan Final',
                  },
                ),
              ),
            ),
            if (run.approvalStatus == ApprovalStatus.draft) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: c.rejectOrder,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                    side: BorderSide(color: cs.error.withValues(alpha: 0.45)),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Tolak / Batalkan Pesanan'),
                ),
              ),
            ],
          ],

          // KARTU NOTA FISIK DAFTAR BELANJA SIAP KIRIM (3 ZONA)
          if (run.approvalStatus == ApprovalStatus.confirmed) ...[
            const SizedBox(height: 14),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF5EA),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: JinawiColors.emeraldPrimary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. HEADER: Judul + Badge Pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'Daftar Belanja Siap Kirim',
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: JinawiColors.emeraldDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: JinawiColors.emeraldPrimary
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              '${_checkedItemIndexes.length}/${run.items.length} selesai',
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: JinawiColors.emeraldPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Info Usaha & Pesanan
                      Text(
                        c.profile.businessName,
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${run.portions} ${run.menuName}',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: _DashedDivider(),
                      ),

                      // 2. BODY: Daftar Toko & Item (Kotak Putih Kontras)
                      ...grouped.entries.map((group) {
                        final delivery =
                            formatHour(group.value.first.value.deliveryHour);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.delivery_dining_rounded,
                                    size: 16,
                                    color: JinawiColors.emeraldPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    group.key,
                                    style: tt.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: JinawiColors.emeraldDark,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 13,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'antar $delivery',
                                    style: tt.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ...group.value.map((itemEntry) {
                                final idx = itemEntry.key;
                                final item = itemEntry.value;
                                final isChecked =
                                    _checkedItemIndexes.contains(idx);
                                final qty = DeterministicEngine.formatQtyPlain(
                                  item.quantityKg,
                                  item.unitLabel,
                                );
                                final shippingNote = item.shippingFee > 0
                                    ? ' • +ongkir ${formatRupiah(item.shippingFee)}'
                                    : '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isChecked
                                          ? JinawiColors.emeraldPrimary
                                              .withValues(alpha: 0.45)
                                          : Colors.black
                                              .withValues(alpha: 0.06),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.03),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      setState(() {
                                        if (isChecked) {
                                          _checkedItemIndexes.remove(idx);
                                        } else {
                                          _checkedItemIndexes.add(idx);
                                        }
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: isChecked,
                                            onChanged: (val) {
                                              setState(() {
                                                if (val == true) {
                                                  _checkedItemIndexes.add(idx);
                                                } else {
                                                  _checkedItemIndexes
                                                      .remove(idx);
                                                }
                                              });
                                            },
                                            visualDensity:
                                                VisualDensity.compact,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.ingredientName,
                                                  style:
                                                      tt.bodyMedium?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: isChecked
                                                        ? cs.onSurfaceVariant
                                                        : cs.onSurface,
                                                    decoration: isChecked
                                                        ? TextDecoration
                                                            .lineThrough
                                                        : null,
                                                  ),
                                                ),
                                                Text(
                                                  '$qty$shippingNote',
                                                  style: tt.labelSmall?.copyWith(
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            formatRupiah(
                                                item.lineTotalWithShipping),
                                            style: tt.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: isChecked
                                                  ? cs.onSurfaceVariant
                                                  : JinawiColors.emeraldDark,
                                              decoration: isChecked
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: _DashedDivider(),
                      ),

                      // 3. FOOTER: Total Kanan-Kiri
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'Total',
                            style: tt.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            formatRupiah(run.totalSpend),
                            style: tt.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: JinawiColors.emeraldDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Kode Keranjang (Monospace) + Tombol Aksi Proporsional
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Kode keranjang: #${run.cartHash.substring(0, 8)}',
                              style: tt.labelSmall?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton.outlined(
                                onPressed: () {
                                  Clipboard.setData(
                                      ClipboardData(text: shareText));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Daftar belanja disalin'),
                                    ),
                                  );
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: BorderSide(
                                    color: JinawiColors.emeraldPrimary
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                icon: const Icon(Icons.content_copy_rounded,
                                    size: 18),
                                tooltip: 'Salin Daftar',
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: () => Share.share(shareText),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                                icon: const Icon(Icons.share_rounded, size: 16),
                                label: const Text('Bagikan'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showToolsSheet(BuildContext context, JinawiController c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final cs = Theme.of(sheetCtx).colorScheme;
            final tt = Theme.of(sheetCtx).textTheme;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.92,
              minChildSize: 0.45,
              builder: (_, scrollCtrl) {
                return ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cs.outline,
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Alat Lanjutan & Log Agen',
                      style:
                          tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),

                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Skenario Uji (Demo)',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: ScenarioType.values.map((s) {
                              return ChoiceChip(
                                label: Text('${s.code}. ${s.title}'),
                                selected: c.selectedScenario == s,
                                onSelected: (_) {
                                  c.selectScenario(s);
                                  setSheetState(() {});
                                  setState(() => _step = 1);
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 6),
                          Text(c.selectedScenario.description,
                              style: tt.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cek Balasan Chat Toko (AI)',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _waReplyCtrl,
                            onChanged: c.updateManualReplyText,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: tr('Tempel balasan chat toko'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: FilledButton(
                              onPressed: c.manualReplyState.isLoading
                                  ? null
                                  : () async {
                                      await c.parseManualReplyWithAi();
                                      setSheetState(() {});
                                    },
                              child: Text(
                                c.manualReplyState.isLoading
                                    ? 'Memeriksa...'
                                    : 'Ekstrak sebagai Data Aman',
                              ),
                            ),
                          ),
                          if (c.manualReplyState.warning != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              c.manualReplyState.warning!,
                              style: tt.bodySmall?.copyWith(color: cs.error),
                            ),
                          ],
                          if (c.manualReplyState.summary != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              c.manualReplyState.summary!,
                              style: tt.bodySmall?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Log Kerja Agen (${c.traceSteps.length} langkah)',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          ...c.traceSteps.map((step) => _TraceStepTile(step)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final double borderWidth;

  const _SectionCard({
    required this.child,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor ?? cs.outline.withValues(alpha: 0.85),
          width: borderWidth,
        ),
      ),
      child: child,
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int number;
  final String title;
  final String subtitle;
  final bool isError;
  final Widget? trailing;

  const _StepHeader({
    required this.number,
    required this.title,
    required this.subtitle,
    this.isError = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: isError ? cs.errorContainer : cs.primaryContainer,
          child: Text(
            '$number',
            style: tt.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: isError ? cs.error : cs.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              Text(subtitle, style: tt.bodySmall),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _PillBadge({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: fg,
            ),
      ),
    );
  }
}

class _MiniQtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniQtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cs.outline.withValues(alpha: 0.7)),
        ),
        child: Icon(icon, size: 14, color: cs.primary),
      ),
    );
  }
}

class _TraceStepTile extends StatelessWidget {
  final AgentTraceStep step;
  const _TraceStepTile(this.step);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final icon = switch (step.status) {
      TraceStatus.ok => Icons.check_circle_rounded,
      TraceStatus.warn => Icons.warning_rounded,
      TraceStatus.blocked => Icons.block_rounded,
      TraceStatus.needsApproval => Icons.lock_rounded,
    };
    final color = switch (step.status) {
      TraceStatus.ok => cs.primary,
      TraceStatus.warn => const Color(0xFF9C6D00),
      TraceStatus.blocked => cs.error,
      TraceStatus.needsApproval => cs.primary,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        step.toolName,
                        style: tt.labelMedium?.copyWith(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${step.level.label} • ${step.timestamp}',
                      style: tt.labelSmall,
                    ),
                  ],
                ),
                Text(step.summary,
                    style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(step.detail, style: tt.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount =
            (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1.2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: JinawiColors.emeraldPrimary.withValues(alpha: 0.25),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}