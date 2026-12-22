import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/data/mock_data.dart';
import '../../core/format.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/jinawi_widgets.dart';
import 'agent_sheets.dart';

/// Layar utama Asisten: alur 4 langkah yang menjelaskan apa yang dilakukan
/// agen, apa keputusan yang harus diambil pemilik, dan apa yang terjadi
/// setelah pesanan disetujui.
class ProcurementScreen extends StatefulWidget {
  const ProcurementScreen({super.key});

  @override
  State<ProcurementScreen> createState() => _ProcurementScreenState();
}

class _ProcurementScreenState extends State<ProcurementScreen> {
  final TextEditingController _orderController = TextEditingController();
  final GlobalKey _marginKey = GlobalKey();
  final GlobalKey _approvalKey = GlobalKey();

  @override
  void dispose() {
    _orderController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  Future<void> _openOrderEditor(JinawiAgentController agent) async {
    _orderController.text = agent.parsedOrder?.rawText ?? '';

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(ctx).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: StatefulBuilder(
              builder: (ctx, setModalState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pesanan baru',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tulis jumlah porsi dan jam antar. Asisten akan mencari harga dan menghitung modal.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _orderController,
                      maxLines: 3,
                      minLines: 2,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Contoh: 150 nasi kotak besok, antar sebelum jam 06.00',
                        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        filled: true,
                        fillColor: AppColors.surfaceSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        '150 nasi kotak besok jam 06.00',
                        '80 nasi kotak jam 07.00',
                        '200 nasi kotak jam 05.30',
                      ]
                          .map(
                            (example) => ActionChip(
                              label: Text(example, style: const TextStyle(fontSize: 11.5)),
                              onPressed: () {
                                _orderController.text = example;
                                setModalState(() {});
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final text = _orderController.text.trim();
                          if (text.isEmpty) return;
                          Navigator.pop(ctx, text);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: const Text(
                          'Cari harga & hitung modal',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );

    if (result != null && result.trim().isNotEmpty) {
      agent.runOrder(result.trim());
    }
  }

  Future<void> _approve(JinawiAgentController agent) async {
    final action = await showApprovalSheet(context, agent);
    if (!mounted || action == null) return;

    if (action == 'approve') {
      final decision = agent.approveAndConfirmOrder();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(decision.reason)),
      );
    } else if (action == 'reject') {
      agent.rejectOrder();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan ditolak. Tidak ada yang dikirim ke toko.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final agent = JinawiScope.of(context);
    final hasOrder = agent.parsedOrder != null;

    return SoftWaveBackground(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                JinawiTopBar(
                  onTraceTap: () => showAgentTraceSheet(context),
                  onNotificationTap: () => showAgentTraceSheet(context),
                  onDemoTap: () => showDemoLabSheet(context),
                  hasUnread: agent.trace.any((t) => t.isWarning),
                ),
                const SizedBox(height: 16),
                _AgentHero(agent: agent),
                const SizedBox(height: 14),
                _StepProgress(agent: agent),
                const SizedBox(height: 14),
                if (hasOrder) ...[
                  _NextActionBanner(
                    agent: agent,
                    onSeeOptions: () => _scrollTo(_marginKey),
                    onSeeDecision: () => _scrollTo(_approvalKey),
                    onApprove: () => _approve(agent),
                    onReset: agent.resetFlow,
                  ),
                  const SizedBox(height: 14),
                ],
                if (!hasOrder)
                  _OrderComposer(
                    controller: _orderController,
                    onSubmit: (text) => agent.runOrder(text),
                  )
                else ...[
                  _OrderSummaryCard(
                    agent: agent,
                    onEdit: () => _openOrderEditor(agent),
                  ),
                  const SizedBox(height: 14),
                  _QuotesCard(agent: agent),
                  const SizedBox(height: 14),
                  Container(key: _marginKey, child: _MarginCard(agent: agent)),
                  const SizedBox(height: 14),
                  Container(
                    key: _approvalKey,
                    child: _ApprovalSection(
                      agent: agent,
                      onApprove: () => _approve(agent),
                      onReject: () {
                        agent.rejectOrder();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pesanan ditolak. Tidak ada yang dikirim ke toko.'),
                          ),
                        );
                      },
                      onReset: agent.resetFlow,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TraceTeaser(agent: agent),
                ],
              ],
            ),
          ),
          if (hasOrder) _BottomActionBar(agent: agent, onApprove: () => _approve(agent)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero + progress
// ---------------------------------------------------------------------------

class _AgentHero extends StatelessWidget {
  final JinawiAgentController agent;
  const _AgentHero({required this.agent});

  @override
  Widget build(BuildContext context) {
    final status = _heroStatus(agent);
    final statusColor = _heroStatusColor(agent);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F6B4B), Color(0xFF2F8A62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Asisten Pengadaan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
          const SizedBox(height: 10),
          Text(
            'Saya carikan harga bahan, hitung modal per porsi, dan siapkan pesanan. '
            'Kamu yang memutuskan.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroPill(icon: Icons.storefront_rounded, label: '${MockRepository.shops.length} toko'),
              _HeroPill(icon: Icons.inventory_2_rounded, label: '${agent.needs.length} bahan'),
              _HeroPill(icon: Icons.timeline_rounded, label: '${agent.trace.length} langkah'),
              _HeroPill(
                icon: Icons.help_outline_rounded,
                label: 'Cara pakai',
                onTap: () => showAgentHelpSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _heroStatus(JinawiAgentController agent) {
    if (agent.parsedOrder == null) return 'Siap menerima pesanan';
    switch (agent.stage) {
      case OrderStage.confirmed:
        return 'Pesanan terkirim';
      case OrderStage.rejected:
        return 'Pesanan ditolak';
      case OrderStage.mismatchHeld:
        return 'Perlu keputusanmu';
      case OrderStage.awaitingApproval:
        if (agent.marginReport?.isOverTarget == true && agent.selectedRescueId == null) {
          return 'Margin perlu perhatian';
        }
        return 'Menunggu persetujuanmu';
      default:
        return 'Sedang bekerja';
    }
  }

  Color _heroStatusColor(JinawiAgentController agent) {
    if (agent.parsedOrder == null) return AppColors.accentBright;
    switch (agent.stage) {
      case OrderStage.confirmed:
        return AppColors.accentBright;
      case OrderStage.rejected:
      case OrderStage.mismatchHeld:
        return const Color(0xFFFFB4A8);
      case OrderStage.awaitingApproval:
        if (agent.marginReport?.isOverTarget == true && agent.selectedRescueId == null) {
          return AppColors.accentBright;
        }
        return const Color(0xFFB9F0CF);
      default:
        return const Color(0xFFB9F0CF);
    }
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _HeroPill({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: onTap != null ? 0.22 : 0.13),
        borderRadius: BorderRadius.circular(20),
        border: onTap != null
            ? Border.all(color: Colors.white.withValues(alpha: 0.35))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: pill,
    );
  }
}

// ---------------------------------------------------------------------------
// Next action banner
// ---------------------------------------------------------------------------

class _NextActionBanner extends StatelessWidget {
  final JinawiAgentController agent;
  final VoidCallback onSeeOptions;
  final VoidCallback onSeeDecision;
  final VoidCallback onApprove;
  final VoidCallback onReset;

  const _NextActionBanner({
    required this.agent,
    required this.onSeeOptions,
    required this.onSeeDecision,
    required this.onApprove,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final margin = agent.marginReport;
    final overTarget = margin?.isOverTarget == true;
    final waitingOption = agent.stage == OrderStage.awaitingApproval &&
        overTarget &&
        agent.selectedRescueId == null;

    late final IconData icon;
    late final Color tint;
    late final Color borderColor;
    late final String title;
    late final String body;
    String? actionLabel;
    VoidCallback? action;
    Color? actionColor;

    if (waitingOption) {
      icon = Icons.tune_rounded;
      tint = AppColors.warningSoft;
      borderColor = AppColors.warning.withValues(alpha: 0.45);
      title = 'Giliranmu: pilih opsi di langkah 3';
      body = 'Modal masih di atas batas ${(margin!.targetRatio * 100).toStringAsFixed(0)}%. '
          'Pilih salah satu opsi penyelamatan, angkanya langsung dihitung ulang.';
      actionLabel = 'Lihat opsi';
      action = onSeeOptions;
      actionColor = AppColors.warning;
    } else if (agent.stage == OrderStage.mismatchHeld) {
      icon = Icons.gpp_bad_rounded;
      tint = AppColors.dangerSoft;
      borderColor = AppColors.danger.withValues(alpha: 0.45);
      title = 'Giliranmu: putuskan selisih harga';
      body = 'Toko mengonfirmasi harga berbeda. Pesanan ditahan sampai kamu memilih terima atau batalkan.';
      actionLabel = 'Lihat keputusan';
      action = onSeeDecision;
      actionColor = AppColors.danger;
    } else if (agent.stage == OrderStage.awaitingApproval) {
      final canSend = agent.basket?.withinDailyCap ?? false;
      icon = Icons.verified_rounded;
      tint = AppColors.primarySoft;
      borderColor = AppColors.primary.withValues(alpha: 0.4);
      title = 'Giliranmu: periksa lalu setujui';
      body = canSend
          ? 'Belum ada pesanan yang dikirim. Kalau rinciannya sudah cocok, tekan Setujui untuk mengirim ke toko.'
          : 'Total belanja melebihi plafon harian. Ubah pesanan atau opsi dulu sebelum bisa dikirim.';
      if (canSend) {
        actionLabel = 'Periksa & setujui';
        action = onApprove;
        actionColor = AppColors.primary;
      }
    } else if (agent.stage == OrderStage.confirmed) {
      final diff = agent.acceptedDifference;
      icon = Icons.check_circle_rounded;
      tint = AppColors.successSoft;
      borderColor = AppColors.success.withValues(alpha: 0.45);
      title = 'Selesai: pesanan terkirim';
      body = diff != null
          ? 'Kamu sudah menerima selisih harga ${rupiah(diff)}. Asisten tidak memindahkan uang.'
          : 'Toko sudah mengonfirmasi pesanan dengan harga yang sama. Asisten tidak memindahkan uang.';
      actionLabel = 'Buat pesanan baru';
      action = onReset;
      actionColor = AppColors.success;
    } else if (agent.stage == OrderStage.rejected) {
      icon = Icons.cancel_rounded;
      tint = AppColors.dangerSoft;
      borderColor = AppColors.danger.withValues(alpha: 0.35);
      title = 'Pesanan dibatalkan';
      body = 'Tidak ada pesanan yang dikirim ke toko. Kamu bisa mulai lagi dengan pesanan baru.';
      actionLabel = 'Mulai lagi';
      action = onReset;
      actionColor = AppColors.danger;
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: actionColor ?? AppColors.primaryDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.text),
                ),
                if (action != null && actionLabel != null) ...[
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: action,
                    style: FilledButton.styleFrom(
                      backgroundColor: actionColor ?? AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      actionLabel,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  final JinawiAgentController agent;
  const _StepProgress({required this.agent});

  static const _labels = ['Pesanan', 'Penawaran', 'Opsi', 'Setujui'];

  @override
  Widget build(BuildContext context) {
    final current = _currentStep(agent);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: 11,
          left: 26,
          right: 26,
          child: Container(height: 2, color: AppColors.border),
        ),
        Row(
          children: List.generate(_labels.length, (i) {
            final done = i < current;
            final active = i == current;
            return Expanded(
              child: Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done
                          ? AppColors.primary
                          : active
                              ? AppColors.primarySoft
                              : AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done || active ? AppColors.primary : AppColors.border,
                        width: 1.4,
                      ),
                    ),
                    child: done
                        ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: active ? AppColors.primaryDark : AppColors.textMuted,
                            ),
                          ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _labels[i],
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: done || active ? AppColors.primaryDark : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  int _currentStep(JinawiAgentController agent) {
    if (agent.parsedOrder == null) return 0;
    if (agent.stage == OrderStage.confirmed) return 4;
    if (agent.stage == OrderStage.rejected) return 3;
    if (agent.stage == OrderStage.mismatchHeld) return 3;
    if (agent.stage == OrderStage.awaitingApproval) {
      if (agent.marginReport?.isOverTarget == true && agent.selectedRescueId == null) {
        return 2;
      }
      return 3;
    }
    return 1;
  }
}

// ---------------------------------------------------------------------------
// Step 1 — pesanan
// ---------------------------------------------------------------------------

class _OrderComposer extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  const _OrderComposer({required this.controller, required this.onSubmit});

  @override
  State<_OrderComposer> createState() => _OrderComposerState();
}

class _OrderComposerState extends State<_OrderComposer> {
  static const _examples = [
    '150 nasi kotak besok jam 06.00',
    '80 nasi kotak jam 07.00',
    '200 nasi kotak jam 05.30',
  ];

  void _submit() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis dulu pesanannya, misalnya "150 nasi kotak besok jam 06.00".')),
      );
      return;
    }
    widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(step: '1', title: 'Apa yang mau dipesan?'),
          const SizedBox(height: 8),
          const Text(
            'Tulis pesanan dalam bahasa sehari-hari. Asisten akan membaca jumlah porsi dan jam antar.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: widget.controller,
            maxLines: 3,
            minLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Contoh: 150 nasi kotak besok, antar sebelum jam 06.00',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceSoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _examples
                .map(
                  (example) => ActionChip(
                    label: Text(example, style: const TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      widget.controller.text = example;
                      setState(() {});
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text(
                'Cari harga & hitung modal',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.textMuted),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Tidak ada yang dikirim tanpa persetujuanmu.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final JinawiAgentController agent;
  final VoidCallback onEdit;

  const _OrderSummaryCard({required this.agent, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final order = agent.parsedOrder!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            step: '1',
            title: 'Pesanan yang dipahami',
            trailing: TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded, size: 15),
              label: const Text('Ubah', style: TextStyle(fontSize: 12.5)),
            ),
          ),
          const SizedBox(height: 6),
          if (agent.exampleLoaded) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Ini contoh pesanan. Ketuk "Ubah" untuk memakai pesananmu sendiri.',
                      style: TextStyle(fontSize: 11.5, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  label: 'Porsi',
                  value: '${order.portions}',
                  icon: Icons.restaurant_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _InfoTile(
                  label: 'Antar',
                  value: 'jam ${order.deadlineFormatted}',
                  icon: Icons.schedule_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _InfoTile(
                  label: 'Menu',
                  value: 'Ayam goreng',
                  icon: Icons.rice_bowl_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '"${order.rawText}"',
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2 — penawaran
// ---------------------------------------------------------------------------

class _QuotesCard extends StatefulWidget {
  final JinawiAgentController agent;
  const _QuotesCard({required this.agent});

  @override
  State<_QuotesCard> createState() => _QuotesCardState();
}

class _QuotesCardState extends State<_QuotesCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final agent = widget.agent;
    final groups = agent.quoteGroups;
    final shops = <String>{};
    for (final group in groups) {
      for (final quote in group.quotes) {
        shops.add(quote.shopId);
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            step: '2',
            title: 'Penawaran toko',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${shops.length} dari ${MockRepository.shops.length} membalas',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            agent.scenario == AgentScenario.missingReference
                ? 'Harga rujukan tidak tersedia, jadi asisten tidak menilai kewajaran harga. '
                    'Asisten tetap memilih total biaya terendah yang stoknya cukup dan tiba tepat waktu.'
                : 'Asisten memilih total biaya terendah (harga + ongkir) yang stoknya cukup dan tiba sebelum jam ${agent.parsedOrder!.deadlineFormatted}.',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
          ),
          if (agent.scenario == AgentScenario.lowStock) ...[
            const SizedBox(height: 10),
            _Notice(
              icon: Icons.call_split_rounded,
              color: AppColors.warning,
              background: AppColors.warningSoft,
              text: 'Stok Toko Berkah tidak cukup, jadi asisten memecah pembelian ayam ke dua toko.',
            ),
          ],
          if (agent.scenario == AgentScenario.promptInjection) ...[
            const SizedBox(height: 10),
            _Notice(
              icon: Icons.gpp_maybe_rounded,
              color: AppColors.danger,
              background: AppColors.dangerSoft,
              text: 'Ada balasan toko yang menyelipkan perintah mencurigakan. Asisten mengabaikannya dan memperlakukannya sebagai data.',
            ),
          ],
          if (agent.channelMode == ChannelMode.link) ...[
            const SizedBox(height: 10),
            _WhatsAppLinkCard(agent: agent),
          ],
          const SizedBox(height: 12),
          ...groups.map((group) => _BestQuoteRow(group: group)),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 18,
            ),
            label: Text(
              _expanded ? 'Sembunyikan semua penawaran' : 'Lihat semua penawaran',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 4),
            ...groups.map((group) => _AllQuotesBlock(group: group)),
          ],
        ],
      ),
    );
  }
}

class _WhatsAppLinkCard extends StatelessWidget {
  final JinawiAgentController agent;
  const _WhatsAppLinkCard({required this.agent});

  @override
  Widget build(BuildContext context) {
    final order = agent.parsedOrder;
    if (order == null || agent.needs.isEmpty) return const SizedBox.shrink();

    final shop = MockRepository.shops.first;
    final items = agent.needs
        .map((n) => '${n.name} ${n.requiredKg.toStringAsFixed(1)} kg')
        .join(', ');
    final message = 'Halo ${shop.name}, mau tanya harga $items '
        'untuk ${order.portions} porsi, antar sebelum jam ${order.deadlineFormatted}.';
    final url = agent.buildWhatsAppLink(shop, message);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.chat_rounded, size: 16, color: AppColors.primary),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Mode tautan WA: kamu yang mengirim',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Asisten tidak mengirim pesan ini. Salin tautan lalu kirim sendiri lewat WhatsApp ke ${shop.name}.',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.35),
          ),
          const SizedBox(height: 8),
          Text(
            url,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tautan wa.me disalin ke clipboard.')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: const Text('Salin tautan wa.me', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _BestQuoteRow extends StatelessWidget {
  final IngredientQuoteGroup group;
  const _BestQuoteRow({required this.group});

  LandedQuote? _best() {
    for (final q in group.quotes) {
      if (q.isSelected) return q;
    }
    for (final q in group.quotes) {
      if (q.status == QuoteStatus.best) return q;
    }
    for (final q in group.quotes) {
      if (q.status != QuoteStatus.outOfStock) return q;
    }
    return group.quotes.isEmpty ? null : group.quotes.first;
  }

  @override
  Widget build(BuildContext context) {
    final quote = _best();
    if (quote == null) return const SizedBox.shrink();

    final good = quote.status == QuoteStatus.best || quote.status == QuoteStatus.fair;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: good ? AppColors.successSoft.withValues(alpha: 0.55) : AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: good ? AppColors.success.withValues(alpha: 0.35) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              quote.status == QuoteStatus.outOfStock
                  ? Icons.remove_shopping_cart_rounded
                  : Icons.storefront_rounded,
              size: 18,
              color: good ? AppColors.success : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${group.need.name} • ${group.need.requiredKg.toStringAsFixed(1)} kg',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                Text(
                  '${quote.shopName} • ${rupiah(quote.pricePerKg)}/kg • antar ${quote.etaFormatted}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rupiah(quote.landedTotalForNeed),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
              Text(
                quote.badge,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: good ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AllQuotesBlock extends StatelessWidget {
  final IngredientQuoteGroup group;
  const _AllQuotesBlock({required this.group});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.need.name,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
          ),
          Text(
            group.referenceBand.isAvailable
                ? 'Harga rujukan: ${group.referenceBand.formattedRange}'
                : 'Harga rujukan tidak tersedia — kewajaran harga tidak dinilai.',
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          ...group.quotes.map((q) {
            final bad = q.status == QuoteStatus.outOfStock ||
                q.status == QuoteStatus.late ||
                q.status == QuoteStatus.expensive;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${q.shopName} • ${q.status == QuoteStatus.outOfStock ? "stok kosong" : "${rupiah(q.pricePerKg)}/kg • ${q.etaFormatted}"}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: bad ? AppColors.danger : AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    q.landedTotalForNeed > 0 ? rupiah(q.landedTotalForNeed) : '—',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    q.badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: bad ? AppColors.danger : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3 — margin & opsi
// ---------------------------------------------------------------------------

class _MarginCard extends StatefulWidget {
  final JinawiAgentController agent;
  const _MarginCard({required this.agent});

  @override
  State<_MarginCard> createState() => _MarginCardState();
}

class _MarginCardState extends State<_MarginCard> {
  bool _showBreakdown = false;

  @override
  Widget build(BuildContext context) {
    final agent = widget.agent;
    final margin = agent.marginReport;
    if (margin == null) return const SizedBox.shrink();

    final over = margin.isOverTarget;
    final showOptions = over || agent.selectedRescueId != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: over ? AppColors.warning.withValues(alpha: 0.6) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            step: '3',
            title: 'Modal & margin',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: over ? AppColors.dangerSoft : AppColors.successSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${(margin.costRatio * 100).toStringAsFixed(1)}% / ${(margin.targetRatio * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: over ? AppColors.danger : AppColors.success,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Modal per porsi',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  Text(
                    rupiah(margin.costPerPortion),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Batas pemilik',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  Text(
                    '${(margin.targetRatio * 100).toStringAsFixed(0)}% • ${rupiah((margin.sellingPrice * margin.targetRatio).round())}',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: margin.costRatio.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceSoft,
              color: over ? AppColors.warning : AppColors.success,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            over
                ? 'Modal melebihi batas ${rupiah(margin.overBudgetPerPortion)}/porsi '
                    '(${rupiah(margin.overBudgetPerDay)} untuk ${margin.portions} porsi).'
                : 'Margin aman. Modal masih di bawah batas ${(margin.targetRatio * 100).toStringAsFixed(0)}%.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: over ? AppColors.danger : AppColors.success,
            ),
          ),
          if (showOptions) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pilih opsi penyelamatan',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
                Text(
                  '${agent.rescueOptions.length} pilihan',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...agent.rescueOptions.map(
              (option) => _OptionTile(
                option: option,
                selected: agent.selectedRescueId == option.id,
                targetRatio: margin.targetRatio,
                onTap: () => agent.selectRescueOption(
                  agent.selectedRescueId == option.id ? null : option.id,
                ),
              ),
            ),
            if (agent.selectedRescueId != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Opsi dipakai. Total belanja sekarang ${rupiah(agent.basket?.totalSpend ?? 0)}.',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ),
                  TextButton(
                    onPressed: () => agent.selectRescueOption(null),
                    child: const Text('Batalkan', style: TextStyle(fontSize: 11.5)),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => setState(() => _showBreakdown = !_showBreakdown),
            icon: Icon(
              _showBreakdown ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 18,
            ),
            label: Text(
              _showBreakdown ? 'Sembunyikan rincian modal' : 'Lihat rincian modal',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          if (_showBreakdown) ...[
            const SizedBox(height: 4),
            ...margin.breakdown.map(
              (b) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        b.label,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ),
                    Text(
                      rupiah(b.perPortion),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final RescueOption option;
  final bool selected;
  final double targetRatio;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.selected,
    required this.targetRatio,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratioOk = option.newRatio <= targetRatio;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primarySoft
              : option.isRecommendedCombo
                  ? AppColors.limeSoft.withValues(alpha: 0.55)
                  : AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? AppColors.primaryDark : AppColors.textMuted,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          if (option.tag.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: option.isRecommendedCombo
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                option.tag,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: option.isRecommendedCombo
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        option.description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(width: 29),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _ImpactChip(
                      icon: option.revenuePerPortion > 0
                          ? Icons.trending_up_rounded
                          : Icons.savings_rounded,
                      text: _impactText(option),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${(option.newRatio * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ratioOk ? AppColors.success : AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _impactText(RescueOption option) {
    final parts = <String>[];
    if (option.savingPerPortion > 0) {
      parts.add('Hemat ${rupiah(option.savingPerPortion)}/porsi');
    }
    if (option.revenuePerPortion > 0) {
      parts.add('+${rupiah(option.revenuePerPortion)}/porsi');
    }
    return parts.isEmpty ? 'Tanpa perubahan biaya' : parts.join(' • ');
  }
}

class _ImpactChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ImpactChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 4 — persetujuan
// ---------------------------------------------------------------------------

class _ApprovalSection extends StatelessWidget {
  final JinawiAgentController agent;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onReset;

  const _ApprovalSection({
    required this.agent,
    required this.onApprove,
    required this.onReject,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    if (agent.stage == OrderStage.confirmed) {
      final diff = agent.acceptedDifference;
      return _ResultCard(
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        background: AppColors.successSoft,
        title: 'Pesanan terkirim',
        message: diff != null
            ? 'Pesanan terkirim setelah kamu menerima selisih harga ${rupiah(diff)}. '
                'Asisten tidak memindahkan uang.'
            : 'Toko sudah menerima pesanan dan mengonfirmasi harga yang sama. '
                'Tidak ada uang yang dipindahkan oleh asisten.',
        actionLabel: 'Buat pesanan baru',
        onAction: onReset,
      );
    }

    if (agent.stage == OrderStage.rejected) {
      return _ResultCard(
        icon: Icons.cancel_rounded,
        color: AppColors.danger,
        background: AppColors.dangerSoft,
        title: 'Pesanan ditolak',
        message: 'Tidak ada pesanan yang dikirim. Kamu bisa mulai lagi dengan pesanan atau opsi lain.',
        actionLabel: 'Mulai ulang',
        onAction: onReset,
      );
    }

    if (agent.stage == OrderStage.mismatchHeld && agent.mismatch != null) {
      final mismatch = agent.mismatch!;
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.danger, width: 1.4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(step: '4', title: 'Pesanan ditahan'),
            const SizedBox(height: 10),
            _Notice(
              icon: Icons.gpp_bad_rounded,
              color: AppColors.danger,
              background: AppColors.dangerSoft,
              text: '${mismatch.shopName} mengonfirmasi ${mismatch.ingredientName} '
                  '${rupiah(mismatch.confirmedPricePerKg)}/kg, bukan ${rupiah(mismatch.quotedPricePerKg)}/kg. '
                  'Selisih ${rupiah(mismatch.totalDifference)}.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Asisten menahan pesanan sampai kamu memutuskan. Tidak ada yang dikirim.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => agent.resolveMismatch(acceptDifference: true),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('Terima selisih'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => agent.resolveMismatch(acceptDifference: false),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                    child: const Text('Batalkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final basket = agent.basket;
    final margin = agent.marginReport;
    if (basket == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.55), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(step: '4', title: 'Persetujuanmu'),
          const SizedBox(height: 8),
          const Text(
            'Periksa total dan isi keranjang. Asisten tidak mengirim apa pun sebelum kamu setuju.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: 12),
          ...basket.lines.map(
            (line) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${line.ingredientName} • ${line.qtyKg.toStringAsFixed(1)} kg • ${line.shopName}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  Text(
                    rupiah(line.lineTotal),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Text(
                'Total belanja',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const Spacer(),
              Text(
                rupiah(basket.totalSpend),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Plafon harian ${rupiah(agent.config.dailySpendCap)} • '
            '${basket.withinDailyCap ? "masih aman" : "melebihi plafon"}',
            style: TextStyle(
              fontSize: 11.5,
              color: basket.withinDailyCap ? AppColors.textMuted : AppColors.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (margin != null && margin.isOverTarget) ...[
            const SizedBox(height: 10),
            _Notice(
              icon: Icons.warning_amber_rounded,
              color: AppColors.warning,
              background: AppColors.warningSoft,
              text: 'Margin masih di atas batas. Kamu bisa memilih opsi di langkah 3 dulu, '
                  'atau tetap lanjut dengan risiko margin tertekan.',
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: basket.withinDailyCap ? onApprove : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.verified_rounded, size: 19),
              label: Text(
                basket.withinDailyCap ? 'Setujui & Kirim Pesanan' : 'Melebihi plafon harian',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Tolak pesanan'),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.tag_rounded, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Kode keranjang: ${basket.hash}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _ResultCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.45),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom action bar + trace teaser
// ---------------------------------------------------------------------------

class _BottomActionBar extends StatelessWidget {
  final JinawiAgentController agent;
  final VoidCallback onApprove;

  const _BottomActionBar({required this.agent, required this.onApprove});

  @override
  Widget build(BuildContext context) {
    final basket = agent.basket;
    if (basket == null) return const SizedBox.shrink();

    if (agent.stage == OrderStage.awaitingApproval) {
      return Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Total belanja',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
                Text(
                  rupiah(basket.totalSpend),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: basket.withinDailyCap ? onApprove : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.verified_rounded, size: 18),
              label: Text(
                basket.withinDailyCap ? 'Setujui' : 'Melebihi plafon',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    }

    if (agent.stage == OrderStage.confirmed) {
      return _statusBar(
        context,
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        text: 'Pesanan terkirim ke toko',
        action: 'Pesanan baru',
        onAction: agent.resetFlow,
      );
    }

    if (agent.stage == OrderStage.rejected) {
      return _statusBar(
        context,
        icon: Icons.cancel_rounded,
        color: AppColors.danger,
        text: 'Pesanan ditolak',
        action: 'Mulai ulang',
        onAction: agent.resetFlow,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _statusBar(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String text,
    required String action,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}

class _TraceTeaser extends StatelessWidget {
  final JinawiAgentController agent;
  const _TraceTeaser({required this.agent});

  @override
  Widget build(BuildContext context) {
    final entries = agent.trace.reversed.take(3).toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timeline_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Aktivitas asisten',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
              TextButton(
                onPressed: () => showAgentTraceSheet(context),
                child: const Text('Lihat semua', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: entry.isWarning || entry.isBlocked
                          ? AppColors.warning
                          : AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          agentToolLabel(entry.toolName),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          entry.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.timestamp,
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small shared bits
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String step;
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.step, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  const _Notice({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
