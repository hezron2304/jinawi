import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/models.dart';

class PublicMarketAlert {
  final String id;
  final String name;
  final String unit;
  final int todayPrice;
  final int yesterdayPrice;
  final double gapPercent;
  final bool isUp;
  final String? imageUrl;
  final IngredientCategory category;
  final String sourceLabel;

  const PublicMarketAlert({
    required this.id,
    required this.name,
    required this.unit,
    required this.todayPrice,
    required this.yesterdayPrice,
    required this.gapPercent,
    required this.isUp,
    this.imageUrl,
    required this.category,
    this.sourceLabel = 'Panel Harga Bapanas • Live',
  });

  String get trendLabel {
    final absVal = gapPercent.abs();
    final pctStr = absVal >= 10
        ? absVal.toStringAsFixed(0)
        : absVal.toStringAsFixed(1).replaceAll('.', ',');
    if (absVal < 0.05) return 'Stabil';
    return isUp ? 'Naik $pctStr%' : 'Turun $pctStr%';
  }

  String get actionTip {
    if (gapPercent.abs() < 0.05) {
      return 'Harga stabil hari ini • cek stok terbaik di Agen →';
    }
    return isUp
        ? 'Harga naik hari ini • cari opsi hemat di Agen →'
        : 'Harga turun hari ini • momen pas tambah stok di Agen →';
  }
}

/// Fetches 100% free, real-time Indonesian public food price updates directly
/// from Badan Pangan Nasional (Bapanas) Panel Harga API.
class PublicMarketPriceService {
  PublicMarketPriceService._();

  static const String _bapanasUrl =
      'https://api-panelhargav2.badanpangan.go.id/api/front/harga-pangan-informasi?province_id=&city_id=&level_harga_id=3';

  static Future<List<PublicMarketAlert>> fetchLiveBapanasPrices() async {
    try {
      final uri = Uri.parse(_bapanasUrl);
      final response = await http.get(
        uri,
        headers: const {
          'User-Agent': 'JinawiApp/1.0',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      return parseBapanasResponse(response.body);
    } catch (_) {
      return const [];
    }
  }

  /// Parses a raw Bapanas JSON response into alerts. Exposed for tests and
  /// offline fallbacks.
  static List<PublicMarketAlert> parseBapanasResponse(String responseBody) {
    try {
      final body = jsonDecode(responseBody);
      if (body is! Map<String, dynamic>) return const [];
      final rawList = body['data'] as List<dynamic>? ?? const [];
      final parsed = <PublicMarketAlert>[];

      for (final item in rawList) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String? ?? '').trim();
        final todayRaw = (item['today'] as num?)?.toInt() ?? 0;
        final yesterdayRaw = (item['yesterday'] as num?)?.toInt() ?? 0;
        // Bapanas can return today=0 right after midnight/weekend updates while
        // yesterday still holds the latest published price. Use it as fallback.
        final today = todayRaw > 0 ? todayRaw : yesterdayRaw;
        if (name.isEmpty || today <= 0) continue;

        final yesterday = yesterdayRaw > 0 ? yesterdayRaw : today;
        final gapPct = todayRaw > 0
            ? ((item['gap_percentage'] as num?)?.toDouble() ?? 0.0)
            : 0.0;
        final gapChange = todayRaw > 0
            ? (item['gap_change'] as String? ?? '').toLowerCase()
            : '';
        final isUp = gapChange == 'up' || gapPct > 0;
        final bg = (item['background'] as String? ?? '').trim();
        final rawSatuan = (item['satuan'] as String? ?? 'Rp./Kg');
        final unit = rawSatuan.toLowerCase().contains('liter') ||
                rawSatuan.toLowerCase().contains('/l')
            ? 'L'
            : 'kg';

        parsed.add(
          PublicMarketAlert(
            id: (item['id'] ?? name).toString(),
            name: name,
            unit: unit,
            todayPrice: today,
            yesterdayPrice: yesterday,
            gapPercent: gapPct,
            isUp: isUp,
            imageUrl: bg.startsWith('http') ? bg : null,
            category: _inferCategory(name),
          ),
        );
      }
      return parsed;
    } catch (_) {
      return const [];
    }
  }

