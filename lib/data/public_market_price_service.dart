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

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return const [];
      final rawList = body['data'] as List<dynamic>? ?? const [];
      final parsed = <PublicMarketAlert>[];

      for (final item in rawList) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String? ?? '').trim();
        final today = (item['today'] as num?)?.toInt() ?? 0;
        if (name.isEmpty || today <= 0) continue;

        final yesterday = (item['yesterday'] as num?)?.toInt() ?? today;
        final gapPct = (item['gap_percentage'] as num?)?.toDouble() ?? 0.0;
        final gapChange = (item['gap_change'] as String? ?? '').toLowerCase();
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

