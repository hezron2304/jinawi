import '../../domain/models.dart';

class JinawiAssets {
  JinawiAssets._();

  static const String heroWarung = 'assets/images/img_hero_warung.jpg';
  static const String marginGuard = 'assets/images/img_margin_guard.jpg';
  static const String chiliAlert = 'assets/images/img_chili_alert.jpg';
  static const String aiMascot = 'assets/images/img_ai_mascot.jpg';
  static const String menuAyamGoreng = 'assets/images/img_menu_ayam_goreng.jpg';
  static const String menuRendang = 'assets/images/img_menu_rendang.jpg';
  static const String menuGeprek = 'assets/images/img_menu_geprek.jpg';
  static const String appArt = 'assets/images/ic_jinawi_art.jpg';
  static const String logo = 'assets/images/logo_jinawi.png';
  static const String onboarding1 = 'assets/images/img_onboarding_1.png';
  static const String onboarding2 = 'assets/images/img_onboarding_2.png';
  static const String onboarding3 = 'assets/images/img_onboarding_3.png';

  static String ingredientImage(String ingredientKey) {
    switch (ingredientKey.toLowerCase()) {
      case 'cabai_rawit':
        return 'assets/images/img_ing_cabai_rawit.jpg';
      case 'cabai_keriting':
        return 'assets/images/img_ing_cabai_keriting.jpg';
      case 'sawi_hijau':
        return 'assets/images/img_ing_sawi_hijau.jpg';
      case 'ayam':
        return 'assets/images/img_ing_ayam_potong.jpg';
      case 'daging_sapi':
        return 'assets/images/img_ing_daging_sapi.jpg';
      case 'telur_ayam':
        return 'assets/images/img_ing_telur_ayam.jpg';
      case 'beras':
        return 'assets/images/img_ing_beras_medium.jpg';
      case 'minyak_goreng':
        return 'assets/images/img_ing_minyak_goreng.jpg';
      case 'bawang_merah':
        return 'assets/images/img_ing_bawang_merah.jpg';
      case 'kemasan_box':
        return 'assets/images/img_ing_kemasan_box.jpg';
      default:
        return 'assets/images/img_ing_sawi_hijau.jpg';
    }
  }

  static String recipeImage(Recipe recipe) {
    final name = recipe.menuName.toLowerCase();
    if (name.contains('rendang') || name.contains('sapi')) {
      return menuRendang;
    }
    if (name.contains('geprek') ||
        name.contains('pedas') ||
        name.contains('penyet')) {
      return menuGeprek;
    }
    if (name.contains('ayam') ||
        name.contains('nasi') ||
        name.contains('goreng')) {
      return menuAyamGoreng;
    }
    switch (recipe.id.hashCode.abs() % 3) {
      case 0:
        return menuAyamGoreng;
      case 1:
        return menuRendang;
      default:
        return menuGeprek;
    }
  }
}

