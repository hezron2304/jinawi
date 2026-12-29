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
  final String district;
  final String city;
  final int sellPrice;
  final double maxCostRatio;
  final int dailySpendCap;
  final WhatsAppMode whatsappMode;

  const StoredPrefs({
    this.darkTheme = false,
    this.language = 'Bahasa Indonesia',
    this.notificationsEnabled = true,
    this.ownerName = 'Budi Santoso',
    this.businessName = 'Warung Nasi Sari Rasa',
    this.district = 'Coblong',
    this.city = 'Bandung',
    this.sellPrice = 18000,
    this.maxCostRatio = 0.40,
    this.dailySpendCap = 2000000,
    this.whatsappMode = WhatsAppMode.sim,
  });
}

class JinawiStorage {
  static const _kDarkTheme = 'dark_theme';
  static const _kLanguage = 'language';
  static const _kNotifications = 'notifications_enabled';
  static const _kOwnerName = 'owner_name';
  static const _kBusinessName = 'business_name';
  static const _kDistrict = 'district';
  static const _kCity = 'city';
  static const _kSellPrice = 'sell_price';
  static const _kMaxCostRatio = 'max_cost_ratio';
  static const _kDailyCap = 'daily_spend_cap';
  static const _kWaMode = 'whatsapp_mode';
  static const _kOrdersJson = 'orders_v3_json';
  static const _kRecipesJson = 'recipes_v2_json';
  static const _kSubscribedStoresJson = 'subscribed_stores_v1_json';

  Future<StoredPrefs> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return StoredPrefs(
      darkTheme: prefs.getBool(_kDarkTheme) ?? false,
      language: prefs.getString(_kLanguage) ?? 'Bahasa Indonesia',
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      ownerName: prefs.getString(_kOwnerName) ?? 'Budi Santoso',
      businessName: prefs.getString(_kBusinessName) ?? 'Warung Nasi Sari Rasa',
      district: prefs.getString(_kDistrict) ?? 'Coblong',
      city: prefs.getString(_kCity) ?? 'Bandung',
      sellPrice: prefs.getInt(_kSellPrice) ?? 18000,
      maxCostRatio: prefs.getDouble(_kMaxCostRatio) ?? 0.40,
      dailySpendCap: prefs.getInt(_kDailyCap) ?? 2000000,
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
    String? district,
    String? city,
    required int sellPrice,
    required double maxCostRatio,
    required int dailySpendCap,
    required WhatsAppMode whatsappMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOwnerName, ownerName);
    await prefs.setString(_kBusinessName, businessName);
    if (district != null) await prefs.setString(_kDistrict, district);
    if (city != null) await prefs.setString(_kCity, city);
    await prefs.setInt(_kSellPrice, sellPrice);
    await prefs.setDouble(_kMaxCostRatio, maxCostRatio);
    await prefs.setInt(_kDailyCap, dailySpendCap);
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
}