import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import '../../domain/models.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';
import '../localization.dart';

/// Dedicated full-screen AI / Telegram chat room per store so Halaman 2 (Toko)
/// stays clean and uncluttered even when negotiating with multiple stores.
class StoreChatScreen extends StatefulWidget {
  final String? initialStoreId;

  const StoreChatScreen({super.key, this.initialStoreId});

  @override
  State<StoreChatScreen> createState() => _StoreChatScreenState();
}

class _StoreChatScreenState extends State<StoreChatScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  String? _selectedStoreId;

  @override
  void initState() {
    super.initState();
    _selectedStoreId = widget.initialStoreId;
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JinawiController>();
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final run = c.activeRun;
    final allMessages = run?.chatTranscript ?? const <StoreChatMessage>[];

    // Collect distinct stores present in chat transcript
    final storeNamesById = <String, String>{};
    for (final m in allMessages) {
      storeNamesById[m.storeId] = m.storeName;
    }
    final storeIds = storeNamesById.keys.toList();
    final activeFilter = (_selectedStoreId != null &&
            storeNamesById.containsKey(_selectedStoreId))
        ? _selectedStoreId
        : null;

    final filteredMessages = activeFilter == null
        ? allMessages
        : allMessages.where((m) => m.storeId == activeFilter).toList();

    final isTelegramLive = run?.activeChannelCode == 'telegram';
    final bottomPad = MediaQuery.of(context).padding.bottom;
    // When only one store is in the room we can target it automatically; with
    // multiple stores the owner must pick a store tab before sending.
    final composerStoreId =
        activeFilter ?? (storeIds.length == 1 ? storeIds.first : null);
    final canSendCustomMessage = composerStoreId != null;

    if (c.pendingNegotiationFinishAlert && run != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !c.pendingNegotiationFinishAlert) return;
        c.dismissNegotiationFinishAlert();
        showDialog(
          context: context,
          builder: (dialogCtx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Negosiasi Selesai'),
            content: const Text(
              'Harga dari toko sudah final. Kembali ke halaman utama untuk meninjau Margin dan mengambil keputusan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Tetap di Chat'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Kembali & Cek Margin'),
              ),
            ],
          ),
        );
      });
    }

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: activeFilter != null
                ? (storeNamesById[activeFilter] ?? 'Riwayat Chat Toko')
                : 'Riwayat Chat Toko',
            subtitle: isTelegramLive
                ? (c.liveNegotiationFinished
                    ? 'Harga final diterima • siap ke Margin'
                    : 'Telegram Live • Agen aktif memantau')
                : 'Log percakapan agen dengan toko',
            onBack: () => Navigator.of(context).pop(),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (allMessages.isNotEmpty)
                  IconButton(
                    onPressed: c.clearChatHistory,
                    icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                    tooltip: tr('Hapus Riwayat Chat'),
                  ),
                if (isTelegramLive)
                  IconButton(
                    onPressed: c.isCheckingTelegram
                        ? null
                        : () => c.pollTelegramRepliesNow(silent: false),
                    icon: c.isCheckingTelegram
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.primary,
                            ),
                          )
                        : Icon(Icons.sync_rounded, color: cs.primary),
                    tooltip: tr('Cek Balasan Telegram'),
                  ),
              ],
            ),
          ),

          // Store Switcher Tabs (if chatting with multiple stores)
          if (storeIds.length > 1)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text('Semua (${allMessages.length})'),
                      selected: activeFilter == null,
                      onSelected: (_) => setState(() => _selectedStoreId = null),
                    ),
                  ),
                  ...storeIds.map((sid) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(storeNamesById[sid] ?? sid),
                        selected: activeFilter == sid,
                        onSelected: (_) =>
                            setState(() => _selectedStoreId = sid),
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Live Status Banner
          if (c.liveAgentEventBanner != null ||
              (run?.channelFallbackNotice != null &&
                  run!.channelFallbackNotice!.isNotEmpty))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.liveAgentEventIsAlert
                      ? cs.errorContainer.withValues(alpha: 0.75)
                      : cs.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    if (c.isPollingTelegram && !c.liveNegotiationFinished) ...[
                      SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else ...[
                      Icon(
                        c.liveNegotiationFinished
                            ? Icons.check_circle_rounded
                            : Icons.smart_toy_rounded,
                        size: 16,
                        color: c.liveAgentEventIsAlert ? cs.error : cs.primary,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        c.liveAgentEventBanner ??
                            run?.channelFallbackNotice ??
                            '',
                        style: tt.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: c.liveAgentEventIsAlert
                              ? cs.onErrorContainer
                              : cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Chat Messages List
          Expanded(
            child: filteredMessages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.forum_outlined,
                              size: 44,
                              color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
                          const SizedBox(height: 10),
                          Text(
                            'Belum ada percakapan dengan toko.',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Setujui Gerbang 1 agar agen mulai menanyakan stok & harga ke toko.',
                            textAlign: TextAlign.center,
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    itemCount: filteredMessages.length,
                    itemBuilder: (_, idx) {
                      final m = filteredMessages[idx];
                      final isAgent = m.fromAgent;
                      final bg = isAgent
                          ? (m.isBindingOrder
                              ? cs.primary
                              : cs.primaryContainer.withValues(alpha: 0.85))
                          : cs.surfaceContainerHighest.withValues(alpha: 0.7);
                      final fg = isAgent
                          ? (m.isBindingOrder
                              ? cs.onPrimary
                              : cs.onPrimaryContainer)
                          : cs.onSurface;
                      return Align(
                        alignment: isAgent
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 10,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.84,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(isAgent ? 18 : 4),
                              bottomRight: Radius.circular(isAgent ? 4 : 18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAgent ? 'Agen Jinawi' : m.storeName,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: fg.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.text,
                                style: tt.bodySmall?.copyWith(
                                  color: fg,
                                  height: 1.38,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${m.timestampLabel} • ${m.channelCode}',
                                style: tt.labelSmall?.copyWith(
                                  fontSize: 9.5,
                                  color: fg.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Live Telegram Composer
          if (isTelegramLive)
            Container(
              padding:
                  EdgeInsets.fromLTRB(14, 8, 14, math.max(12, bottomPad + 6)),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outline.withValues(alpha: 0.7)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: canSendCustomMessage
                            ? tr('Kirim pesan tambahan ke Telegram...')
                            : tr('Pilih salah satu toko dulu untuk mengirim pesan...'),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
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
                        shape: const CircleBorder(),
                      ),
                      onPressed:
                          c.isSendingTelegram || !canSendCustomMessage
                              ? null
                              : () {
                                  final txt = _msgCtrl.text.trim();
                                  if (txt.isEmpty) return;
                                  _msgCtrl.clear();
                                  c.sendCustomTelegramMessage(
                                    txt,
                                    storeId: composerStoreId,
                                  );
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
            ),
        ],
      ),
    );
  }
}

