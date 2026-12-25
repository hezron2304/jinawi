import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/telegram_channel_adapter.dart';
import '../../domain/deterministic_engine.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';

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
  late final TextEditingController _liveChatCtrl;
  bool _scenarioExpanded = false;
  bool _waParserExpanded = false;
  bool _traceExpanded = false;
  bool _chatExpanded = false;

  @override
  void initState() {
    super.initState();
    _promptCtrl = TextEditingController(text: widget.controller.orderPromptText);
    _waReplyCtrl =
        TextEditingController(text: widget.controller.manualReplyState.rawText);
    _liveChatCtrl = TextEditingController();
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
    _liveChatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final run = c.activeRun;

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Penjaga Margin & Agen',
            subtitle: 'Alur 2 gerbang • G1 hubungi toko • G2 pesan final',
            onBack: widget.onBack,
            trailing: IconButton(
              onPressed: c.resetFlow,
              icon: Icon(Icons.refresh_rounded, color: cs.primary),
              tooltip: 'Reset Alur',
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
              children: [
                // STEP 1: Tulis Pesananmu
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _StepHeader(
                        number: 1,
                        title: 'Tulis Pesananmu',
                        subtitle:
                            'Agen otomatis menghitung bahan dari resep tersimpan',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _promptCtrl,
                        onChanged: c.updateOrderPrompt,
                        maxLines: 3,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText:
                              'Contoh: Besok 150 nasi kotak ayam goreng, sebelum jam 06.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: c.isAgentRunning
                              ? null
                              : () => c.runProcurementFromPrompt(_promptCtrl.text),
                          icon: c.isAgentRunning
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: cs.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.play_arrow_rounded, size: 20),
                          label: Text(
                            c.isAgentRunning
                                ? 'Menghitung...'
                                : 'Cari Harga & Hitung Margin',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: widget.onOpenCompare,
                                icon: const Icon(Icons.storefront_rounded,
                                    size: 16),
                                label: const Text(
                                  'Bandingkan Paket',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: () => setState(
                                () => _scenarioExpanded = !_scenarioExpanded,
                              ),
                              icon: const Icon(Icons.science_rounded, size: 16),
                              label: Text('Simulasi ${c.selectedScenario.code}'),
                            ),
                          ),
                        ],
                      ),
                      if (_scenarioExpanded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outline.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pilih Skenario Uji (Demo)',
                                style: tt.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: ScenarioType.values.map((s) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: Text('${s.code}. ${s.title}'),
                                        selected: c.selectedScenario == s,
                                        onSelected: (_) => c.selectScenario(s),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                c.selectedScenario.description,
                                style: tt.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (c.isAgentRunning) ...[
                  const SizedBox(height: 14),
                  _buildAiWorkingCard(context),
                ] else if (!c.hasUserRunAgent) ...[
                  const SizedBox(height: 14),
                  _buildIdleGuideCard(context),
                ] else if (run != null) ...[
                  const SizedBox(height: 14),
                  _buildAiResultSummaryCard(context, c, run),
                  const SizedBox(height: 14),
                  // STEP 2: GERBANG 1 (L1)
                  _buildGate1Card(context, c, run),

                  if (run.gate1Approved) ...[
                    const SizedBox(height: 14),
                    _buildChatCard(context, c, run),
                    const SizedBox(height: 14),
                    _buildPortionCostCard(context, run),
                    const SizedBox(height: 14),
                    _buildRescueOptionsCard(context, c, run),
                    const SizedBox(height: 14),
                    _buildGate2Card(context, c, run),
                  ],
                ],

                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Alat Lanjutan',
                    style: tt.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Manual WA Parser
                _SectionCard(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => setState(
                          () => _waParserExpanded = !_waParserExpanded,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: cs.primaryContainer,
                              child: Icon(Icons.security_rounded,
                                  color: cs.primary, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cek Balasan WA Toko (AI)',
                                    style: tt.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Ekstrak harga aman & cegah pesan manipulatif',
                                    style: tt.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _waParserExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (_waParserExpanded) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _waReplyCtrl,
                          onChanged: c.updateManualReplyText,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Tempel balasan chat toko',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton(
                            onPressed: c.manualReplyState.isLoading
                                ? null
                                : c.parseManualReplyWithAi,
                            child: Text(
                              c.manualReplyState.isLoading
                                  ? 'Memeriksa...'
                                  : 'Ekstrak sebagai Data Aman',
                            ),
                          ),
                        ),
                        if (c.manualReplyState.warning != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            c.manualReplyState.warning!,
                            style: tt.bodySmall?.copyWith(color: cs.error),
                          ),
                        ],
                        if (c.manualReplyState.summary != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            c.manualReplyState.summary!,
                            style: tt.bodySmall?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (c.manualReplyState.error != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            c.manualReplyState.error!,
                            style: tt.labelSmall?.copyWith(color: cs.error),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Collapsible Agent Trace Log
                _SectionCard(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () =>
                            setState(() => _traceExpanded = !_traceExpanded),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: cs.surfaceContainerHighest,
                              child: Icon(Icons.history_rounded,
                                  color: cs.onSurfaceVariant, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Log Kerja Agen (${c.traceSteps.length} langkah)',
                                    style: tt.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Transparansi perhitungan & pemeriksaan keamanan',
                                    style: tt.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _traceExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (_traceExpanded) ...[
                        const SizedBox(height: 12),
                        ...c.traceSteps.map((step) => _TraceStepTile(step)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleGuideCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return _SectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.auto_awesome_rounded, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Siap Menghitung Pesananmu',
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ketik pesanan di atas lalu tekan "Cari Harga & Hitung Margin". Agen Jinawi akan membaca resep, menghitung total bahan, lalu membuka Gerbang 1 untuk menghubungi toko.',
                  style: tt.bodySmall?.copyWith(height: 1.35),
                ),
              ],
            ),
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
            width: 28,
            height: 28,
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
                  'Membaca pesanan dengan Gemini, menghitung kebutuhan bahan dari resep & menyiapkan rekomendasi toko...',
                  style: tt.bodySmall?.copyWith(height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiResultSummaryCard(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return _SectionCard(
      borderColor: JinawiColors.emeraldPrimary.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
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
                      'Hasil Analisis Agen Jinawi',
                      style:
                          tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${run.portions} porsi ${run.menuName} • sebelum ${formatHour(run.deadlineHour)}',
                      style: tt.labelSmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _PillBadge(
                text: '${run.needs.length} bahan',
                bg: cs.primaryContainer,
                fg: cs.primary,
              ),
            ],
          ),
          if (c.lastAiOrderSummary != null &&
              c.lastAiOrderSummary!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              c.lastAiOrderSummary!,
              style: tt.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: run.needs.map((n) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  '${n.name}: ${formatKg(n.quantityKg)}',
                  style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              );
            }).toList(),
          ),
        ],
      ),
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
      if (seen.add(q.store.id)) distinctStores.add(q.store);
    }

    return _SectionCard(
      borderColor: run.gate1Approved
          ? JinawiColors.emeraldPrimary.withValues(alpha: 0.65)
          : cs.primary.withValues(alpha: 0.55),
      borderWidth: run.gate1Approved ? 1.5 : 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 2,
            title: 'Gerbang 1: Hubungi Toko',
            subtitle: 'Level L1 • konfirmasi toko yang boleh ditanyai agen',
            trailing: _PillBadge(
              text: run.gate1Approved
                  ? 'G1 Disetujui'
                  : (c.profile.whatsappMode == WhatsAppMode.telegram
                      ? 'Telegram Live'
                      : 'Mode: ${c.profile.whatsappMode.code}'),
              bg: run.gate1Approved
                  ? cs.primaryContainer
                  : cs.secondaryContainer,
              fg: cs.primary,
            ),
          ),
          const SizedBox(height: 10),
          if (!run.gate1Approved)
            Text(
              'Rekomendasi awal sudah dicentang. Ketuk chip untuk menambah atau mengurangi toko:',
              style: tt.bodySmall,
            ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: distinctStores.map((store) {
                final selected = run.selectedStoreIds.contains(store.id);
                final suffix =
                    run.recommendedStoreIds.contains(store.id) ? ' ★' : '';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('${store.name}$suffix'),
                    selected: selected,
                    onSelected: (_) => c.toggleStoreForGate1(store.id),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: (run.selectedStoreIds.isNotEmpty && !run.gate1Approved)
                  ? c.approveGate1AndChatStores
                  : null,
              icon: Icon(
                run.gate1Approved
                    ? Icons.verified_user_rounded
                    : Icons.chat_rounded,
                size: 18,
              ),
              label: Text(
                run.gate1Approved
                    ? 'Gerbang 1 Disetujui (${run.selectedStoreIds.length} Toko)'
                    : 'Setujui & Hubungi ${run.selectedStoreIds.length} Toko (G1)',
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
              'Agen hanya bertanya harga & stok (belum memesan). Pemesanan mengikat baru dikirim setelah Gerbang 2 disetujui.',
              style: tt.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatCard(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isTelegramLive = run.activeChannelCode == 'telegram';
    final visible = (_chatExpanded || run.chatTranscript.length <= 4)
        ? run.chatTranscript
        : run.chatTranscript.take(4).toList();

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 3,
            title: 'Obrolan & Penawaran',
            subtitle: isTelegramLive
                ? 'Telegram 2 arah aktif • balasan toko langsung hitung ulang margin'
                : 'Balasan toko dibaca sebagai DATA pasif • maks 2 putaran tawar',
            trailing: _PillBadge(
              text: isTelegramLive ? 'Telegram Live' : 'kanal: ${run.activeChannelCode}',
              bg: cs.primaryContainer,
              fg: cs.primary,
            ),
          ),
          if (run.channelFallbackNotice != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  if (c.isPollingTelegram) ...[
                    SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      run.channelFallbackNotice!,
                      style: tt.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isTelegramLive) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: c.isCheckingTelegram
                          ? null
                          : () => c.pollTelegramRepliesNow(silent: false),
                      icon: c.isCheckingTelegram
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync_rounded, size: 16),
                      label: Text(
                        c.isCheckingTelegram
                            ? 'Mengecek...'
                            : 'Cek Balasan Telegram',
                        style: tt.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                if (c.isPollingTelegram) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 38,
                    child: TextButton(
                      onPressed: c.stopTelegramPolling,
                      child: const Text('Jeda'),
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 10),
          ...visible.map((m) => _ChatBubble(m)),
          if (run.chatTranscript.length > 4) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => setState(() => _chatExpanded = !_chatExpanded),
                child: Text(
                  _chatExpanded
                      ? 'Ringkas Obrolan'
                      : 'Lihat semua ${run.chatTranscript.length} pesan',
                ),
              ),
            ),
          ],
          if (isTelegramLive) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _liveChatCtrl,
                    minLines: 1,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Kirim nego / pesan ke Telegram...',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 42,
                  width: 42,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: c.isSendingTelegram
                        ? null
                        : () {
                            final txt = _liveChatCtrl.text.trim();
                            if (txt.isEmpty) return;
                            _liveChatCtrl.clear();
                            c.sendCustomTelegramMessage(txt);
                          },
                    child: c.isSendingTelegram
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.onPrimary,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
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
          ? cs.error.withValues(alpha: 0.55)
          : cs.primary.withValues(alpha: 0.5),
      borderWidth: 1.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 4,
            title: 'Modal per Porsi',
            subtitle:
                '${run.portions} porsi • harga jual ${formatRupiah(bd.sellPricePerPortion)}',
            isError: over,
            trailing: _PillBadge(
              text: formatPercent(bd.costRatio),
              bg: over ? cs.errorContainer : cs.primaryContainer,
              fg: over ? cs.error : cs.primary,
            ),
          ),
          const SizedBox(height: 12),
          // Margin Ratio Bar
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  Container(
                    height: 12,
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
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0%', style: tt.labelSmall),
              Text(
                'Garis batas aman ${(bd.maxCostRatio * 100).round()}%',
                style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text('${(visualMax * 100).round()}%', style: tt.labelSmall),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ...bd.items.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: tt.bodyMedium),
                        Text(
                          formatRupiah(e.value),
                          style: tt.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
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
                      Text('Biaya tetap bumbu & kemasan', style: tt.bodyMedium),
                      Text(
                        formatRupiah(bd.fixedCostPerPortion),
                        style:
                            tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total modal / porsi',
                          style: tt.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Batas aman ${formatRupiah(bd.maxAllowedCost)} (${(bd.maxCostRatio * 100).round()}%)',
                          style: tt.labelSmall,
                        ),
                      ],
                    ),
                    Text(
                      formatRupiah(bd.totalCostPerPortion),
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: over ? cs.error : cs.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: (over ? cs.errorContainer : cs.primaryContainer)
                  .withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              over
                  ? 'Melebihi batas ${formatRupiah(bd.excessPerPortion)}/porsi (${formatRupiah(bd.excessPerPortion * run.portions)}/hari). Ketuk solusi hemat di bawah agar untung tetap aman.'
                  : 'Modal sudah aman di bawah batas ${(bd.maxCostRatio * 100).round()}%. Kamu bisa langsung lanjut menyetujui Gerbang 2 di Langkah 5.',
              style: tt.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: over ? cs.error : cs.primary,
              ),
            ),
          ),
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
          _StepHeader(
            number: 4,
            title: over ? 'Solusi Hemat Margin' : 'Opsi Hemat Tambahan',
            subtitle: over
                ? 'Ketuk paket atau opsi di bawah untuk menurunkan modal'
                : 'Opsional — modal saat ini sudah sesuai target',
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: run.rescueCombos.map((combo) {
                final active = run.appliedRescueIds.length ==
                        combo.optionIds.length &&
                    run.appliedRescueIds.containsAll(combo.optionIds);
                final parts = combo.label.split(':');
                final badge = parts.length == 2 ? parts[0].trim() : 'Paket';
                final main =
                    parts.length == 2 ? parts[1].trim() : combo.label;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: combo == run.rescueCombos.last ? 0 : 10,
                    ),
                    child: InkWell(
                      onTap: () => c.applyRescueCombo(combo.optionIds),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: active
                              ? cs.primary
                              : cs.secondaryContainer.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: active
                                ? cs.primary
                                : cs.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              badge,
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: active ? cs.onPrimary : cs.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              main,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: active ? cs.onPrimary : cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Jadi ${formatPercent(combo.resultingRatio)}',
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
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
          ),
          const SizedBox(height: 10),
          ...run.rescueOptions.map((opt) {
            final selected = run.appliedRescueIds.contains(opt.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => c.toggleRescueOption(opt.id),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected
                        ? cs.primaryContainer.withValues(alpha: 0.65)
                        : cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      width: selected ? 1.5 : 1,
                      color: selected
                          ? cs.primary
                          : cs.outline.withValues(alpha: 0.85),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected ? cs.primary : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Opsi ${opt.number}: ${opt.title}',
                              style: tt.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(opt.detail, style: tt.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? cs.primary : cs.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          formatPercent(opt.newCostRatio),
                          style: tt.labelMedium?.copyWith(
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

  Widget _buildGate2Card(
    BuildContext context,
    JinawiController c,
    ProcurementRun run,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final checklist = c.shoppingListText;

    return _SectionCard(
      borderWidth: 2,
      borderColor: switch (run.approvalStatus) {
        ApprovalStatus.confirmed => JinawiColors.emeraldPrimary,
        ApprovalStatus.mismatchHeld => cs.error,
        _ => cs.primary.withValues(alpha: 0.5),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            number: 5,
            title: 'Gerbang 2: Setujui & Pesan',
            subtitle:
                'Level L2 • periksa keranjang, margin & hash sebelum pesan final',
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
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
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
                              style: tt.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(item.lineTotalWithShipping),
                        style:
                            tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      IconButton(
                        onPressed: () {
                          final msg = c.buildQuoteMessageFor(item);
                          if (c.profile.whatsappMode == WhatsAppMode.telegram ||
                              TelegramChannelAdapter.isConfigured()) {
                            c.sendCustomTelegramMessage(msg);
                            return;
                          }
                          final store = run.quotes
                              .where((q) => q.store.id == item.storeId)
                              .firstOrNull
                              ?.store;
                          if (store != null) {
                            launchUrl(
                              c.buildWhatsAppQuoteUri(store, msg),
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                        icon: Icon(Icons.chat_rounded,
                            color: cs.primary, size: 18),
                      ),
                    ],
                  ),
                  if (item.purchaseOptions.length > 1) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Pilih bentuk beli (bisa diubah sesuai kenyamanan dapur):',
                      style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: item.purchaseOptions.map((opt) {
                          final isSelected = opt.id == item.purchaseOptionId;
                          final star = opt.isAiRecommended ? ' ★' : '';
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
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
                      const SizedBox(height: 4),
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
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.lock_rounded, size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Terkunci SHA-256 (${run.cartHash.substring(0, 12)}…) • tidak pernah bayar otomatis',
                  style: tt.labelSmall?.copyWith(fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Scenario C Mismatch Hold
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
              height: 46,
              child: OutlinedButton.icon(
                onPressed: widget.onOpenCompare,
                icon: const Icon(Icons.storefront_rounded, size: 17),
                label: const Text('Bandingkan Paket (1 Toko vs Pecah)'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 52,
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
                height: 46,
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

          // Shopping List Checklist
          if (run.approvalStatus == ApprovalStatus.confirmed &&
              checklist != null &&
              checklist.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Belanja Siap Kirim',
                    style: tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    checklist,
                    style: tt.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      height: 1.4,
                      color: cs.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            final uri = Uri.parse(
                              'https://wa.me/?text=${Uri.encodeComponent(checklist)}',
                            );
                            launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          },
                          icon: const Icon(Icons.chat_rounded, size: 16),
                          label: const Text('Kirim WA'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Share.share(checklist),
                          icon: const Icon(Icons.share_rounded, size: 16),
                          label: const Text('Bagikan'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: checklist));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Daftar belanja disalin'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.content_copy_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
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

class _ChatBubble extends StatelessWidget {
  final StoreChatMessage message;
  const _ChatBubble(this.message);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isAgent = message.fromAgent;
    final bg = isAgent
        ? (message.isBindingOrder
            ? cs.primary
            : cs.primaryContainer.withValues(alpha: 0.85))
        : cs.surfaceContainerHighest.withValues(alpha: 0.65);
    final fg = isAgent
        ? (message.isBindingOrder ? cs.onPrimary : cs.onPrimaryContainer)
        : cs.onSurface;

    return Align(
      alignment: isAgent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAgent ? 'Agen → ${message.storeName}' : message.storeName,
              style: tt.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: fg.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 3),
            Text(message.text, style: tt.bodySmall?.copyWith(color: fg)),
            const SizedBox(height: 3),
            Text(
              '${message.timestampLabel} • kanal ${message.channelCode}',
              style: tt.labelSmall?.copyWith(
                fontSize: 9.5,
                color: fg.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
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

