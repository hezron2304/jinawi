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