  static IngredientCategory _inferCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('beras')) return IngredientCategory.beras;
    if (lower.contains('ayam') && !lower.contains('telur')) {
      return IngredientCategory.daging;
    }
    if (lower.contains('daging') || lower.contains('ikan')) {
      return IngredientCategory.daging;
    }
    if (lower.contains('telur')) return IngredientCategory.telur;
    if (lower.contains('minyak')) return IngredientCategory.minyak;
    if (lower.contains('cabai') ||
        lower.contains('bawang') ||
        lower.contains('sayur')) {
      return IngredientCategory.sayur;
    }
    return IngredientCategory.lainnya;
  }

  /// Maps live Bapanas commodity prices to reference [PriceBand]s keyed by
  /// Jinawi ingredient keys. Only ingredients with a live match are returned;
  /// callers keep their own fallback for the rest.
  static Map<String, PriceBand> referenceBandsFromAlerts(
    List<PublicMarketAlert> alerts, {
    double spread = 0.10,
  }) {
    if (alerts.isEmpty) return const {};

    const priorityMatchers = <String, List<String>>{
      'ayam': ['daging ayam ras', 'daging ayam'],
      'beras': ['beras medium', 'beras'],
      'cabai_rawit': ['cabai rawit'],
      'cabai_keriting': ['cabai merah keriting', 'cabai keriting'],
      'sawi_hijau': ['sawi'],
      'daging_sapi': ['daging sapi'],
      'telur_ayam': ['telur ayam'],
      'minyak_goreng': ['minyakita', 'minyak goreng kemasan', 'minyak goreng'],
      'bawang_merah': ['bawang merah'],
    };

    const displayNames = <String, String>{
      'ayam': 'Ayam Potong',
      'beras': 'Beras Medium',
      'cabai_rawit': 'Cabai Rawit',
      'cabai_keriting': 'Cabai Keriting',
      'sawi_hijau': 'Sawi Hijau Segar',
      'daging_sapi': 'Daging Sapi Lokal',
      'telur_ayam': 'Telur Ayam Negeri',
      'minyak_goreng': 'Minyak Goreng Pouch',
      'bawang_merah': 'Bawang Merah Brebes',
    };

    final result = <String, PriceBand>{};
    for (final entry in priorityMatchers.entries) {
      PublicMarketAlert? matched;
      for (final keyword in entry.value) {
        for (final alert in alerts) {
          if (alert.todayPrice <= 0) continue;
          final lowerName = alert.name.toLowerCase();
          if (lowerName.contains(keyword)) {
            matched = alert;
            break;
          }
        }
        if (matched != null) break;
      }
      if (matched == null) continue;

      final price = matched.todayPrice;
      final minPrice = ((price * (1 - spread)) / 100).round() * 100;
      final maxPrice = ((price * (1 + spread)) / 100).round() * 100;
      result[entry.key] = PriceBand(
        ingredientKey: entry.key,
        ingredientName: displayNames[entry.key] ?? matched.name,
        minPrice: minPrice,
        maxPrice: maxPrice < minPrice ? minPrice : maxPrice,
        source: 'Panel Harga Bapanas • Live',
        isAvailable: true,
      );
    }
    return result;
  }

  /// Picks the top 5 most notable live movers (biggest % spikes & drops)
  /// for the dynamic rotating banner on Pengadaan.
  static List<PublicMarketAlert> topBannerAlerts(
    List<PublicMarketAlert> all,
  ) {
    if (all.isEmpty) return const [];
    final priority = all.where((a) {
      final l = a.name.toLowerCase();
      return l.contains('cabai') ||
          l.contains('bawang') ||
          l.contains('beras') ||
          l.contains('ayam') ||
          l.contains('telur') ||
          l.contains('minyak') ||
          l.contains('daging') ||
          l.contains('gula');
    }).toList();
    final pool = priority.isNotEmpty ? priority : List<PublicMarketAlert>.from(all);
    pool.sort((a, b) => b.gapPercent.abs().compareTo(a.gapPercent.abs()));
    return pool.take(6).toList();
  }
}

