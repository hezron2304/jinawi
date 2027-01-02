import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/models.dart';

class CategoryIllustration extends StatelessWidget {
  final IngredientCategory category;
  final double size;

  const CategoryIllustration({
    super.key,
    required this.category,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CategoryPainter(
        category: category,
        primaryColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _CategoryPainter extends CustomPainter {
  final IngredientCategory category;
  final Color primaryColor;

  _CategoryPainter({required this.category, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (category) {
      case IngredientCategory.sayur:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.16, h * 0.80, w * 0.68, h * 0.12),
          Paint()..color = const Color(0x18000000),
        );
        final leftLeaf = Path()
          ..moveTo(w * 0.42, h * 0.80)
          ..cubicTo(w * 0.08, h * 0.68, w * 0.08, h * 0.28, w * 0.42, h * 0.18)
          ..cubicTo(w * 0.56, h * 0.34, w * 0.54, h * 0.62, w * 0.42, h * 0.80)
          ..close();
        canvas.drawPath(
          leftLeaf,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF91D84C), Color(0xFF3E9C32)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        final rightLeaf = Path()
          ..moveTo(w * 0.48, h * 0.82)
          ..cubicTo(w * 0.46, h * 0.42, w * 0.68, h * 0.16, w * 0.88, h * 0.26)
          ..cubicTo(w * 0.94, h * 0.56, w * 0.72, h * 0.78, w * 0.48, h * 0.82)
          ..close();
        canvas.drawPath(
          rightLeaf,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFA7E85B), Color(0xFF4CAF3B)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        final stemPaint = Paint()
          ..color = const Color(0xFFDCF5B8)
          ..strokeWidth = w * 0.04
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.40, h * 0.76), Offset(w * 0.32, h * 0.34), stemPaint);
        canvas.drawLine(Offset(w * 0.54, h * 0.78), Offset(w * 0.74, h * 0.38), stemPaint);
        break;

      case IngredientCategory.daging:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.14, h * 0.74, w * 0.72, h * 0.14),
          Paint()..color = const Color(0x18000000),
        );
        final steakOuter = Path()
          ..moveTo(w * 0.18, h * 0.48)
          ..cubicTo(w * 0.14, h * 0.24, w * 0.58, h * 0.12, w * 0.82, h * 0.34)
          ..cubicTo(w * 0.96, h * 0.52, w * 0.82, h * 0.78, w * 0.54, h * 0.78)
          ..cubicTo(w * 0.26, h * 0.78, w * 0.20, h * 0.64, w * 0.18, h * 0.48)
          ..close();
        canvas.drawPath(steakOuter, Paint()..color = const Color(0xFFE54D46));
        final inner = Path()
          ..moveTo(w * 0.28, h * 0.48)
          ..cubicTo(w * 0.26, h * 0.30, w * 0.58, h * 0.22, w * 0.74, h * 0.38)
          ..cubicTo(w * 0.84, h * 0.50, w * 0.72, h * 0.68, w * 0.52, h * 0.68)
          ..cubicTo(w * 0.34, h * 0.68, w * 0.30, h * 0.58, w * 0.28, h * 0.48)
          ..close();
        canvas.drawPath(
          inner,
          Paint()
            ..color = const Color(0xFFFF8F85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.06,
        );
        canvas.drawCircle(
          Offset(w * 0.46, h * 0.46),
          w * 0.08,
          Paint()..color = const Color(0xFFFFF4EF),
        );
        break;

      case IngredientCategory.telur:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.14, h * 0.76, w * 0.72, h * 0.13),
          Paint()..color = const Color(0x18000000),
        );
        final backRect = Rect.fromLTWH(w * 0.42, h * 0.18, w * 0.42, h * 0.56);
        canvas.drawOval(
          backRect,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFFFE5B8), Color(0xFFDFAD6B)],
            ).createShader(backRect),
        );
        final frontRect = Rect.fromLTWH(w * 0.16, h * 0.28, w * 0.44, h * 0.54);
        canvas.drawOval(
          frontRect,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFFFF0D2), Color(0xFFE8BC7B)],
            ).createShader(frontRect),
        );
        break;

      case IngredientCategory.beras:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.12),
          Paint()..color = const Color(0x18000000),
        );
        canvas.drawOval(
          Rect.fromLTWH(w * 0.28, h * 0.14, w * 0.44, h * 0.24),
          Paint()..color = const Color(0xFFFFFCF0),
        );
        final sack = Path()
          ..moveTo(w * 0.28, h * 0.28)
          ..quadraticBezierTo(w * 0.12, h * 0.58, w * 0.22, h * 0.82)
          ..quadraticBezierTo(w * 0.50, h * 0.90, w * 0.78, h * 0.82)
          ..quadraticBezierTo(w * 0.88, h * 0.58, w * 0.72, h * 0.28)
          ..close();
        canvas.drawPath(
          sack,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF3CF88), Color(0xFFD5A550)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.52, h * 0.12),
            Radius.circular(w * 0.06),
          ),
          Paint()..color = const Color(0xFFE6BE72),
        );
        break;

      case IngredientCategory.minyak:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.24, h * 0.82, w * 0.52, h * 0.10),
          Paint()..color = const Color(0x18000000),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.39, h * 0.08, w * 0.22, h * 0.10),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = const Color(0xFF4CAF50),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.38, h * 0.18, w * 0.24, h * 0.12),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = const Color(0xFFFFE57F),
        );
        final bottleRect = Rect.fromLTWH(w * 0.26, h * 0.28, w * 0.48, h * 0.56);
        canvas.drawRRect(
          RRect.fromRectAndRadius(bottleRect, Radius.circular(w * 0.12)),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFE042), Color(0xFFF4B41A)],
            ).createShader(bottleRect),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.48, w * 0.44, h * 0.18),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = const Color(0xFFFFF7D1),
        );
        break;

      case IngredientCategory.lainnya:
        final p = Paint()..color = primaryColor;
        canvas.drawCircle(Offset(w * 0.24, h * 0.50), w * 0.085, p);
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.085, p);
        canvas.drawCircle(Offset(w * 0.76, h * 0.50), w * 0.085, p);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryPainter oldDelegate) =>
      oldDelegate.category != category ||
      oldDelegate.primaryColor != primaryColor;
}

