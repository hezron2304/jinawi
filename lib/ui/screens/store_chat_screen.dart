import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import '../../domain/models.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';
import '../localization.dart';
import '../theme/jinawi_theme.dart';

/// Dedicated full-screen AI / Telegram / WhatsApp chat room per store.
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

  String _channelLabel(WhatsAppMode mode) {
    return switch (mode) {
      WhatsAppMode.telegram => 'Telegram',
      WhatsAppMode.link => 'WhatsApp',
      WhatsAppMode.sim => 'Simulasi',
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JinawiController>();
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final run = c.activeRun;
    final allMessages = run?.chatTranscript ?? const <StoreChatMessage>[];
    final currentMode = c.profile.whatsappMode;

    // Collect distinct stores present in chat transcript
    final storeNamesById = <String, String>{};
    final storeCountById = <String, int>{};
    for (final m in allMessages) {
      storeNamesById[m.storeId] = m.storeName;
      storeCountById[m.storeId] = (storeCountById[m.storeId] ?? 0) + 1;
    }
    final storeIds = storeNamesById.keys.toList();
    final activeFilter = (_selectedStoreId != null &&
            storeNamesById.containsKey(_selectedStoreId))
        ? _selectedStoreId
        : null;

    final filteredMessages = activeFilter == null
        ? allMessages
        : allMessages.where((m) => m.storeId == activeFilter).toList();

    final isTelegramLive = run?.activeChannelCode == 'telegram' ||
        currentMode == WhatsAppMode.telegram;
    final bottomPad = MediaQuery.of(context).padding.bottom;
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
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
                ? (storeNamesById[activeFilter] ?? 'Chat Toko')
                : 'Chat Toko',
            subtitle: isTelegramLive
                ? (c.liveNegotiationFinished
                    ? 'Harga final diterima • siap ke Margin'
                    : 'Telegram Live • Agen aktif memantau')
                : 'Mode ${_channelLabel(currentMode)} • Percakapan agen & toko',
            onBack: () => Navigator.of(context).pop(),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _showAddStoreQuickSheet(context, c),
                  icon: Icon(Icons.person_add_alt_1_rounded, color: cs.primary),
                  tooltip: tr('Tambah Toko Langganan'),
                ),
                IconButton(
                  onPressed: () async {
                    await c.syncActiveChatToHistory();
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChatHistoryScreen(),
                      ),
                    );
                  },
                  icon: Icon(Icons.history_rounded, color: cs.primary),
                  tooltip: tr('Riwayat Chat'),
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

          // Store Switcher Pills (if chatting with multiple stores)
          if (storeIds.length > 1)
            SizedBox(
              height: 44,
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
                    final cnt = storeCountById[sid] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        avatar: Icon(
                          Icons.storefront_rounded,
                          size: 16,
                          color: activeFilter == sid
                              ? cs.onPrimaryContainer
                              : cs.primary,
                        ),
                        label: Text('${storeNamesById[sid] ?? sid} ($cnt)'),
                        selected: activeFilter == sid,
                        onSelected: (_) =>
                            setState(() => _selectedStoreId = sid),
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Chat Messages List
          Expanded(
            child: filteredMessages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: cs.outline.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                currentMode == WhatsAppMode.telegram
                                    ? Icons.send_rounded
                                    : Icons.forum_rounded,
                                size: 30,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Belum ada percakapan dengan toko',
                              textAlign: TextAlign.center,
                              style: tt.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Saat ini mode aktif adalah ${_channelLabel(currentMode)}. Mulai pesanan di Penjaga Margin agar agen menghubungi toko otomatis.',
                              textAlign: TextAlign.center,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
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
                              ? JinawiColors.emeraldDark
                              : JinawiColors.emeraldPrimary)
                          : cs.surface;
                      final fg = isAgent ? Colors.white : cs.onSurface;
                      final subFg = isAgent
                          ? Colors.white.withValues(alpha: 0.78)
                          : cs.onSurfaceVariant;

                      return Align(
                        alignment: isAgent
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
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
                            border: isAgent
                                ? null
                                : Border.all(
                                    color: cs.outline.withValues(alpha: 0.65),
                                  ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isAgent
                                        ? Icons.auto_awesome_rounded
                                        : Icons.storefront_rounded,
                                    size: 13,
                                    color: subFg,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      isAgent ? 'Agen Jinawi' : m.storeName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: subFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                m.text,
                                style: tt.bodySmall?.copyWith(
                                  color: fg,
                                  height: 1.42,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${m.timestampLabel} • ${m.channelCode}',
                                    style: tt.labelSmall?.copyWith(
                                      fontSize: 9.5,
                                      color: subFg,
                                    ),
                                  ),
                                ],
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
                  EdgeInsets.fromLTRB(14, 10, 14, math.max(12, bottomPad + 8)),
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
                            : tr('Pilih tab toko di atas untuk kirim pesan'),
                        filled: true,
                        fillColor:
                            cs.surfaceContainerHighest.withValues(alpha: 0.55),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: canSendCustomMessage
                        ? JinawiColors.emeraldPrimary
                        : cs.surfaceContainerHighest,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: canSendCustomMessage
                          ? () {
                              final txt = _msgCtrl.text.trim();
                              if (txt.isEmpty) return;
                              _msgCtrl.clear();
                              if (run?.approvalStatus ==
                                      ApprovalStatus.confirmed &&
                                  !c.isOrderReceived) {
                                c.reportDeliveryIssueToStore(
                                  issueText: txt,
                                  storeId: composerStoreId,
                                );
                              } else {
                                c.sendCustomTelegramMessage(
                                  txt,
                                  storeId: composerStoreId,
                                );
                              }
                            }
                          : null,
                      icon: Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: canSendCustomMessage
                            ? Colors.white
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showAddStoreQuickSheet(BuildContext context, JinawiController c) {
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
}

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JinawiController>();
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final sessions = c.chatHistorySessions;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: _selectionMode
                ? 'Pilih Riwayat (${_selectedIds.length})'
                : 'Riwayat Chat',
            subtitle: _selectionMode
                ? 'Pilih riwayat yang ingin dihapus'
                : '${sessions.length} sesi percakapan tersimpan',
            onBack: () {
              if (_selectionMode) {
                setState(() {
                  _selectionMode = false;
                  _selectedIds.clear();
                });
              } else {
                Navigator.of(context).pop();
              }
            },
            trailing: sessions.isEmpty
                ? null
                : _selectionMode
                    ? TextButton(
                        onPressed: () {
                          setState(() {
                            if (_selectedIds.length == sessions.length) {
                              _selectedIds.clear();
                            } else {
                              _selectedIds
                                ..clear()
                                ..addAll(sessions.map((s) => s.id));
                            }
                          });
                        },
                        child: Text(
                          _selectedIds.length == sessions.length
                              ? 'Batal Semua'
                              : 'Pilih Semua',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      )
                    : IconButton(
                        onPressed: () => setState(() {
                          _selectionMode = true;
                          _selectedIds.clear();
                        }),
                        icon: Icon(Icons.delete_outline_rounded,
                            color: cs.error),
                        tooltip: tr('Pilih Riwayat untuk Dihapus'),
                      ),
          ),
          Expanded(
            child: sessions.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 48,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada riwayat chat',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Percakapan agen dengan toko akan otomatis tersimpan di sini per sesi.',
                            textAlign: TextAlign.center,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      (_selectionMode ? 90 : 24) + bottomPad,
                    ),
                    itemCount: sessions.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: cs.outline.withValues(alpha: 0.16),
                    ),
                    itemBuilder: (_, idx) {
                      final s = sessions[idx];
                      final selected = _selectedIds.contains(s.id);
                      final storesText = s.storeNames.isEmpty
                          ? 'Toko'
                          : '${s.storeNames.length} toko • ${s.storeNames.join(', ')}';
                      final lastMsg = s.messages.isNotEmpty
                          ? s.messages.last.text
                          : '';

                      return InkWell(
                        onTap: () {
                          if (_selectionMode) {
                            _toggleSelect(s.id);
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ChatHistoryDetailScreen(session: s),
                              ),
                            );
                          }
                        },
                        onLongPress: () {
                          if (!_selectionMode) {
                            setState(() {
                              _selectionMode = true;
                              _selectedIds.add(s.id);
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_selectionMode) ...[
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 2, right: 12),
                                  child: Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: selected
                                        ? cs.error
                                        : cs.onSurfaceVariant
                                            .withValues(alpha: 0.55),
                                    size: 22,
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  width: 40,
                                  height: 40,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer
                                        .withValues(alpha: 0.65),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.forum_rounded,
                                    size: 20,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            s.dateLabel,
                                            style: tt.labelSmall?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: cs.primary,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${s.messages.length} pesan',
                                          style: tt.labelSmall?.copyWith(
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      storesText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (lastMsg.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        lastMsg,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.bodySmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!_selectionMode)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8, top: 8),
                                  child: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: cs.onSurfaceVariant
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_selectionMode)
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomPad),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outline.withValues(alpha: 0.35)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _selectionMode = false;
                        _selectedIds.clear();
                      }),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _selectedIds.isEmpty
                          ? null
                          : () async {
                              final toDelete = Set<String>.from(_selectedIds);
                              await c.deleteChatHistorySessions(toDelete);
                              if (!mounted) return;
                              setState(() {
                                _selectionMode = false;
                                _selectedIds.clear();
                              });
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text('Hapus (${_selectedIds.length})'),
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

class ChatHistoryDetailScreen extends StatefulWidget {
  final ChatHistorySession session;

  const ChatHistoryDetailScreen({super.key, required this.session});

  @override
  State<ChatHistoryDetailScreen> createState() =>
      _ChatHistoryDetailScreenState();
}

class _ChatHistoryDetailScreenState extends State<ChatHistoryDetailScreen> {
  String? _selectedStoreId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final allMessages = widget.session.messages;

    final storeNamesById = <String, String>{};
    final storeCountById = <String, int>{};
    for (final m in allMessages) {
      storeNamesById[m.storeId] = m.storeName;
      storeCountById[m.storeId] = (storeCountById[m.storeId] ?? 0) + 1;
    }
    final storeIds = storeNamesById.keys.toList();
    final activeFilter = (_selectedStoreId != null &&
            storeNamesById.containsKey(_selectedStoreId))
        ? _selectedStoreId
        : null;
    final filteredMessages = activeFilter == null
        ? allMessages
        : allMessages.where((m) => m.storeId == activeFilter).toList();

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: widget.session.title,
            subtitle: widget.session.dateLabel,
            onBack: () => Navigator.of(context).pop(),
          ),
          if (storeIds.length > 1)
            SizedBox(
              height: 44,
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
                    final cnt = storeCountById[sid] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${storeNamesById[sid] ?? sid} ($cnt)'),
                        selected: activeFilter == sid,
                        onSelected: (_) =>
                            setState(() => _selectedStoreId = sid),
                      ),
                    );
                  }),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              itemCount: filteredMessages.length,
              itemBuilder: (_, idx) {
                final m = filteredMessages[idx];
                final isAgent = m.fromAgent;
                final bg = isAgent
                    ? (m.isBindingOrder
                        ? JinawiColors.emeraldDark
                        : JinawiColors.emeraldPrimary)
                    : cs.surface;
                final fg = isAgent ? Colors.white : cs.onSurface;
                final subFg = isAgent
                    ? Colors.white.withValues(alpha: 0.78)
                    : cs.onSurfaceVariant;

                return Align(
                  alignment:
                      isAgent ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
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
                      border: isAgent
                          ? null
                          : Border.all(
                              color: cs.outline.withValues(alpha: 0.65),
                            ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isAgent
                                  ? Icons.auto_awesome_rounded
                                  : Icons.storefront_rounded,
                              size: 13,
                              color: subFg,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isAgent ? 'Agen Jinawi' : m.storeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: subFg,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          m.text,
                          style: tt.bodySmall?.copyWith(
                            color: fg,
                            height: 1.42,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${m.timestampLabel} • ${m.channelCode}',
                          style: tt.labelSmall?.copyWith(
                            fontSize: 9.5,
                            color: subFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
