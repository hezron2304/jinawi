import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class MockRepository {
  static const defaultRecipe = MenuRecipe(
    id: 'nasi_kotak_ayam',
    menuName: 'Nasi Kotak Ayam Goreng',
    fixedCostPerPortion: 1500, // bumbu, minyak, kemasan
    ingredients: [
      RecipeIngredient(
        id: 'ayam',
        name: 'Ayam Potong',
        category: 'Daging',
        gramsPerPortion: 80, // 150 porsi = 12 kg
      ),
      RecipeIngredient(
        id: 'beras',
        name: 'Beras Medium',
        category: 'Beras',
        gramsPerPortion: 100, // 150 porsi = 15 kg
      ),
      RecipeIngredient(
        id: 'cabai_rawit',
        name: 'Cabai Rawit',
        category: 'Sayur',
        gramsPerPortion: 20, // 150 porsi = 3 kg
      ),
    ],
  );

  static const shops = <ShopProfile>[
    ShopProfile(
      id: 'pak_joko',
      name: 'Pak Joko',
      phone: '6281234560001',
      reliability: 0.96,
      defaultShipping: 0,
      etaMinutes: 5 * 60, // 05.00
      acceptsNegotiation: false,
    ),
    ShopProfile(
      id: 'toko_berkah',
      name: 'Toko Berkah',
      phone: '6281234560002',
      reliability: 0.90,
      defaultShipping: 4000,
      etaMinutes: 5 * 60 + 30, // 05.30
      acceptsNegotiation: true,
    ),
    ShopProfile(
      id: 'toko_murah',
      name: 'Toko Murah',
      phone: '6281234560003',
      reliability: 0.82,
      defaultShipping: 30000,
      etaMinutes: 9 * 60, // 09.00
      acceptsNegotiation: true,
    ),
    ShopProfile(
      id: 'toko_d',
      name: 'Toko D',
      phone: '6281234560004',
      reliability: 0.72,
      defaultShipping: 5000,
      etaMinutes: 5 * 60 + 45,
      acceptsNegotiation: true,
    ),
    ShopProfile(
      id: 'toko_e',
      name: 'Toko E',
      phone: '6281234560005',
      reliability: 0.92,
      defaultShipping: 6000,
      etaMinutes: 4 * 60 + 45,
      acceptsNegotiation: false,
    ),
  ];

  static const referenceBands = <String, ReferencePriceBand>{
    'ayam': ReferencePriceBand(
      ingredientId: 'ayam',
      ingredientName: 'Ayam Potong',
      minPerKg: 34000,
      maxPerKg: 42000,
    ),
    'beras': ReferencePriceBand(
      ingredientId: 'beras',
      ingredientName: 'Beras Medium',
      minPerKg: 13000,
      maxPerKg: 15500,
    ),
    'cabai_rawit': ReferencePriceBand(
      ingredientId: 'cabai_rawit',
      ingredientName: 'Cabai Rawit',
      minPerKg: 85000,
      maxPerKg: 105000,
    ),
    'cabai_keriting': ReferencePriceBand(
      ingredientId: 'cabai_keriting',
      ingredientName: 'Cabai Keriting',
      minPerKg: 40000,
      maxPerKg: 52000,
    ),
  };

  static const catalogIngredients = <IngredientCatalogItem>[
    IngredientCatalogItem(
      id: 'cabai_rawit',
      name: 'Cabai Rawit',
      category: 'Sayur',
      todayPrice: 98000,
      changePercent: 18.0,
    ),
    IngredientCatalogItem(
      id: 'cabai_keriting',
      name: 'Cabai Keriting',
      category: 'Sayur',
      todayPrice: 45000,
      changePercent: -15.0,
    ),
    IngredientCatalogItem(
      id: 'ayam',
      name: 'Ayam Potong',
      category: 'Daging',
      todayPrice: 38000,
      changePercent: 4.5,
    ),
    IngredientCatalogItem(
      id: 'telur',
      name: 'Telur Ayam',
      category: 'Telur',
      todayPrice: 28000,
      changePercent: -2.0,
    ),
    IngredientCatalogItem(
      id: 'beras',
      name: 'Beras Medium',
      category: 'Beras',
      todayPrice: 14000,
      changePercent: 0.0,
    ),
    IngredientCatalogItem(
      id: 'minyak',
      name: 'Minyak Goreng',
      category: 'Minyak',
      todayPrice: 16500,
      changePercent: 1.5,
      unit: 'L',
    ),
  ];

  static const initialActivityFeed = <ActivityFeedItem>[
    ActivityFeedItem(
      timeAgo: '2m lalu',
      title: 'Penawaran harga baru dari Toko Berkah',
      detail: 'Telur ayam • Rp28.000/kg',
      icon: Icons.storefront_rounded,
      color: AppColors.primary,
      isUnread: true,
    ),
    ActivityFeedItem(
      timeAgo: '18m lalu',
      title: 'Pita rujukan PIHPS diperbarui',
      detail: 'Cabai rawit Rp85rb–Rp105rb/kg • Ayam Rp34rb–Rp42rb/kg',
      icon: Icons.verified_outlined,
      color: AppColors.success,
    ),
    ActivityFeedItem(
      timeAgo: '1j lalu',
      title: 'Pengiriman Pak Joko selesai',
      detail: 'Keandalan toko naik ke 96% • Tepat waktu 05.00',
      icon: Icons.local_shipping_outlined,
      color: AppColors.accent,
    ),
  ];

  static List<double> profitSeriesForRange(String range) {
    switch (range) {
      case '30 Hari':
        return [8.2, 9.4, 8.9, 10.6, 11.8, 12.9, 13.4];
      case '3 Bulan':
        return [24.0, 27.5, 29.0, 31.2, 34.8, 37.5, 39.6];
      case '1 Tahun':
        return [92.0, 105.0, 112.0, 124.0, 138.0, 146.0, 158.0];
      case '7 Hari':
      default:
        return [1.3, 2.3, 1.6, 2.3, 3.0, 3.5, 3.0, 3.3];
    }
  }

  static List<String> profitLabelsForRange(String range) {
    switch (range) {
      case '30 Hari':
        return ['M1', 'M2', 'M3', 'M4', 'M5', 'M6', 'Skr'];
      case '3 Bulan':
        return ['Okt', 'Nov', 'Des', 'Jan', 'Feb', 'Mar', 'Skr'];
      case '1 Tahun':
        return ['Q1', 'Q2', 'Q3', 'Q4', 'Q1+', 'Q2+', 'Skr'];
      case '7 Hari':
      default:
        return ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', 'Skr'];
    }
  }

  static String profitHeadlineForRange(String range) {
    switch (range) {
      case '30 Hari':
        return 'Rp13,4 jt';
      case '3 Bulan':
        return 'Rp39,6 jt';
      case '1 Tahun':
        return 'Rp158 jt';
      case '7 Hari':
      default:
        return 'Rp3,3 jt';
    }
  }
}
