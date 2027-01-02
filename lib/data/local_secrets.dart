import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Loads API keys from:
/// 1) Compile-time `--dart-define` / `--dart-define-from-file`
/// 2) Local gitignored asset `assets/config/local_secrets.json`
/// 3) Saved runtime config in `SharedPreferences`
/// 4) Optional Remote Database JSON endpoint (`REMOTE_CONFIG_URL` — e.g.
///    Firebase Realtime DB / Supabase REST) so GitHub Releases can fetch
///    fresh keys without hardcoding them in public source code.
///
/// Supports 2 Gemini API keys from different accounts (`GEMINI_API_KEY` &
/// `GEMINI_API_KEY_2`) for automatic failover when Account 1 hits rate limits.
class LocalSecrets {
  LocalSecrets._();

  static const String _envGeminiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String _envGeminiKey2 =
      String.fromEnvironment('GEMINI_API_KEY_2', defaultValue: '');
  static const String _envTelegramToken =
      String.fromEnvironment('TELEGRAM_BOT_TOKEN', defaultValue: '');
  static const String _envTelegramChatId =
      String.fromEnvironment('TELEGRAM_CHAT_ID', defaultValue: '');
  static const String _envRemoteConfigUrl =
      String.fromEnvironment('REMOTE_CONFIG_URL', defaultValue: '');
  static const String _envRemoteConfigApiKey =
      String.fromEnvironment('REMOTE_CONFIG_API_KEY', defaultValue: '');

  static const String _kPrefGeminiKey1 = 'cfg_gemini_key_1';
  static const String _kPrefGeminiKey2 = 'cfg_gemini_key_2';
  static const String _kPrefTelegramToken = 'cfg_telegram_token';
  static const String _kPrefTelegramChatId = 'cfg_telegram_chat_id';
  static const String _kPrefRemoteUrl = 'cfg_remote_db_url';
  static const String _kPrefRemoteApiKey = 'cfg_remote_db_apikey';

  static String _fileGeminiKey = '';
  static String _fileGeminiKey2 = '';
  static String _fileTelegramToken = '';
  static String _fileTelegramChatId = '';
  static String _fileRemoteConfigUrl = '';
  static String _fileRemoteConfigApiKey = '';

  static String _prefGeminiKey = '';
  static String _prefGeminiKey2 = '';
  static String _prefTelegramToken = '';
  static String _prefTelegramChatId = '';
  static String _prefRemoteConfigUrl = '';
  static String _prefRemoteConfigApiKey = '';

  static String _remoteGeminiKey = '';
  static String _remoteGeminiKey2 = '';
  static String _remoteTelegramToken = '';
  static String _remoteTelegramChatId = '';
  static bool _remoteLoadedOk = false;
  static String _remoteStatusMessage = 'Belum terhubung ke database remote';

  static bool _loaded = false;

  static Future<void> load({bool forceRefreshRemote = false}) async {
    if (!_loaded) {
      _loaded = true;
      await _loadFromAsset();
      await _loadFromPrefs();
    }
    if (remoteConfigUrl.isNotEmpty && (!_remoteLoadedOk || forceRefreshRemote)) {
      await fetchFromRemoteDatabase();
    }
  }

