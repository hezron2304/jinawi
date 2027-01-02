import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class AgentWorkflowScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onBack;

  const AgentWorkflowScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  @override
  State<AgentWorkflowScreen> createState() => _AgentWorkflowScreenState();
}

class _AgentWorkflowScreenState extends State<AgentWorkflowScreen> {
  late final TextEditingController _promptCtrl;
  late final TextEditingController _waReplyCtrl;
  final TextEditingController _postOrderReplyCtrl = TextEditingController();

  /// 0 = Pesanan & Bahan, 1 = Toko (G1), 2 = Margin, 3 = Pesan Final (G2)
  int _step = 0;
  bool _marginBreakdownExpanded = false;
  bool _storeChoiceConfirmed = false;
  bool _marginReviewed = false;
  bool _editingPrompt = false;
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
    _postOrderReplyCtrl.dispose();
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
    if (!c.deliveryTimeConfirmedByUser || !c.activeMenuHasCustomSellPrice) {
      return false;
    }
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

  Future<void> _handleRunAnalysis(JinawiController c) async {
    FocusScope.of(context).unfocus();
    await c.runProcurementFromPrompt(_promptCtrl.text);
  }

  void _showNegotiationFinishedDialog(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final storeTotals = <String, int>{};
    for (final it in run.items) {
      storeTotals[it.storeName] =
          (storeTotals[it.storeName] ?? 0) + it.lineTotalWithShipping;
    }
    final storeNames = storeTotals.keys.toList();
    final recNote = storeNames.length > 1
        ? 'Kami merekomendasikan kombinasi pembelian dari ${storeNames.join(' dan ')} untuk harga terbaik.'
        : (storeNames.isNotEmpty
            ? 'Kami merekomendasikan pembelian dari ${storeNames.first} untuk harga terbaik.'
            : 'Penawaran terbaik siap Anda tinjau.');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        contentPadding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFE7F5EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: JinawiColors.emeraldPrimary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Negosiasi Selesai!',
                textAlign: TextAlign.center,
                style: tt.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Berikut hasil penawaran dari beberapa toko untuk pesanan Anda:',
                textAlign: TextAlign.center,
                style: tt.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F6EE),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: JinawiColors.emeraldPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Rekomendasi Terbaik',
                      style: tt.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: JinawiColors.emeraldDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ...storeTotals.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        size: 20,
                        color: JinawiColors.emeraldPrimary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formatRupiah(entry.value),
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Divider(
                height: 1,
                color: cs.outline.withValues(alpha: 0.25),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Belanja',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formatRupiah(run.totalSpend),
                              style: tt.bodyMedium?.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      VerticalDivider(
                        width: 20,
                        color: cs.outline.withValues(alpha: 0.3),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Modal / Porsi',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formatRupiah(run.breakdown.totalCostPerPortion),
                              style: tt.bodyMedium?.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: JinawiColors.emeraldDark,
                              ),
                            ),
                            Text(
                              '(${formatPercent(run.breakdown.costRatio)})',
                              style: tt.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: run.breakdown.isOverLimit
                                    ? cs.error
                                    : JinawiColors.emeraldPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(
                height: 1,
                color: cs.outline.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F5F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        recNote,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ],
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
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text(
                    'Lihat Rincian Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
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
      0 => 'Kelola pesanan Anda',
      1 => 'Pilih toko & negosiasi harga',
      2 => 'Cek modal & solusi hemat',
      _ => 'Konfirmasi Pesanan',
    };

    return Scaffold(
      backgroundColor: cs.surface,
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
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(labels.length * 2 - 1, (rawIdx) {
          if (rawIdx.isOdd) {
            final leftStep = rawIdx ~/ 2;
            final completed = leftStep < _step;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 11),
                height: 1.5,
                color: completed
                    ? JinawiColors.emeraldPrimary
                    : cs.outline.withValues(alpha: 0.35),
              ),
            );
          }

          final idx = rawIdx ~/ 2;
          final isCurrent = _step == idx;
          final unlocked = _canAccessStep(idx, c);
          final isDone = idx < _step && unlocked;

          return GestureDetector(
            onTap: unlocked ? () => setState(() => _step = idx) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isCurrent || isDone)
                        ? JinawiColors.emeraldPrimary
                        : cs.surface,
                    border: Border.all(
                      color: (isCurrent || isDone)
                          ? JinawiColors.emeraldPrimary
                          : cs.outline.withValues(alpha: 0.48),
                      width: 1.3,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : Text(
                          '${idx + 1}',
                          style: tt.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: isCurrent
                                ? Colors.white
                                : cs.onSurfaceVariant,
                          ),
                        ),
                ),
                const SizedBox(height: 5),
                Text(
                  labels[idx],
                  style: tt.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: (isCurrent || isDone)
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: (isCurrent || isDone)
                        ? JinawiColors.emeraldPrimary
                        : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }),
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

    // Step 1 (Toko): during active negotiation with 0 replies, keep clean like Image 3
    if (_step == 1 &&
        run.gate1Approved &&
        run.activeChannelCode == 'telegram' &&
        !c.liveNegotiationFinished &&
        c.liveReplyCount == 0) {
      return const SizedBox.shrink();
    }

    String? primaryLabel;
    IconData? primaryIcon;
    VoidCallback? onPrimary;

    String? secondaryLabel;
    IconData? secondaryIcon;
    VoidCallback? onSecondary;

    if (_step == 1) {
      if (!run.gate1Approved) {
        primaryLabel = 'Hubungi Toko';
        onPrimary = run.selectedStoreIds.isNotEmpty
            ? c.approveGate1AndChatStores
            : null;
      } else {
        primaryLabel = 'Setujui';
        onPrimary = () {
          if (run.activeChannelCode == 'telegram' &&
              !c.liveNegotiationFinished) {
            c.stopTelegramPolling();
          }
          setState(() {
            _storeChoiceConfirmed = true;
            _step = 2;
          });
        };
      }
    } else if (_step == 2) {
      primaryLabel = 'Setujui Solusi';
      onPrimary = () => setState(() {
            _marginReviewed = true;
            _step = 3;
          });
    } else if (_step == 3) {
      if (run.approvalStatus == ApprovalStatus.confirmed) {
        if (!c.isOrderReceived) {
          final allItemsChecked = c.areAllOrderItemsReceived;
          primaryLabel = 'Pesanan Selesai';
          primaryIcon = Icons.check_circle_rounded;
          onPrimary = allItemsChecked ? c.markOrderReceivedByUser : null;

          secondaryLabel = 'Chat / Kendala Pesanan';
          secondaryIcon = Icons.chat_bubble_outline_rounded;
          onSecondary = () => _showPostOrderChatSheet(context, c);
        } else {
          primaryLabel = 'Buat Pesanan Baru';
          primaryIcon = Icons.add_rounded;
          onPrimary = () {
            c.resetFlow();
            setState(() {
              _step = 0;
              _editingPrompt = false;
              _storeChoiceConfirmed = false;
              _marginReviewed = false;
              _checkedItemIndexes.clear();
            });
          };
        }
      } else if (run.mismatch == null &&
          run.approvalStatus != ApprovalStatus.cancelled) {
        primaryLabel = 'Setujui & Konfirmasi Pesanan';
        primaryIcon = Icons.check_circle_rounded;
        onPrimary = c.approveAndConfirmOrder;

        secondaryLabel = 'Kembali';
        secondaryIcon = Icons.arrow_back_rounded;
        onSecondary = () => setState(() => _step -= 1);
      }
    }

    if (primaryLabel == null && secondaryLabel == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(16, bottomPad + 8)),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (primaryLabel != null)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: primaryIcon != null
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: JinawiColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFE5E9EE),
                        disabledForegroundColor: const Color(0xFF94A3B8),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: onPrimary,
                      icon: Icon(primaryIcon, size: 19),
                      label: Text(
                        primaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    )
                  : FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: JinawiColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFE5E9EE),
                        disabledForegroundColor: const Color(0xFF94A3B8),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: onPrimary,
                      child: Text(
                        primaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
            ),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: JinawiColors.emeraldDark,
                  side: const BorderSide(
                    color: JinawiColors.emeraldPrimary,
                    width: 1.3,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: onSecondary,
                icon: Icon(secondaryIcon, size: 18),
                label: Text(
                  secondaryLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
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
    final hasDrafted = c.hasUserRunAgent && c.editableNeeds.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        if (!hasDrafted || _editingPrompt) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8FA),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tulis Pesananmu',
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    PopupMenuButton<Recipe>(
                      onSelected: (recipe) {
                        final sample = '50 porsi ${recipe.menuName}';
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
                          color: const Color(0xFFE7F5EC),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              size: 14,
                              color: JinawiColors.emeraldPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Menu Tersimpan',
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: JinawiColors.emeraldDark,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: JinawiColors.emeraldDark,
                            ),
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
                        tr('Contoh: 50 porsi pecel lele, kirim jam 09.00'),
                    filled: true,
                    fillColor: cs.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: cs.outline.withValues(alpha: 0.35),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: cs.outline.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: JinawiColors.emeraldPrimary,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: c.isAgentRunning
                        ? null
                        : () {
                            setState(() => _editingPrompt = false);
                            _handleRunAnalysis(c);
                          },
                    icon: c.isAgentRunning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome_rounded, size: 19),
                    label: Text(
                      c.isAgentRunning
                          ? 'Jinawi AI sedang bekerja...'
                          : 'Cari Harga & Hitung Margin',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (c.isAgentRunning) ...[
          const SizedBox(height: 16),
          _buildAiWorkingCard(context),
        ] else if (hasDrafted) ...[
          if (_editingPrompt) const SizedBox(height: 16),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Clean summary pill card matching Image 1
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        run != null
                            ? '${run.portions} porsi ${run.menuName}'
                            : 'Daftar Bahan Dibutuhkan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        run != null
                            ? '${c.editableNeeds.length} bahan • ${c.deliveryScheduleLabel(run.deadlineHour)}'
                            : '${c.editableNeeds.length} bahan',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(
                  width: 24,
                  color: cs.outline.withValues(alpha: 0.35),
                ),
                InkWell(
                  onTap: () => setState(() => _editingPrompt = !_editingPrompt),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ubah',
                          style: tt.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JinawiColors.emeraldPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: JinawiColors.emeraldPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (run != null) ...[
          // Card 1: Jam Pengiriman (matching mockup!)
          _buildStep1RequirementCard(
            context: context,
            icon: Icons.schedule_rounded,
            label: 'Jam Pengiriman',
            valueText: c.deliveryTimeConfirmedByUser
                ? c.deliveryScheduleLabel(run.deadlineHour)
                : 'Belum diatur',
            isSet: c.deliveryTimeConfirmedByUser,
            badgeText: c.deliveryTimeConfirmedByUser ? 'Terjadwal' : 'Wajib diisi',
            noteIcon: Icons.calendar_today_outlined,
            noteText: c.deliveryTimeConfirmedByUser
                ? (run.deadlineHour <= 0.1
                    ? 'Jadwal kirim fleksibel sesuai toko.'
                    : 'Pengiriman maksimal ${formatHour(run.deadlineHour)}.')
                : 'Pilih jam kirim atau fleksibel sebelum lanjut.',
            actionLabel:
                c.deliveryTimeConfirmedByUser ? 'Ubah Jadwal' : 'Atur Jadwal',
            onAction: () => _showDeliveryTimeSheet(context, c, run.deadlineHour),
          ),
          const SizedBox(height: 10),
          // Card 2: Harga Jual (matching mockup!)
          _buildStep1RequirementCard(
            context: context,
            icon: Icons.local_offer_outlined,
            label: 'Harga Jual',
            valueText: c.activeMenuHasCustomSellPrice
                ? formatRupiah(run.breakdown.sellPricePerPortion)
                    .replaceFirst('Rp', 'Rp ')
                : 'Belum diatur',
            valueSuffix: c.activeMenuHasCustomSellPrice ? '/porsi' : null,
            isSet: c.activeMenuHasCustomSellPrice,
            badgeText:
                c.activeMenuHasCustomSellPrice ? 'Per Porsi' : 'Wajib diisi',
            noteIcon: Icons.info_outline_rounded,
            noteText: c.activeMenuHasCustomSellPrice
                ? 'Harga ini digunakan untuk hitung margin.'
                : 'Wajib diisi untuk menu baru agar margin akurat.',
            actionLabel:
                c.activeMenuHasCustomSellPrice ? 'Ubah Harga' : 'Atur Harga',
            onAction: () => _showSellPriceSheet(
              context,
              c,
              run.breakdown.sellPricePerPortion,
              run.menuName,
            ),
          ),
        ],
        const SizedBox(height: 18),

        // Detail Pesanan header + Tambah
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Detail Pesanan',
              style: tt.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddIngredientDialog(context, c),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Tambah'),
              style: TextButton.styleFrom(
                foregroundColor: JinawiColors.emeraldPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Clean hairline-divided ingredient list matching Image 1
        ...List.generate(c.editableNeeds.length, (i) {
          final item = c.editableNeeds[i];
          final qtyLabel = item.quantityKg == item.quantityKg.roundToDouble()
              ? item.quantityKg.round().toString()
              : item.quantityKg.toStringAsFixed(1).replaceAll('.', ',');

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: item.selected,
                        onChanged: (_) => c.toggleEditableNeed(item.key),
                        activeColor: JinawiColors.emeraldPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration:
                              item.selected ? null : TextDecoration.lineThrough,
                          color: item.selected
                              ? cs.onSurface
                              : cs.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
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
                      SizedBox(
                        width: 44,
                        child: Text(
                          qtyLabel,
                          textAlign: TextAlign.center,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _MiniQtyButton(
                        icon: Icons.add_rounded,
                        onTap: () => c.updateEditableNeedQty(
                          item.key,
                          item.quantityKg + 0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 22,
                        child: Text(
                          'kg',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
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
              ),
              Divider(
                height: 1,
                thickness: 0.7,
                color: cs.outline.withValues(alpha: 0.22),
              ),
            ],
          );
        }),
        const SizedBox(height: 18),

        // Soft grey info card matching Image 1
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_rounded,
                size: 20,
                color: cs.onSurfaceVariant.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perlu Diketahui',
                      style: tt.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Jumlah bahan bisa diubah sebelum pesanan dikirim ke toko.',
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!c.deliveryTimeConfirmedByUser || !c.activeMenuHasCustomSellPrice)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Color(0xFF9A6700),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    !c.deliveryTimeConfirmedByUser &&
                            !c.activeMenuHasCustomSellPrice
                        ? 'Atur jam pengiriman dan harga jual menu dulu sebelum lanjut.'
                        : !c.deliveryTimeConfirmedByUser
                            ? 'Atur jam pengiriman dulu sebelum lanjut.'
                            : 'Atur harga jual menu baru ini dulu sebelum lanjut.',
                    style: tt.labelSmall?.copyWith(
                      color: const Color(0xFF7A5600),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Primary pill CTA (locked until jam pengiriman & harga jual are set)
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: JinawiColors.emeraldPrimary,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            onPressed: (selectedCount > 0 &&
                    c.deliveryTimeConfirmedByUser &&
                    c.activeMenuHasCustomSellPrice)
                ? () {
                    if (c.confirmEditableNeeds()) {
                      setState(() => _step = 1);
                    }
                  }
                : null,
            child: const Text(
              'Lanjut ke Pilih Toko',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep1RequirementCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String valueText,
    String? valueSuffix,
    required bool isSet,
    required String badgeText,
    required IconData noteIcon,
    required String noteText,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cardBg = isSet ? const Color(0xFFF3FAF5) : const Color(0xFFFFFAF0);
    final borderClr = isSet
        ? JinawiColors.emeraldPrimary.withValues(alpha: 0.22)
        : JinawiColors.goldTertiary.withValues(alpha: 0.5);
    final accent =
        isSet ? JinawiColors.emeraldPrimary : const Color(0xFF9A6700);
    final badgeBg = isSet ? const Color(0xFFDEF3E5) : const Color(0xFFFFEFC7);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderClr),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 22, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: label + value on left, status badge on right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: Text(
                                  valueText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14.5,
                                    color: isSet
                                        ? cs.onSurface
                                        : const Color(0xFF7A5600),
                                  ),
                                ),
                              ),
                              if (valueSuffix != null) ...[
                                const SizedBox(width: 3),
                                Text(
                                  valueSuffix,
                                  style: tt.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSet
                                ? Icons.check_circle_rounded
                                : Icons.priority_high_rounded,
                            size: 12,
                            color: accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            badgeText,
                            style: tt.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                // Bottom row: aligned flush with label/value above, compact action pill matching badge size
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(noteIcon, size: 13, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        noteText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onAction,
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              actionLabel,
                              style: tt.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 1),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 13,
                              color: accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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
    final isTelegramLive = run.activeChannelCode == 'telegram';

    // STATE A: Pilih Toko (clean — tanpa duplikat "50 porsi & Ubah")
    if (!run.gate1Approved) {
      final distinctStores = c.subscribedStores;
      final needsSummary = run.needs
          .map((n) => '${n.name} (${formatKg(n.quantityKg)})')
          .join(', ');
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pilih Toko',
                  style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showQuickAddStoreSheet(context, c),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Tambah Toko'),
                style: TextButton.styleFrom(
                  foregroundColor: JinawiColors.emeraldPrimary,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pilih toko yang akan dihubungi agen untuk menanyakan harga dan stok bahan:',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (needsSummary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F5F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.shopping_basket_outlined,
                      size: 16,
                      color: JinawiColors.emeraldPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      needsSummary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          ...distinctStores.map((store) {
            final selected = run.selectedStoreIds.contains(store.id);
            final hasRealHistory = c.orderHistory.any(
              (o) =>
                  o.status == ApprovalStatus.confirmed &&
                  o.storesSummary
                      .toLowerCase()
                      .contains(store.name.toLowerCase()),
            );
            final isLiveChatId =
                RegExp(r'^-?\d{6,}$').hasMatch(store.phoneWa.trim());
            final badgeText = hasRealHistory
                ? 'Rekomendasi'
                : (isLiveChatId ? 'Telegram Live' : 'Toko Langganan');
            final highlightBadge = hasRealHistory || isLiveChatId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => c.toggleStoreForGate1(store.id),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFF0FAF3) : cs.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? JinawiColors.emeraldPrimary
                          : cs.outline.withValues(alpha: 0.35),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected
                              ? JinawiColors.emeraldPrimary
                              : cs.onSurfaceVariant.withValues(alpha: 0.55),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.name,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: cs.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${run.deadlineHour <= 0.1 ? 'Jadwal fleksibel' : 'Est. sebelum ${formatHour(run.deadlineHour)}'}${store.note.isNotEmpty ? ' • ${store.note}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: highlightBadge
                                    ? const Color(0xFFE1F3E7)
                                    : const Color(0xFFF1F3F6),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                badgeText,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: highlightBadge
                                      ? JinawiColors.emeraldDark
                                      : cs.onSurfaceVariant,
                                ),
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
          }),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F5F8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_rounded,
                  size: 19,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi',
                        style: tt.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Agen akan menghubungi toko yang dipilih untuk menanyakan harga dan stok (belum memesan).',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // STATE B: Sedang Negosiasi Harga (menampilkan daftar bahan, bukan porsi)
    if (isTelegramLive && !c.liveNegotiationFinished) {
      final selectedIds = run.selectedStoreIds.toList();
      final ingredientsList = run.needs
          .map((n) => '${n.name} (${formatKg(n.quantityKg)})')
          .join(', ');
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF8F2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_basket_rounded,
                  color: JinawiColors.emeraldPrimary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${run.needs.length} Bahan Dinegosiasikan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ingredientsList.isNotEmpty
                            ? ingredientsList
                            : c.deliveryScheduleLabel(run.deadlineHour),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: c.isCheckingTelegram
                      ? null
                      : () => c.pollTelegramRepliesNow(silent: false),
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: const Text('Cek'),
                  style: TextButton.styleFrom(
                    foregroundColor: JinawiColors.emeraldPrimary,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: SizedBox(
              width: 72,
              height: 72,
              child: CircularProgressIndicator(
                strokeWidth: 5.5,
                color: JinawiColors.emeraldPrimary,
                backgroundColor: const Color(0xFFDCEEE2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Sedang Negosiasi Harga',
            textAlign: TextAlign.center,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Agen sedang menghubungi beberapa toko untuk mendapatkan harga terbaik.',
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Toko yang sedang dihubungi',
                  style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                ...selectedIds.map((sid) {
                  final storeName = c.subscribedStores
                          .where((s) => s.id == sid)
                          .firstOrNull
                          ?.name ??
                      sid;
                  final hasReply = run.chatTranscript
                      .any((m) => m.storeId == sid && !m.fromAgent);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          size: 20,
                          color: JinawiColors.emeraldPrimary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            storeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hasReply
                                ? const Color(0xFFE5F6EB)
                                : const Color(0xFFF1F4F8),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            hasReply ? '• Sedang Diskusi' : 'Menunggu',
                            style: tt.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: hasReply
                                  ? JinawiColors.emeraldPrimary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                Divider(color: cs.outline.withValues(alpha: 0.22)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kami akan merekomendasikan pilihan terbaik setelah semua toko memberikan penawaran.',
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF8F2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  color: JinawiColors.emeraldDark,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimasi waktu proses',
                      style: tt.labelSmall?.copyWith(
                        color: JinawiColors.emeraldDark,
                      ),
                    ),
                    Text(
                      '1 – 3 menit',
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: JinawiColors.emeraldDark,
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

    // STATE C: Negosiasi Selesai & Rekomendasi Agen (Image 5)
    final groupedByStore = <String, List<BasketItem>>{};
    for (final it in run.items) {
      groupedByStore.putIfAbsent(it.storeId, () => []).add(it);
    }
    final recStoreNames = run.items.map((e) => e.storeName).toSet().toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        // Top soft-mint Negosiasi Selesai banner + Rekomendasi Agen card (Image 5)
        Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: const Color(0xFFEFF8F2),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: JinawiColors.emeraldPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Negosiasi Selesai!',
                            style: tt.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Berikut detail hasil penawaran dari toko-toko untuk pesanan Anda:',
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: JinawiColors.emeraldPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Rekomendasi Agen',
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recStoreNames.length > 1
                          ? 'Kombinasi terbaik dari ${recStoreNames.length} toko untuk harga paling hemat.'
                          : 'Pilihan terbaik untuk harga paling hemat & tepat waktu.',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...groupedByStore.entries.map((entry) {
                      final items = entry.value;
                      final storeName = items.first.storeName;
                      final sub = items.fold<int>(
                        0,
                        (sum, e) => sum + e.lineTotalWithShipping,
                      );
                      final shipFee = items.fold<int>(
                        0,
                        (sum, e) => sum + e.shippingFee,
                      );
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: JinawiColors.emeraldPrimary
                                .withValues(alpha: 0.32),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.storefront_rounded,
                                  size: 20,
                                  color: JinawiColors.emeraldPrimary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    storeName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatRupiah(sub),
                                  style: tt.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: JinawiColors.emeraldDark,
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              height: 16,
                              color: cs.outline.withValues(alpha: 0.2),
                            ),
                            ...items.map((it) {
                              final qty = DeterministicEngine.formatQtyPlain(
                                it.quantityKg,
                                it.unitLabel,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${it.ingredientName} • $qty',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.bodySmall?.copyWith(
                                          color: cs.onSurface,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '${formatRupiah(it.unitPrice)}/${it.unitLabel}',
                                      style: tt.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            if (shipFee > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Ongkir',
                                      style: tt.labelSmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      formatRupiah(shipFee),
                                      style: tt.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF8F2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Estimasi Belanja',
                            style: tt.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            formatRupiah(run.totalSpend),
                            style: tt.bodyLarge?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: JinawiColors.emeraldDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_rounded,
                size: 19,
                color: cs.onSurfaceVariant.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  recStoreNames.length > 1
                      ? 'Kami merekomendasikan kombinasi ${recStoreNames.join(' dan ')} untuk harga terbaik dan pengiriman optimal.'
                      : 'Kami merekomendasikan ${recStoreNames.isNotEmpty ? recStoreNames.first : 'toko terpilih'} untuk harga terbaik dan pengiriman optimal.',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.38,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
            Divider(
              height: 1,
              color: cs.outline.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 8),
            Column(
              children: [
                ...bd.items.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            e.key,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          formatRupiah(e.value),
                          style: tt.bodySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bumbu & kemasan',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatRupiah(bd.fixedCostPerPortion),
                        style: tt.bodySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              over ? 'Solusi Hemat' : 'Opsi Tambahan',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (run.appliedRescueIds.isNotEmpty)
              Text(
                '${run.appliedRescueIds.length} dipilih',
                style: tt.labelSmall?.copyWith(
                  color: JinawiColors.emeraldPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ...List.generate(run.rescueOptions.length, (i) {
          final opt = run.rescueOptions[i];
          final selected = run.appliedRescueIds.contains(opt.id);
          return Column(
            children: [
              InkWell(
                onTap: () => c.toggleRescueOption(opt.id),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: selected
                            ? JinawiColors.emeraldPrimary
                            : cs.onSurfaceVariant.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.title,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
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
                      const SizedBox(width: 8),
                      Text(
                        formatPercent(opt.newCostRatio),
                        style: tt.labelLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: JinawiColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (i < run.rescueOptions.length - 1)
                Divider(
                  height: 1,
                  color: cs.outline.withValues(alpha: 0.16),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildStep3CheckoutPage(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final grouped = <String, List<MapEntry<int, BasketItem>>>{};
    for (var i = 0; i < run.items.length; i++) {
      final item = run.items[i];
      grouped.putIfAbsent(item.storeName, () => []).add(MapEntry(i, item));
    }
    final isConfirmed = run.approvalStatus == ApprovalStatus.confirmed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (run.mismatch != null) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(18),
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
                        fontWeight: FontWeight.w800,
                        color: cs.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${run.mismatch!.storeName} mengonfirmasi ${run.mismatch!.ingredientName} ${formatRupiah(run.mismatch!.confirmedUnitPrice)}/kg (sebelumnya ${formatRupiah(run.mismatch!.expectedUnitPrice)}/kg).',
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
          ),
        ],

        // Clean Ringkasan Pesanan + Detail Pesanan per Toko card (Image 7)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: JinawiColors.emeraldPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Ringkasan Pesanan',
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Estimasi Belanja',
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatRupiah(run.totalSpend),
                    style: tt.bodyLarge?.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: JinawiColors.emeraldDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F5F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: JinawiColors.emeraldPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alamat Pengiriman',
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.profile.fullDeliveryAddress,
                            style: tt.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isConfirmed)
                      InkWell(
                        onTap: () => _showQuickEditAddressSheet(context, c),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            'Ubah',
                            style: tt.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: JinawiColors.emeraldPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: cs.outline.withValues(alpha: 0.22)),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.storefront_rounded,
                    size: 20,
                    color: JinawiColors.emeraldPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Detail Pesanan per Toko',
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...grouped.entries.map((entry) {
                final storeName = entry.key;
                final storeItems = entry.value;
                final storeId = storeItems.first.value.storeId;
                final checkedCount = storeItems
                    .where((e) => c.receivedItemIndexes.contains(e.key))
                    .length;
                final allChecked = checkedCount == storeItems.length;
                final hasPartial =
                    isConfirmed &&
                    !c.isOrderReceived &&
                    checkedCount > 0 &&
                    !allChecked;
                final missingCount = storeItems.length - checkedCount;
                final storeDone =
                    allChecked || c.receivedStoreIds.contains(storeId);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: storeDone
                          ? JinawiColors.emeraldPrimary.withValues(alpha: 0.45)
                          : cs.outline.withValues(alpha: 0.25),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        color: const Color(0xFFEFF8F2),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              size: 19,
                              color: JinawiColors.emeraldPrimary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                storeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isConfirmed && !c.isOrderReceived && !storeDone)
                              InkWell(
                                onTap: () =>
                                    c.markAllStoreItemsReceived(storeId),
                                borderRadius: BorderRadius.circular(50),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(
                                      color: JinawiColors.emeraldPrimary
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Text(
                                    'Semua diterima',
                                    style: tt.labelSmall?.copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: JinawiColors.emeraldPrimary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: storeDone
                                      ? const Color(0xFFDDF3E4)
                                      : const Color(0xFFEBF0F7),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  storeDone ? '✓ Diterima' : 'Menunggu',
                                  style: tt.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: storeDone
                                        ? JinawiColors.emeraldPrimary
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      ...storeItems.map((pair) {
                        final idx = pair.key;
                        final item = pair.value;
                        final checked = c.receivedItemIndexes.contains(idx);
                        final qty = DeterministicEngine.formatQtyPlain(
                          item.quantityKg,
                          item.unitLabel,
                        );
                        final canToggle =
                            isConfirmed && !c.isOrderReceived && !storeDone;
                        return InkWell(
                          onTap: canToggle
                              ? () => c.toggleOrderItemReceived(idx)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: checked,
                                    activeColor: JinawiColors.emeraldPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    onChanged: canToggle
                                        ? (_) => c.toggleOrderItemReceived(idx)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.ingredientName} ($qty)',
                                        style: tt.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '$qty × ${formatRupiah(item.unitPrice)}/${item.unitLabel}',
                                        style: tt.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  formatRupiah(item.lineTotalWithShipping),
                                  style: tt.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      if (hasPartial)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8EB),
                            border: Border(
                              top: BorderSide(
                                color: cs.outline.withValues(alpha: 0.16),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Baru $checkedCount/${storeItems.length} diterima ($missingCount belum)',
                                  style: tt.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF9A5B00),
                                  ),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () =>
                                    c.askStoreAboutMissingItems(storeId),
                                child: Text(
                                  'Tanya Toko',
                                  style: tt.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: JinawiColors.emeraldPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        if (isConfirmed && c.postOrderStatusNote != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: c.liveAgentEventIsAlert
                  ? cs.errorContainer.withValues(alpha: 0.7)
                  : const Color(0xFFEFF8F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: c.liveAgentEventIsAlert
                    ? cs.error.withValues(alpha: 0.35)
                    : JinawiColors.emeraldPrimary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  c.liveAgentEventIsAlert
                      ? Icons.warning_amber_rounded
                      : Icons.support_agent_rounded,
                  size: 19,
                  color: c.liveAgentEventIsAlert
                      ? cs.error
                      : JinawiColors.emeraldPrimary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    c.postOrderStatusNote!,
                    style: tt.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_rounded,
                size: 19,
                color: cs.onSurfaceVariant.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Konfirmasi penerimaan barang dilakukan setelah barang diterima di lokasi. SHA-256 #${run.cartHash.substring(0, 8)} • tidak pernah bayar otomatis.',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.38,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showPostOrderChatSheet(BuildContext context, JinawiController c) {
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
        final cs = Theme.of(sheetCtx).colorScheme;
        final tt = Theme.of(sheetCtx).textTheme;
        final kb = MediaQuery.of(sheetCtx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, kb + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: cs.outline.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
              Text(
                'Chat & Instruksi ke Agen',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Ketik bebas (mis. "gak papa telat dikit", "susu kental pindah ke Toko Jaya aja", atau "apel kurang 0,5 kg"). Agen akan memahami maksud Anda & langsung menindaklanjuti.',
                style: tt.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _postOrderReplyCtrl,
                      autofocus: true,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (val) {
                        final txt = val.trim();
                        if (txt.isEmpty) return;
                        _postOrderReplyCtrl.clear();
                        Navigator.of(sheetCtx).pop();
                        c.reportDeliveryIssueToStore(issueText: txt);
                      },
                      decoration: InputDecoration(
                        hintText: tr('Tulis balasan / instruksi ke agen...'),
                        filled: true,
                        fillColor: const Color(0xFFF3F5F8),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: JinawiColors.emeraldPrimary,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () {
                        final txt = _postOrderReplyCtrl.text.trim();
                        if (txt.isEmpty) return;
                        _postOrderReplyCtrl.clear();
                        Navigator.of(sheetCtx).pop();
                        c.reportDeliveryIssueToStore(issueText: txt);
                      },
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSellPriceSheet(
    BuildContext context,
    JinawiController c,
    int currentPrice,
    String menuName,
  ) {
    final priceCtrl = TextEditingController(text: currentPrice.toString());
    const presets = [8000, 10000, 12000, 15000, 18000, 20000, 25000, 30000];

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
        final tt = Theme.of(sheetCtx).textTheme;
        final cs = Theme.of(sheetCtx).colorScheme;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, kb + 22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.sell_outlined,
                      color: JinawiColors.emeraldPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Atur Harga Jual Menu',
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Tentukan harga jual per porsi untuk $menuName agar agen bisa menghitung untung/rugi dan solusi hemat dengan akurat.',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: tr('Harga Jual / Porsi (Rp)'),
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets.map((p) {
                    return ActionChip(
                      label: Text(formatRupiah(p)),
                      onPressed: () {
                        priceCtrl.text = p.toString();
                      },
                    );
                  }).toList(),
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
                      final parsed = int.tryParse(
                        priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                      );
                      if (parsed == null || parsed < 1000) return;
                      c.updateActiveMenuSellPrice(parsed);
                      Navigator.pop(sheetCtx);
                    },
                    child: const Text(
                      'Simpan Harga Jual',
                      style: TextStyle(fontWeight: FontWeight.w700),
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

  void _showDeliveryTimeSheet(
    BuildContext context,
    JinawiController c,
    double currentHour,
  ) {
    final presets = <(String, double)>[
      ('Fleksibel (sesuai jadwal toko)', 0.0),
      ('Sebelum 07.00', 7.0),
      ('Sebelum 08.00', 8.0),
      ('Sebelum 09.00', 9.0),
      ('Sebelum 10.00', 10.0),
      ('Sebelum 12.00', 12.0),
      ('Sebelum 15.00', 15.0),
      ('Sebelum 17.00', 17.0),
    ];

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        final tt = Theme.of(sheetCtx).textTheme;
        final cs = Theme.of(sheetCtx).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: JinawiColors.emeraldPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Atur Jam Pengiriman',
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Pilih jam pengiriman yang sesuai kebutuhan usahamu, atau biarkan fleksibel mengikuti jadwal toko.',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets.map((p) {
                    final selected = (p.$2 <= 0.1 && currentHour <= 0.1) ||
                        (p.$2 > 0.1 && (currentHour - p.$2).abs() < 0.05);
                    return ChoiceChip(
                      label: Text(p.$1),
                      selected: selected,
                      selectedColor: const Color(0xFFE7F5EC),
                      onSelected: (_) {
                        c.updateActiveDeadlineHour(p.$2);
                        Navigator.pop(sheetCtx);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      final initial = currentHour > 0.1
                          ? TimeOfDay(
                              hour: currentHour.floor().clamp(0, 23),
                              minute: ((currentHour - currentHour.floor()) * 60)
                                  .round()
                                  .clamp(0, 59),
                            )
                          : const TimeOfDay(hour: 9, minute: 0);
                      Navigator.pop(sheetCtx);
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: initial,
                      );
                      if (picked != null) {
                        c.updateActiveDeadlineHour(
                          picked.hour + picked.minute / 60.0,
                        );
                      }
                    },
                    icon: const Icon(Icons.access_time_rounded, size: 18),
                    label: const Text('Pilih Jam Sendiri'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showQuickEditAddressSheet(BuildContext context, JinawiController c) {
    final addrCtrl = TextEditingController(text: c.profile.deliveryAddress);
    final districtCtrl = TextEditingController(text: c.profile.district);
    final cityCtrl = TextEditingController(text: c.profile.city);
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
        final tt = Theme.of(sheetCtx).textTheme;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, kb + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: JinawiColors.emeraldPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Alamat Pengiriman',
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addrCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: tr('Alamat Lengkap Pengiriman'),
                    hintText: tr('Jl. Dipatiukur No. 48 (patokan warung)'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: districtCtrl,
                        decoration: InputDecoration(
                          labelText: tr('Kecamatan'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: InputDecoration(
                          labelText: tr('Kota / Kabupaten'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      c.updateBusinessSettings(
                        ownerName: c.profile.ownerName,
                        businessName: c.profile.businessName,
                        deliveryAddress: addrCtrl.text.trim(),
                        district: districtCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        sellPrice: c.profile.sellPricePerPortion,
                        maxCostRatio: c.profile.maxCostRatio,
                        dailySpendCap: c.profile.dailySpendCap,
                        whatsappMode: c.profile.whatsappMode,
                      );
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('Alamat pengiriman diperbarui.')),
                        ),
                      );
                    },
                    child: const Text(
                      'Simpan Alamat',
                      style: TextStyle(fontWeight: FontWeight.w700),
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

  void _showQuickAddStoreSheet(BuildContext context, JinawiController c) {
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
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
                'Tambah Toko Langganan',
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: tr('Nama Toko'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contactCtrl,
                decoration: InputDecoration(
                  labelText: tr('Telegram Chat ID / Nomor Kontak'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: InputDecoration(
                  labelText: tr('Catatan (opsional)'),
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
                  onPressed: () async {
                    final ok = await c.addSubscribedStore(
                      name: nameCtrl.text,
                      contact: contactCtrl.text,
                      note: noteCtrl.text,
                    );
                    if (ok && sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop();
                    }
                  },
                  child: const Text('Tambah Toko'),
                ),
              ),
            ],
          ),
        );
      },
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

