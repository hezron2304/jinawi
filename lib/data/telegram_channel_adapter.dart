import 'dart:convert';
import 'package:http/http.dart' as http;
import 'local_secrets.dart';

sealed class ChannelSendResult {
  const ChannelSendResult();
}

class SentTelegram extends ChannelSendResult {
  final String note;
  final String chatId;
  const SentTelegram(this.note, {required this.chatId});
}

class FallbackToSim extends ChannelSendResult {
  final String reason;
  const FallbackToSim(this.reason);
}

class TelegramIncomingMessage {
  final int updateId;
  final String chatId;
  final String senderName;
  final String text;
  final DateTime timestamp;

  const TelegramIncomingMessage({
    required this.updateId,
    required this.chatId,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });
}

/// Lightweight 2-way HTTP adapter for the official Telegram Bot API (100% free).
/// Reads TELEGRAM_BOT_TOKEN & optional TELEGRAM_CHAT_ID via --dart-define / --dart-define-from-file.
/// Supports both sending real inquiries/orders and polling real store replies via getUpdates.
class TelegramChannelAdapter {
  TelegramChannelAdapter._();

  static const String _placeholder = 'TELEGRAM_BOT_TOKEN_DEFAULT_VALUE';
  static final RegExp _validChatIdRegex = RegExp(r'^-?\d{5,20}$');

  static String? _cachedAutoChatId;

  static String _normalizedToken() {
    final raw = LocalSecrets.telegramBotToken.trim().replaceAll('"', '');
    return (raw.isEmpty || raw == _placeholder) ? '' : raw;
  }

  static String get defaultChatId =>
      LocalSecrets.telegramChatId.trim().replaceAll('"', '').isNotEmpty
          ? LocalSecrets.telegramChatId.trim().replaceAll('"', '')
          : (_cachedAutoChatId ?? '');

  static bool isConfigured() => _normalizedToken().isNotEmpty;

  /// Whether [value] looks like a numeric Telegram chat ID (private or group).
  static bool isValidChatId(String? value) =>
      _validChatIdRegex.hasMatch((value ?? '').trim());

  /// Automatically discovers the latest chat_id from Telegram getUpdates
  /// after the user opens their bot and taps Start.
  static Future<String?> fetchLatestChatId() async {
    final token = _normalizedToken();
    if (token.isEmpty) return null;
    try {
      final uri = Uri.parse('https://api.telegram.org/bot$token/getUpdates');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['ok'] != true) return null;
      final results = body['result'] as List<dynamic>? ?? const [];
      for (final item in results.reversed) {
        if (item is! Map<String, dynamic>) continue;
        final msg = (item['message'] ?? item['edited_message'])
            as Map<String, dynamic>?;
        final chat = msg?['chat'] as Map<String, dynamic>?;
        final id = chat?['id']?.toString();
        if (id != null && _validChatIdRegex.hasMatch(id)) {
          _cachedAutoChatId = id;
          return id;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Returns the latest update_id currently in Telegram's queue so subsequent
  /// polling only reads fresh replies sent after an inquiry.
  static Future<int> fetchLatestUpdateId() async {
    final token = _normalizedToken();
    if (token.isEmpty) return 0;
    try {
      final uri = Uri.parse('https://api.telegram.org/bot$token/getUpdates');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) return 0;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['ok'] != true) return 0;
      final results = body['result'] as List<dynamic>? ?? const [];
      int maxId = 0;
      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final id = (item['update_id'] as num?)?.toInt() ?? 0;
        if (id > maxId) maxId = id;
      }
      return maxId;
    } catch (_) {
      return 0;
    }
  }

  /// Polls new incoming text replies from Telegram after [afterUpdateId].
  /// Filters out bot commands (starting with `/`) and optionally restricts to [chatId].
  static Future<List<TelegramIncomingMessage>> pollIncomingReplies({
    required int afterUpdateId,
    String? chatId,
  }) async {
    final token = _normalizedToken();
    if (token.isEmpty) return const [];
    try {
      final offsetParam = afterUpdateId > 0 ? '?offset=${afterUpdateId + 1}' : '';
      final uri =
          Uri.parse('https://api.telegram.org/bot$token/getUpdates$offsetParam');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['ok'] != true) return const [];
      final results = body['result'] as List<dynamic>? ?? const [];
      final filterChat = (chatId ?? '').trim();
      final incoming = <TelegramIncomingMessage>[];

      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final updateId = (item['update_id'] as num?)?.toInt() ?? 0;
        if (updateId <= afterUpdateId) continue;
        final msg = (item['message'] ?? item['edited_message'])
            as Map<String, dynamic>?;
        if (msg == null) continue;
        final text = (msg['text'] as String? ?? '').trim();
        if (text.isEmpty || text.startsWith('/')) continue;
        final chat = msg['chat'] as Map<String, dynamic>?;
        final msgChatId = chat?['id']?.toString() ?? '';
        if (filterChat.isNotEmpty && msgChatId != filterChat) continue;

        final from = msg['from'] as Map<String, dynamic>?;
        final firstName = (from?['first_name'] as String? ?? '').trim();
        final lastName = (from?['last_name'] as String? ?? '').trim();
        final username = (from?['username'] as String? ?? '').trim();
        final senderName = [firstName, lastName].where((s) => s.isNotEmpty).join(' ');
        final displaySender = senderName.isNotEmpty
            ? senderName
            : (username.isNotEmpty ? '@$username' : 'Toko Telegram');
        final unixSec = (msg['date'] as num?)?.toInt() ?? 0;

        incoming.add(
          TelegramIncomingMessage(
            updateId: updateId,
            chatId: msgChatId,
            senderName: displaySender,
            text: text,
            timestamp: unixSec > 0
                ? DateTime.fromMillisecondsSinceEpoch(unixSec * 1000)
                : DateTime.now(),
          ),
        );
      }
      return incoming;
    } catch (_) {
      return const [];
    }
  }

  static Future<ChannelSendResult> sendMessage({
    String? chatId,
    required String text,
  }) async {
    final token = _normalizedToken();
    if (token.isEmpty) {
      return const FallbackToSim(
        'Token Telegram belum diatur di .dart_defines.json — memakai balasan simulasi.',
      );
    }

    var cleanChatId = (chatId ?? '').trim();
    if (!_validChatIdRegex.hasMatch(cleanChatId)) {
      cleanChatId = defaultChatId;
    }
    if (!_validChatIdRegex.hasMatch(cleanChatId)) {
      cleanChatId = (await fetchLatestChatId()) ?? '';
    }
    if (!_validChatIdRegex.hasMatch(cleanChatId)) {
      return const FallbackToSim(
        'Toko uji belum terhubung ke Bot Telegram (buka bot & tekan Start dulu) — memakai simulasi.',
      );
    }

    try {
      final uri = Uri.parse('https://api.telegram.org/bot$token/sendMessage');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({
              'chat_id': cleanChatId,
              'text': text.length > 3500 ? text.substring(0, 3500) : text,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return FallbackToSim(
          'Telegram HTTP ${response.statusCode} — otomatis beralih ke balasan simulasi.',
        );
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['ok'] == true) {
        return SentTelegram(
          'Terkirim real-time ke Telegram (chat $cleanChatId). Menunggu balasan toko...',
          chatId: cleanChatId,
        );
      }
      return const FallbackToSim(
        'Respon Telegram tidak valid — otomatis beralih ke simulasi.',
      );
    } catch (_) {
      return const FallbackToSim(
        'Koneksi Telegram tidak tersedia — otomatis memakai balasan simulasi.',
      );
    }
  }
}