  static Future<void> _loadFromAsset() async {
    try {
      const assetPath = 'assets/config/local_secrets.json';
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      if (!manifest.listAssets().contains(assetPath)) return;
      final raw = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _fileGeminiKey = (decoded['GEMINI_API_KEY'] as String? ?? '').trim();
        _fileGeminiKey2 = (decoded['GEMINI_API_KEY_2'] as String? ?? '').trim();
        _fileTelegramToken =
            (decoded['TELEGRAM_BOT_TOKEN'] as String? ?? '').trim();
        _fileTelegramChatId =
            (decoded['TELEGRAM_CHAT_ID'] as String? ?? '').trim();
        _fileRemoteConfigUrl =
            (decoded['REMOTE_CONFIG_URL'] as String? ?? '').trim();
        _fileRemoteConfigApiKey =
            (decoded['REMOTE_CONFIG_API_KEY'] as String? ?? '').trim();
      }
    } catch (_) {
      // Optional file absent (e.g., fresh clone or unit tests) — ignore cleanly.
    }
  }

  static Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefGeminiKey = (prefs.getString(_kPrefGeminiKey1) ?? '').trim();
      _prefGeminiKey2 = (prefs.getString(_kPrefGeminiKey2) ?? '').trim();
      _prefTelegramToken = (prefs.getString(_kPrefTelegramToken) ?? '').trim();
      _prefTelegramChatId = (prefs.getString(_kPrefTelegramChatId) ?? '').trim();
      _prefRemoteConfigUrl = (prefs.getString(_kPrefRemoteUrl) ?? '').trim();
      _prefRemoteConfigApiKey =
          (prefs.getString(_kPrefRemoteApiKey) ?? '').trim();
    } catch (_) {
      // SharedPreferences unavailable in isolated unit tests.
    }
  }

  /// Fetches API keys from a remote JSON database endpoint (Firebase Realtime
  /// DB `.json` URL, Supabase REST table URL, or custom JSON config endpoint).
  static Future<bool> fetchFromRemoteDatabase() async {
    final url = remoteConfigUrl;
    if (url.isEmpty) {
      _remoteLoadedOk = false;
      _remoteStatusMessage = 'URL database remote belum diisi';
      return false;
    }
    try {
      final headers = <String, String>{
        'Accept': 'application/json',
      };
      final apiKey = remoteConfigApiKey;
      if (apiKey.isNotEmpty) {
        headers['apikey'] = apiKey;
        headers['Authorization'] = 'Bearer $apiKey';
      }
      final resp = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        _remoteLoadedOk = false;
        _remoteStatusMessage = 'Gagal sinkronisasi (HTTP ${resp.statusCode})';
        return false;
      }
      final decoded = jsonDecode(resp.body);
      Map<String, dynamic>? map;
      if (decoded is Map<String, dynamic>) {
        map = decoded;
      } else if (decoded is List &&
          decoded.isNotEmpty &&
          decoded.first is Map<String, dynamic>) {
        // Supabase REST returns a JSON array of rows
        map = decoded.first as Map<String, dynamic>;
      }
      if (map == null) {
        _remoteLoadedOk = false;
        _remoteStatusMessage = 'Format JSON database tidak dikenali';
        return false;
      }
      _remoteGeminiKey = _readStr(map, ['GEMINI_API_KEY', 'gemini_api_key']);
      _remoteGeminiKey2 =
          _readStr(map, ['GEMINI_API_KEY_2', 'gemini_api_key_2']);
      _remoteTelegramToken =
          _readStr(map, ['TELEGRAM_BOT_TOKEN', 'telegram_bot_token']);
      _remoteTelegramChatId =
          _readStr(map, ['TELEGRAM_CHAT_ID', 'telegram_chat_id']);
      _remoteLoadedOk = true;
      _remoteStatusMessage =
          'Tersinkron dari database (${geminiApiKeys.length} kunci Gemini aktif)';
      return true;
    } catch (e) {
      _remoteLoadedOk = false;
      _remoteStatusMessage = 'Database remote tidak terjangkau (pakai cadangan lokal)';
      return false;
    }
  }

  static String _readStr(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return '';
  }

  static Future<void> saveRuntimeOverrides({
    String? geminiKey1,
    String? geminiKey2,
    String? telegramBotToken,
    String? telegramChatId,
    String? remoteUrl,
    String? remoteApiKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (geminiKey1 != null) {
      _prefGeminiKey = geminiKey1.trim();
      await prefs.setString(_kPrefGeminiKey1, _prefGeminiKey);
    }
    if (geminiKey2 != null) {
      _prefGeminiKey2 = geminiKey2.trim();
      await prefs.setString(_kPrefGeminiKey2, _prefGeminiKey2);
    }
    if (telegramBotToken != null) {
      _prefTelegramToken = telegramBotToken.trim();
      await prefs.setString(_kPrefTelegramToken, _prefTelegramToken);
    }
    if (telegramChatId != null) {
      _prefTelegramChatId = telegramChatId.trim();
      await prefs.setString(_kPrefTelegramChatId, _prefTelegramChatId);
    }
    if (remoteUrl != null) {
      _prefRemoteConfigUrl = remoteUrl.trim();
      await prefs.setString(_kPrefRemoteUrl, _prefRemoteConfigUrl);
    }
    if (remoteApiKey != null) {
      _prefRemoteConfigApiKey = remoteApiKey.trim();
      await prefs.setString(_kPrefRemoteApiKey, _prefRemoteConfigApiKey);
    }
    if (remoteConfigUrl.isNotEmpty) {
      await fetchFromRemoteDatabase();
    }
  }

  static String _firstNonEmpty(List<String> candidates) {
    for (final c in candidates) {
      final t = c.trim();
      if (t.isNotEmpty) return t;
    }
    return '';
  }

  /// Primary Gemini API key (Account 1).
  static String get geminiApiKey => _firstNonEmpty([
        _prefGeminiKey,
        _remoteGeminiKey,
        _envGeminiKey,
        _fileGeminiKey,
      ]);

  /// Secondary Gemini API key (Account 2) for automatic failover when
  /// Account 1 hits rate limits / quota.
  static String get geminiApiKey2 => _firstNonEmpty([
        _prefGeminiKey2,
        _remoteGeminiKey2,
        _envGeminiKey2,
        _fileGeminiKey2,
      ]);

  /// All configured distinct Gemini API keys in priority order (up to 2).
  static List<String> get geminiApiKeys {
    final keys = <String>[];
    final k1 = geminiApiKey;
    final k2 = geminiApiKey2;
    if (k1.isNotEmpty) keys.add(k1);
    if (k2.isNotEmpty && k2 != k1) keys.add(k2);
    return keys;
  }

  static String get telegramBotToken => _firstNonEmpty([
        _prefTelegramToken,
        _remoteTelegramToken,
        _envTelegramToken,
        _fileTelegramToken,
      ]);

  static String get telegramChatId => _firstNonEmpty([
        _prefTelegramChatId,
        _remoteTelegramChatId,
        _envTelegramChatId,
        _fileTelegramChatId,
      ]);

  static String get remoteConfigUrl => _firstNonEmpty([
        _prefRemoteConfigUrl,
        _envRemoteConfigUrl,
        _fileRemoteConfigUrl,
      ]);

  static String get remoteConfigApiKey => _firstNonEmpty([
        _prefRemoteConfigApiKey,
        _envRemoteConfigApiKey,
        _fileRemoteConfigApiKey,
      ]);

  static bool get isRemoteConfigActive => _remoteLoadedOk;
  static String get remoteStatusMessage => _remoteStatusMessage;
}
