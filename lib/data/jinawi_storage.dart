import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models.dart';
import 'mock_store_simulator.dart';
import 'telegram_channel_adapter.dart';

class StoredPrefs {
  final bool darkTheme;
  final String language;
  final bool notificationsEnabled;
  final String ownerName;
  final String businessName;
  final String deliveryAddress;
  final String district;
  final String city;
  final int sellPrice;
  final double maxCostRatio;
  final int dailySpendCap;
  final double businessOpenHour;
  final WhatsAppMode whatsappMode;

  const StoredPrefs({
    this.darkTheme = false,
    this.language = 'Bahasa Indonesia',
    this.notificationsEnabled = true,
    this.ownerName = 'Budi Santoso',
    this.businessName = 'Warung Nasi Sari Rasa',
    this.deliveryAddress = 'Jl. Dipatiukur No. 48',
    this.district = 'Coblong',
    this.city = 'Bandung',
    this.sellPrice = 18000,
    this.maxCostRatio = 0.40,
    this.dailySpendCap = 2000000,
    this.businessOpenHour = 9.0,
    this.whatsappMode = WhatsAppMode.sim,
  });
}

class AuthState {
  final bool onboardingDone;
  final bool isLoggedIn;
  final String emailOrPhone;
  final String fullName;
  final String phone;
  final String savedPasswordHash;

  const AuthState({
    this.onboardingDone = false,
    this.isLoggedIn = false,
    this.emailOrPhone = '',
    this.fullName = '',
    this.phone = '',
    this.savedPasswordHash = '',
  });
}

class JinawiStorage {
  static const _kDarkTheme = 'dark_theme';
  static const _kLanguage = 'language';
  static const _kNotifications = 'notifications_enabled';
  static const _kOwnerName = 'owner_name';
  static const _kBusinessName = 'business_name';
  static const _kDeliveryAddress = 'delivery_address';
  static const _kDistrict = 'district';
  static const _kCity = 'city';
  static const _kSellPrice = 'sell_price';
  static const _kMaxCostRatio = 'max_cost_ratio';
  static const _kDailyCap = 'daily_spend_cap';
  static const _kBusinessOpenHour = 'business_open_hour';
  static const _kWaMode = 'whatsapp_mode';
  static const _kOrdersJson = 'orders_v3_json';
  static const _kRecipesJson = 'recipes_v2_json';
  static const _kSubscribedStoresJson = 'subscribed_stores_v2_json';
  static const _kKitchenStockJson = 'kitchen_stock_v1_json';
  static const _kChatHistoryJson = 'chat_history_sessions_v1_json';
  static const _kOnboardingDone = 'auth_onboarding_done';
  static const _kIsLoggedIn = 'auth_is_logged_in';
  static const _kAuthEmail = 'auth_email_or_phone';
  static const _kAuthName = 'auth_full_name';
  static const _kAuthPhone = 'auth_phone';
  static const _kAuthPassword = 'auth_password_hash';

