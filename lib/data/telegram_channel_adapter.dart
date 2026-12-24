import 'dart:convert';
import 'package:http/http.dart' as http;

sealed class ChannelSendResult {
  const ChannelSendResult();
}

class SentTelegram extends ChannelSendResult {
  final String note;
  const SentTelegram(this.note);
}

class FallbackToSim extends ChannelSendResult {
  final String reason;
  const FallbackToSim(this.reason);
}

/// Lightweight HTTP adapter for the official Telegram Bot API.
/// Reads TELEGRAM_BOT_TOKEN exclusively via --dart-define (never hardcoded).
/// Falls back gracefully to simulation if unset or offline.
class TelegramChannelAdapter {
  TelegramChannelAdapter._();

  static const String _envToken =
      String.fromEnvironment('TELEGRAM_BOT_TOKEN', defaultValue: '');
  static const String _placeholder = 'TELEGRAM_BOT_TOKEN_DEFAULT_VALUE';
  static final RegExp _validChatIdRegex = RegExp(r'^-?\d{5,20}$');

  static String _normalizedToken() {
    final raw = _envToken.trim().replaceAll('"', '');
    return (raw.isEmpty || raw == _placeholder) ? '' : raw;
  }

  static bool isConfigured() => _normalizedToken().isNotEmpty;

  static Future<ChannelSendResult> sendMessage({
    required String? chatId,
    required String text,
  }) async {
    final token = _normalizedToken();
    if (token.isEmpty) {
      return const FallbackToSim(
        'Token Telegram belum diatur di --dart-define — memakai balasan simulasi.',
      );
    }
    final cleanChatId = (chatId ?? '').trim();
    if (!_validChatIdRegex.hasMatch(cleanChatId)) {
      return const FallbackToSim(
        'Toko uji belum terhubung ke Bot Telegram (Start dulu) — memakai simulasi.',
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
        return const SentTelegram('Pesan terkirim lewat Telegram Bot API.');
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