class BalanceScaleIllustration extends StatelessWidget {
  final double size;
  const BalanceScaleIllustration({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BalanceScalePainter(),
    );
  }
}

class _BalanceScalePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const mainGreen = Color(0xFF289C4E);
    const lightGreen = Color(0xFF8BE28E);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.78, w * 0.44, h * 0.12),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.45, h * 0.18, w * 0.10, h * 0.64),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawLine(
      Offset(w * 0.16, h * 0.28),
      Offset(w * 0.84, h * 0.34),
      Paint()
        ..color = lightGreen
        ..strokeWidth = w * 0.06
        ..strokeCap = StrokeCap.round,
    );
    final strPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = w * 0.03;
    canvas.drawLine(Offset(w * 0.16, h * 0.28), Offset(w * 0.08, h * 0.58), strPaint);
    canvas.drawLine(Offset(w * 0.16, h * 0.28), Offset(w * 0.26, h * 0.58), strPaint);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.04, h * 0.48, w * 0.26, h * 0.20),
      0,
      math.pi,
      true,
      Paint()..color = lightGreen,
    );
    canvas.drawLine(Offset(w * 0.84, h * 0.34), Offset(w * 0.74, h * 0.64), strPaint);
    canvas.drawLine(Offset(w * 0.84, h * 0.34), Offset(w * 0.92, h * 0.64), strPaint);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.70, h * 0.54, w * 0.26, h * 0.20),
      0,
      math.pi,
      true,
      Paint()..color = lightGreen,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.22),
      w * 0.065,
      Paint()..color = const Color(0xFFF3B731),
    );
    // Keep mainGreen referenced cleanly
    assert(mainGreen.a > 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Commodity-specific illustration matching the ingredient name
/// (cabai -> red chilies, bawang merah -> shallots, bawang putih -> garlic,
/// ayam -> drumstick, gula -> sugar pack), falling back to [CategoryIllustration].
class CommodityIllustration extends StatelessWidget {
  final String name;
  final IngredientCategory category;
  final double size;

  const CommodityIllustration({
    super.key,
    required this.name,
    required this.category,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    final lower = name.toLowerCase();
    final kind = _resolveKind(lower);
    if (kind == null) {
      return CategoryIllustration(category: category, size: size);
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _CommodityPainter(kind: kind),
    );
  }

  static _CommodityKind? _resolveKind(String lower) {
    if (lower.contains('cabai') || lower.contains('cabe')) {
      return _CommodityKind.chili;
    }
    if (lower.contains('bawang merah')) return _CommodityKind.shallot;
    if (lower.contains('bawang putih')) return _CommodityKind.garlic;
    if (lower.contains('apel')) return _CommodityKind.apple;
    if (lower.contains('mangga') ||
        lower.contains('jeruk') ||
        lower.contains('lemon') ||
        lower.contains('nipis') ||
        lower.contains('nanas')) {
      return _CommodityKind.citrus;
    }
    if (lower.contains('naga') ||
        lower.contains('stroberi') ||
        lower.contains('semangka') ||
        lower.contains('jambu')) {
      return _CommodityKind.berry;
    }
    if (lower.contains('alpukat') || lower.contains('pisang')) {
      return _CommodityKind.avocado;
    }
    if (lower.contains('susu') ||
        lower.contains('kental') ||
        lower.contains('krim') ||
        lower.contains('keju') ||
        lower.contains('mentega')) {
      return _CommodityKind.milk;
    }
    if (lower.contains('es batu') || lower == 'es' || lower.startsWith('es ')) {
      return _CommodityKind.ice;
    }
    if (lower.contains('air') || lower.contains('mineral')) {
      return _CommodityKind.water;
    }
    if (lower.contains('kopi') ||
        lower.contains('teh') ||
        lower.contains('cokelat') ||
        lower.contains('sirup')) {
      return _CommodityKind.beverage;
    }
    if (lower.contains('ayam') || lower.contains('bebek')) {
      return _CommodityKind.chicken;
    }
    if (lower.contains('ikan') ||
        lower.contains('lele') ||
        lower.contains('udang') ||
        lower.contains('cumi') ||
        lower.contains('tuna') ||
        lower.contains('tongkol')) {
      return _CommodityKind.fish;
    }
    if (lower.contains('tahu') || lower.contains('tempe')) {
      return _CommodityKind.tofu;
    }
    if (lower.contains('tomat')) return _CommodityKind.tomato;
    if (lower.contains('gula') ||
        lower.contains('garam') ||
        lower.contains('lada') ||
        lower.contains('bumbu') ||
        lower.contains('rempah') ||
        lower.contains('tepung')) {
      return _CommodityKind.sugar;
    }
    return null;
  }
}

enum _CommodityKind {
  chili,
  shallot,
  garlic,
  chicken,
  sugar,
  apple,
  citrus,
  berry,
  avocado,
  milk,
  water,
  ice,
  beverage,
  fish,
  tofu,
  tomato,
}

class _CommodityPainter extends CustomPainter {
  final _CommodityKind kind;
  const _CommodityPainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (kind) {
      case _CommodityKind.apple:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x20000000),
        );
        // Glossy red apple body
        final apple = Path()
          ..moveTo(w * 0.50, h * 0.30)
          ..cubicTo(w * 0.24, h * 0.20, w * 0.12, h * 0.48, w * 0.22, h * 0.72)
          ..cubicTo(w * 0.30, h * 0.86, w * 0.44, h * 0.84, w * 0.50, h * 0.80)
          ..cubicTo(w * 0.56, h * 0.84, w * 0.70, h * 0.86, w * 0.78, h * 0.72)
          ..cubicTo(w * 0.88, h * 0.48, w * 0.76, h * 0.20, w * 0.50, h * 0.30)
          ..close();
        canvas.drawPath(
          apple,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.25, -0.3),
              colors: [Color(0xFFFF5252), Color(0xFFC62828)],
            ).createShader(Rect.fromLTWH(w * 0.12, h * 0.20, w * 0.76, h * 0.66)),
        );
        // Highlight
        canvas.drawOval(
          Rect.fromLTWH(w * 0.28, h * 0.36, w * 0.14, h * 0.20),
          Paint()..color = Colors.white.withValues(alpha: 0.28),
        );
        // Stem + green leaf
        canvas.drawLine(
          Offset(w * 0.50, h * 0.30),
          Offset(w * 0.52, h * 0.16),
          Paint()
            ..color = const Color(0xFF6D4C41)
            ..strokeWidth = w * 0.06
            ..strokeCap = StrokeCap.round,
        );
        final leaf = Path()
          ..moveTo(w * 0.52, h * 0.22)
          ..quadraticBezierTo(w * 0.74, h * 0.10, w * 0.76, h * 0.26)
          ..quadraticBezierTo(w * 0.62, h * 0.30, w * 0.52, h * 0.22)
          ..close();
        canvas.drawPath(leaf, Paint()..color = const Color(0xFF43A047));
        break;

      case _CommodityKind.citrus:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x20000000),
        );
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.54),
          w * 0.32,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFFFFCA28), Color(0xFFEF6C00)],
            ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.54), radius: w * 0.34)),
        );
        final leaf = Path()
          ..moveTo(w * 0.50, h * 0.22)
          ..quadraticBezierTo(w * 0.74, h * 0.10, w * 0.74, h * 0.28)
          ..quadraticBezierTo(w * 0.60, h * 0.30, w * 0.50, h * 0.22)
          ..close();
        canvas.drawPath(leaf, Paint()..color = const Color(0xFF43A047));
        break;

      case _CommodityKind.berry:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x20000000),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.58, height: h * 0.64),
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.25, -0.25),
              colors: [Color(0xFFF06292), Color(0xFFC2185B)],
            ).createShader(Rect.fromLTWH(w * 0.2, h * 0.2, w * 0.6, h * 0.66)),
        );
        final crown = Path()
          ..moveTo(w * 0.36, h * 0.26)
          ..lineTo(w * 0.44, h * 0.12)
          ..lineTo(w * 0.50, h * 0.24)
          ..lineTo(w * 0.58, h * 0.12)
          ..lineTo(w * 0.64, h * 0.26)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFF43A047));
        break;

      case _CommodityKind.avocado:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x20000000),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.56, height: h * 0.68),
          Paint()..color = const Color(0xFF2E7D32),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.50, h * 0.54), width: w * 0.44, height: h * 0.56),
          Paint()..color = const Color(0xFFC5E1A5),
        );
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.60),
          w * 0.14,
          Paint()..color = const Color(0xFF795548),
        );
        break;

      case _CommodityKind.milk:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.20, h * 0.80, w * 0.60, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        // Milk carton / condensed milk can
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.26, h * 0.28, w * 0.48, h * 0.54),
            Radius.circular(w * 0.08),
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFE3F2FD)],
            ).createShader(Rect.fromLTWH(w * 0.26, h * 0.28, w * 0.48, h * 0.54)),
        );
        // Blue label band
        canvas.drawRect(
          Rect.fromLTWH(w * 0.26, h * 0.46, w * 0.48, h * 0.20),
          Paint()..color = const Color(0xFF1E88E5),
        );
        // Carton roof
        final roof = Path()
          ..moveTo(w * 0.26, h * 0.30)
          ..lineTo(w * 0.38, h * 0.16)
          ..lineTo(w * 0.62, h * 0.16)
          ..lineTo(w * 0.74, h * 0.30)
          ..close();
        canvas.drawPath(roof, Paint()..color = const Color(0xFFBBDEFB));
        break;

      case _CommodityKind.water:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.22, h * 0.80, w * 0.56, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        final drop = Path()
          ..moveTo(w * 0.50, h * 0.14)
          ..cubicTo(w * 0.76, h * 0.44, w * 0.80, h * 0.78, w * 0.50, h * 0.82)
          ..cubicTo(w * 0.20, h * 0.78, w * 0.24, h * 0.44, w * 0.50, h * 0.14)
          ..close();
        canvas.drawPath(
          drop,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
            ).createShader(Rect.fromLTWH(w * 0.2, h * 0.14, w * 0.6, h * 0.7)),
        );
        canvas.drawOval(
          Rect.fromLTWH(w * 0.34, h * 0.46, w * 0.12, h * 0.18),
          Paint()..color = Colors.white.withValues(alpha: 0.42),
        );
        break;

      case _CommodityKind.ice:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        // Back cube
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.40, h * 0.20, w * 0.40, h * 0.40),
            Radius.circular(w * 0.08),
          ),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFE1F5FE), Color(0xFF81D4FA)],
            ).createShader(Rect.fromLTWH(w * 0.40, h * 0.20, w * 0.40, h * 0.40)),
        );
        // Front cube
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.44, h * 0.44),
            Radius.circular(w * 0.09),
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFB3E5FC), Color(0xFF29B6F6)],
            ).createShader(Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.44, h * 0.44)),
        );
        canvas.drawLine(
          Offset(w * 0.26, h * 0.46),
          Offset(w * 0.44, h * 0.46),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.65)
            ..strokeWidth = w * 0.045
            ..strokeCap = StrokeCap.round,
        );
        break;

      case _CommodityKind.beverage:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.22, h * 0.32, w * 0.48, h * 0.48),
            Radius.circular(w * 0.10),
          ),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFF8D6E63), Color(0xFF4E342E)],
            ).createShader(Rect.fromLTWH(w * 0.22, h * 0.32, w * 0.48, h * 0.48)),
        );
        canvas.drawArc(
          Rect.fromLTWH(w * 0.62, h * 0.40, w * 0.20, h * 0.26),
          -math.pi / 2,
          math.pi,
          false,
          Paint()
            ..color = const Color(0xFF6D4C41)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.07,
        );
        break;

      case _CommodityKind.fish:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.16, h * 0.78, w * 0.68, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        final tail = Path()
          ..moveTo(w * 0.68, h * 0.50)
          ..lineTo(w * 0.88, h * 0.30)
          ..lineTo(w * 0.88, h * 0.70)
          ..close();
        canvas.drawPath(tail, Paint()..color = const Color(0xFF0288D1));
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.44, h * 0.50), width: w * 0.60, height: h * 0.40),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFF4FC3F7), Color(0xFF0277BD)],
            ).createShader(Rect.fromLTWH(w * 0.14, h * 0.30, w * 0.60, h * 0.40)),
        );
        canvas.drawCircle(Offset(w * 0.28, h * 0.46), w * 0.04, Paint()..color = Colors.white);
        break;

      case _CommodityKind.tofu:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x1E000000),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.28, w * 0.60, h * 0.50),
            Radius.circular(w * 0.10),
          ),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFF8E1), Color(0xFFE6C88C)],
            ).createShader(Rect.fromLTWH(w * 0.20, h * 0.28, w * 0.60, h * 0.50)),
        );
        break;

      case _CommodityKind.tomato:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.80, w * 0.64, h * 0.11),
          Paint()..color = const Color(0x20000000),
        );
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.55),
          w * 0.32,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.25, -0.25),
              colors: [Color(0xFFFF5252), Color(0xFFD32F2F)],
            ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.55), radius: w * 0.34)),
        );
        canvas.drawLine(
          Offset(w * 0.36, h * 0.24),
          Offset(w * 0.64, h * 0.24),
          Paint()
            ..color = const Color(0xFF43A047)
            ..strokeWidth = w * 0.08
            ..strokeCap = StrokeCap.round,
        );
        break;

      case _CommodityKind.chili:
        // Soft ground shadow
        canvas.drawOval(
          Rect.fromLTWH(w * 0.16, h * 0.78, w * 0.68, h * 0.12),
          Paint()..color = const Color(0x22000000),
        );
        // Back chili (slightly darker red)
        final backChili = Path()
          ..moveTo(w * 0.24, h * 0.28)
          ..cubicTo(w * 0.42, h * 0.26, w * 0.72, h * 0.44, w * 0.84, h * 0.72)
          ..cubicTo(w * 0.62, h * 0.74, w * 0.34, h * 0.58, w * 0.20, h * 0.38)
          ..close();
        canvas.drawPath(
          backChili,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        // Front glossy red chili
        final frontChili = Path()
          ..moveTo(w * 0.74, h * 0.26)
          ..cubicTo(w * 0.54, h * 0.26, w * 0.26, h * 0.46, w * 0.16, h * 0.76)
          ..cubicTo(w * 0.42, h * 0.78, w * 0.72, h * 0.58, w * 0.80, h * 0.36)
          ..close();
        canvas.drawPath(
          frontChili,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFFFF5252), Color(0xFFD32F2F)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        // Highlight sheen on front chili
        canvas.drawLine(
          Offset(w * 0.66, h * 0.36),
          Offset(w * 0.38, h * 0.58),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35)
            ..strokeWidth = w * 0.045
            ..strokeCap = StrokeCap.round,
        );
        // Green calyx & curved stems
        final stemPaint = Paint()
          ..color = const Color(0xFF43A047)
          ..strokeWidth = w * 0.06
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        final stem1 = Path()
          ..moveTo(w * 0.76, h * 0.30)
          ..quadraticBezierTo(w * 0.84, h * 0.16, w * 0.74, h * 0.12);
        canvas.drawPath(stem1, stemPaint);
        final stem2 = Path()
          ..moveTo(w * 0.22, h * 0.32)
          ..quadraticBezierTo(w * 0.14, h * 0.18, w * 0.24, h * 0.14);
        canvas.drawPath(stem2, stemPaint);
        break;

      case _CommodityKind.shallot:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.16, h * 0.78, w * 0.68, h * 0.12),
          Paint()..color = const Color(0x22000000),
        );
        // Back bulb
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.36, h * 0.56),
            width: w * 0.44,
            height: h * 0.46,
          ),
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFFC2185B), Color(0xFF6A1B4D)],
            ).createShader(Rect.fromLTWH(0, 0, w, h)),
        );
        // Front bulb
        final bulb = Path()
          ..moveTo(w * 0.60, h * 0.20)
          ..cubicTo(w * 0.86, h * 0.38, w * 0.88, h * 0.74, w * 0.60, h * 0.80)
          ..cubicTo(w * 0.32, h * 0.74, w * 0.34, h * 0.38, w * 0.60, h * 0.20)
          ..close();
        canvas.drawPath(
          bulb,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.25, -0.25),
              colors: [Color(0xFFE91E63), Color(0xFF880E4F)],
            ).createShader(Rect.fromLTWH(w * 0.3, h * 0.2, w * 0.56, h * 0.6)),
        );
        // Vertical skin lines
        final linePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..strokeWidth = w * 0.025
          ..style = PaintingStyle.stroke;
        canvas.drawArc(
          Rect.fromLTWH(w * 0.44, h * 0.28, w * 0.32, h * 0.48),
          -math.pi / 2,
          math.pi,
          false,
          linePaint,
        );
        break;

      case _CommodityKind.garlic:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.78, w * 0.64, h * 0.12),
          Paint()..color = const Color(0x22000000),
        );
        // Garlic stem top
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.45, h * 0.14, w * 0.10, h * 0.18),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = const Color(0xFFD7CCC8),
        );
        // Left & right cloves
        final clovePaint = Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFDF7), Color(0xFFEFE5D8)],
          ).createShader(Rect.fromLTWH(0, h * 0.22, w, h * 0.62));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.34, h * 0.56),
            width: w * 0.36,
            height: h * 0.46,
          ),
          clovePaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.66, h * 0.56),
            width: w * 0.36,
            height: h * 0.46,
          ),
          clovePaint,
        );
        // Center main clove
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.54),
            width: w * 0.38,
            height: h * 0.52,
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF3EBDF)],
            ).createShader(Rect.fromLTWH(0, h * 0.24, w, h * 0.56)),
        );
        break;

      case _CommodityKind.chicken:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.16, h * 0.78, w * 0.68, h * 0.12),
          Paint()..color = const Color(0x22000000),
        );
        // Bone
        canvas.drawLine(
          Offset(w * 0.58, h * 0.56),
          Offset(w * 0.80, h * 0.74),
          Paint()
            ..color = const Color(0xFFFFF8E1)
            ..strokeWidth = w * 0.11
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(w * 0.82, h * 0.70),
          w * 0.065,
          Paint()..color = const Color(0xFFFFF8E1),
        );
        canvas.drawCircle(
          Offset(w * 0.76, h * 0.78),
          w * 0.065,
          Paint()..color = const Color(0xFFFFF8E1),
        );
        // Drumstick meat
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.42, h * 0.44),
            width: w * 0.54,
            height: h * 0.44,
          ),
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFFFFB74D), Color(0xFFD87020)],
            ).createShader(Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.6, h * 0.55)),
        );
        break;

      case _CommodityKind.sugar:
        canvas.drawOval(
          Rect.fromLTWH(w * 0.18, h * 0.78, w * 0.64, h * 0.12),
          Paint()..color = const Color(0x22000000),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.52, h * 0.58),
            Radius.circular(w * 0.10),
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFE3F2FD)],
            ).createShader(Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.52, h * 0.58)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.32, h * 0.42, w * 0.36, h * 0.16),
            Radius.circular(w * 0.05),
          ),
          Paint()..color = const Color(0xFF157A42),
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CommodityPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

