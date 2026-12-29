import 'dart:convert';
import 'package:flutter/services.dart';

/// Loads API keys from either `--dart-define` / `--dart-define-from-file`
/// OR the local gitignored asset `assets/config/local_secrets.json`.
/// This allows running plain `flutter run` or IDE Play button without
/// ever committing secrets to git.
class LocalSecrets {
  LocalSecrets._();

  static const String _envGeminiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String _envTelegramToken =
      String.fromEnvironment('TELEGRAM_BOT_TOKEN', defaultValue: '');
  static const String _envTelegramChatId =
      String.fromEnvironment('TELEGRAM_CHAT_ID', defaultValue: '');

  static String _fileGeminiKey = '';
  static String _fileTelegramToken = '';
  static String _fileTelegramChatId = '';
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      const assetPath = 'assets/config/local_secrets.json';
      // The secrets file is optional and gitignored; check the manifest first
      // so web builds don't log a noisy 404 when it is absent.
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      if (!manifest.listAssets().contains(assetPath)) return;
      final raw = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _fileGeminiKey = (decoded['GEMINI_API_KEY'] as String? ?? '').trim();
        _fileTelegramToken =
            (decoded['TELEGRAM_BOT_TOKEN'] as String? ?? '').trim();
        _fileTelegramChatId =
            (decoded['TELEGRAM_CHAT_ID'] as String? ?? '').trim();
      }
    } catch (_) {
      // Optional file absent (e.g., fresh clone or unit tests) — ignore cleanly.
    }
  }

  static String get geminiApiKey =>
      _envGeminiKey.trim().isNotEmpty ? _envGeminiKey.trim() : _fileGeminiKey;

  static String get telegramBotToken => _envTelegramToken.trim().isNotEmpty
      ? _envTelegramToken.trim()
      : _fileTelegramToken;

  static String get telegramChatId => _envTelegramChatId.trim().isNotEmpty
      ? _envTelegramChatId.trim()
      : _fileTelegramChatId;
}