  Future<AuthState> loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    return AuthState(
      onboardingDone: prefs.getBool(_kOnboardingDone) ?? false,
      isLoggedIn: prefs.getBool(_kIsLoggedIn) ?? false,
      emailOrPhone: prefs.getString(_kAuthEmail) ?? '',
      fullName: prefs.getString(_kAuthName) ?? '',
      phone: prefs.getString(_kAuthPhone) ?? '',
      savedPasswordHash: prefs.getString(_kAuthPassword) ?? '',
    );
  }

  Future<void> setOnboardingDone(bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDone, done);
  }

  Future<void> saveRegisteredAccount({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAuthName, fullName.trim());
    await prefs.setString(_kAuthEmail, email.trim());
    await prefs.setString(_kAuthPhone, phone.trim());
    await prefs.setString(_kAuthPassword, password);
    await prefs.setString(_kOwnerName, fullName.trim());
    await prefs.setBool(_kOnboardingDone, true);
    await prefs.setBool(_kIsLoggedIn, true);
  }

  Future<void> setLoggedIn({
    required bool loggedIn,
    String? emailOrPhone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, loggedIn);
    if (emailOrPhone != null && emailOrPhone.trim().isNotEmpty) {
      await prefs.setString(_kAuthEmail, emailOrPhone.trim());
    }
  }

  Future<StoredPrefs> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return StoredPrefs(
      darkTheme: prefs.getBool(_kDarkTheme) ?? false,
      language: prefs.getString(_kLanguage) ?? 'Bahasa Indonesia',
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      ownerName: prefs.getString(_kOwnerName) ?? 'Budi Santoso',
      businessName: prefs.getString(_kBusinessName) ?? 'Warung Nasi Sari Rasa',
      deliveryAddress:
          prefs.getString(_kDeliveryAddress) ?? 'Jl. Dipatiukur No. 48',
      district: prefs.getString(_kDistrict) ?? 'Coblong',
      city: prefs.getString(_kCity) ?? 'Bandung',
      sellPrice: prefs.getInt(_kSellPrice) ?? 18000,
      maxCostRatio: prefs.getDouble(_kMaxCostRatio) ?? 0.40,
      dailySpendCap: prefs.getInt(_kDailyCap) ?? 2000000,
      businessOpenHour: prefs.getDouble(_kBusinessOpenHour) ?? 9.0,
      whatsappMode: WhatsAppMode.fromCode(
        prefs.getString(_kWaMode) ??
            (TelegramChannelAdapter.isConfigured()
                ? WhatsAppMode.telegram.code
                : WhatsAppMode.sim.code),
      ),
    );
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> setDarkTheme(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkTheme, enabled);
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, lang);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifications, enabled);
  }

  Future<void> updateBusinessSettings({
    required String ownerName,
    required String businessName,
    String? deliveryAddress,
    String? district,
    String? city,
    required int sellPrice,
    required double maxCostRatio,
    required int dailySpendCap,
    double? businessOpenHour,
    required WhatsAppMode whatsappMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOwnerName, ownerName);
    await prefs.setString(_kBusinessName, businessName);
    if (deliveryAddress != null) {
      await prefs.setString(_kDeliveryAddress, deliveryAddress);
    }
    if (district != null) await prefs.setString(_kDistrict, district);
    if (city != null) await prefs.setString(_kCity, city);
    await prefs.setInt(_kSellPrice, sellPrice);
    await prefs.setDouble(_kMaxCostRatio, maxCostRatio);
    await prefs.setInt(_kDailyCap, dailySpendCap);
    if (businessOpenHour != null) {
      await prefs.setDouble(_kBusinessOpenHour, businessOpenHour);
    }
    await prefs.setString(_kWaMode, whatsappMode.code);
  }

  Future<List<OrderRecord>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kOrdersJson);
    if (raw == null || raw.isEmpty) {
      final seeded = MockStoreSimulator.seedOrders;
      await saveOrders(seeded);
      return seeded;
    }
    final decoded = OrderRecord.decodeList(raw);
    return decoded.isEmpty ? MockStoreSimulator.seedOrders : decoded;
  }

  Future<void> saveOrders(List<OrderRecord> orders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOrdersJson, OrderRecord.encodeList(orders));
  }

  Future<List<Recipe>> loadRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kRecipesJson);
    if (raw == null || raw.isEmpty) {
      final seeded = MockStoreSimulator.defaultRecipes;
      await saveRecipes(seeded);
      return seeded;
    }
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(Recipe.fromJson)
          .toList();
      return list.isEmpty ? MockStoreSimulator.defaultRecipes : list;
    } catch (_) {
      return MockStoreSimulator.defaultRecipes;
    }
  }

  Future<void> saveRecipes(List<Recipe> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kRecipesJson,
      jsonEncode(recipes.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<StoreProfile>> loadSubscribedStores() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSubscribedStoresJson);
    if (raw == null || raw.isEmpty) {
      return List<StoreProfile>.from(MockStoreSimulator.stores);
    }
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(StoreProfile.fromJson)
          .where((s) => s.id.isNotEmpty && s.name.isNotEmpty)
          .toList();
    } catch (_) {
      return List<StoreProfile>.from(MockStoreSimulator.stores);
    }
  }

  Future<void> saveSubscribedStores(List<StoreProfile> stores) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kSubscribedStoresJson,
      jsonEncode(stores.map((e) => e.toJson()).toList()),
    );
  }

  Future<Map<String, double>> loadKitchenStock() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kKitchenStockJson);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final out = <String, double>{};
        decoded.forEach((k, v) {
          final qty = (v as num?)?.toDouble() ?? 0.0;
          if (qty > 0) out[k] = qty;
        });
        return out;
      }
    } catch (_) {}
    return {};
  }

  Future<void> saveKitchenStock(Map<String, double> stock) async {
    final prefs = await SharedPreferences.getInstance();
    final clean = <String, double>{};
    stock.forEach((k, v) {
      if (v > 0.001) clean[k] = double.parse(v.toStringAsFixed(2));
    });
    await prefs.setString(_kKitchenStockJson, jsonEncode(clean));
  }

  Future<List<ChatHistorySession>> loadChatHistorySessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kChatHistoryJson);
    if (raw == null || raw.isEmpty) return [];
    return ChatHistorySession.decodeList(raw);
  }

  Future<void> saveChatHistorySessions(
    List<ChatHistorySession> sessions,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kChatHistoryJson,
      ChatHistorySession.encodeList(sessions),
    );
  }
}