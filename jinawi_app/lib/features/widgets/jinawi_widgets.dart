import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';

class SoftWaveBackground extends StatelessWidget {
  final Widget child;
  const SoftWaveBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _WaveBgPainter(isDark: isDark),
          ),
        ),
        child,
      ],
    );
  }
}

class _WaveBgPainter extends CustomPainter {
  final bool isDark;
  _WaveBgPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final topBlob = Paint()
      ..color = (isDark ? const Color(0xFF1E332A) : AppColors.primarySoft)
          .withValues(alpha: 0.45);
    final bottomBlob = Paint()
      ..color = (isDark ? const Color(0xFF213A2D) : AppColors.limeSoft)
          .withValues(alpha: 0.55);

    final p1 = Path()
      ..moveTo(size.width * 0.45, 0)
      ..quadraticBezierTo(size.width * 0.65, size.height * 0.14, size.width, size.height * 0.11)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(p1, topBlob);

    final p2 = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.83, size.width * 0.55, size.height * 0.94)
      ..quadraticBezierTo(size.width * 0.8, size.height, size.width, size.height * 0.86)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(p2, bottomBlob);
  }

  @override
  bool shouldRepaint(covariant _WaveBgPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class JinawiTopBar extends StatelessWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onTraceTap;
  final VoidCallback? onDemoTap;
  final bool hasUnread;

  const JinawiTopBar({
    super.key,
    this.onNotificationTap,
    this.onTraceTap,
    this.onDemoTap,
    this.hasUnread = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Jinawi bag + leaf mark
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        Text(
          'Jinawi',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
                letterSpacing: -0.4,
              ),
        ),
        const Spacer(),
        if (onTraceTap != null) ...[
          InkWell(
            onTap: onTraceTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hub_outlined, size: 15, color: AppColors.primary),
                  SizedBox(width: 5),
                  Text(
                    'Trace',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (onDemoTap != null) ...[
          InkWell(
            onTap: onDemoTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.science_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        InkWell(
          onTap: onNotificationTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.primaryDark,
                  size: 21,
                ),
                if (hasUnread)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WarungHeroIllustration extends StatelessWidget {
  const WarungHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      height: 112,
      child: CustomPaint(painter: _WarungPainter()),
    );
  }
}

class _WarungPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft tree backdrop
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.34),
      w * 0.28,
      Paint()..color = const Color(0xFF9ED1AE).withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      Offset(w * 0.48, h * 0.30),
      w * 0.20,
      Paint()..color = const Color(0xFFB7DFC3).withValues(alpha: 0.65),
    );

    // Ground hill
    canvas.drawOval(
      Rect.fromLTWH(w * 0.05, h * 0.80, w * 0.90, h * 0.18),
      Paint()..color = const Color(0xFFA9D69A).withValues(alpha: 0.55),
    );

    // Wooden counter base
    final counterRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.54, w * 0.66, h * 0.32),
      const Radius.circular(8),
    );
    canvas.drawRRect(counterRect, Paint()..color = const Color(0xFFC58B58));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.52, w * 0.70, h * 0.07),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE2AE79),
    );

    // Pillars
    final pillarPaint = Paint()..color = const Color(0xFF9A663B);
    canvas.drawRect(Rect.fromLTWH(w * 0.25, h * 0.32, 5, h * 0.22), pillarPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.80, h * 0.32, 5, h * 0.22), pillarPaint);

    // Striped awning
    final awningRect = Rect.fromLTWH(w * 0.16, h * 0.18, w * 0.76, h * 0.18);
    final stripes = 6;
    final stripeW = awningRect.width / stripes;
    for (int i = 0; i < stripes; i++) {
      final paint = Paint()
        ..color = i.isEven ? AppColors.primary : const Color(0xFFF4F8F5);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            awningRect.left + i * stripeW,
            awningRect.top,
            stripeW + 0.5,
            awningRect.height,
          ),
          bottomLeft: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        paint,
      );
    }

    // Hanging utensil sign
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.38, w * 0.15, h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE8C089),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MarginBannerGraphic extends StatelessWidget {
  const MarginBannerGraphic({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      height: 92,
      child: CustomPaint(painter: _MarginBannerPainter()),
    );
  }
}

class _MarginBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Coin stacks
    final coinPaint = Paint()..color = AppColors.accentBright;
    final coinRim = Paint()..color = const Color(0xFFD6A42C);
    for (int i = 0; i < 4; i++) {
      final y = h * 0.76 - i * 8.0;
      canvas.drawOval(Rect.fromLTWH(w * 0.08, y, 28, 9), coinRim);
      canvas.drawOval(Rect.fromLTWH(w * 0.08, y - 2, 28, 9), coinPaint);
    }
    for (int i = 0; i < 5; i++) {
      final y = h * 0.76 - i * 8.0;
      canvas.drawOval(Rect.fromLTWH(w * 0.36, y, 28, 9), coinRim);
      canvas.drawOval(Rect.fromLTWH(w * 0.36, y - 2, 28, 9), coinPaint);
    }

    // Receipt card
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.60, h * 0.36, w * 0.34, h * 0.48),
        const Radius.circular(8),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.77, h * 0.54),
      9,
      Paint()..color = AppColors.primary,
    );

    // Rising arrow
    final arrowPath = Path()
      ..moveTo(w * 0.14, h * 0.42)
      ..quadraticBezierTo(w * 0.48, h * 0.38, w * 0.80, h * 0.12);
    canvas.drawPath(
      arrowPath,
      Paint()
        ..color = AppColors.accentBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ProfitLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final String highlightLabel;

  const ProfitLineChart({
    super.key,
    required this.values,
    required this.labels,
    required this.highlightLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: const Size(double.infinity, 138),
              painter: _ProfitLinePainter(values: values),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map(
                  (l) => Text(
                    l,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ProfitLinePainter extends CustomPainter {
  final List<double> values;
  _ProfitLinePainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxVal = values.reduce(math.max) * 1.15;
    final minVal = 0.0;
    final stepX = size.width / math.max(1, values.length - 1);

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final norm = (values[i] - minVal) / math.max(0.001, maxVal - minVal);
      final x = i * stepX;
      final y = size.height - (norm * (size.height - 14)) - 6;
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      linePath.cubicTo(
        midX,
        points[i].dy,
        midX,
        points[i + 1].dy,
        points[i + 1].dx,
        points[i + 1].dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.25),
            AppColors.primary.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        p,
        4.5,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProfitLinePainter oldDelegate) =>
      oldDelegate.values != values;
}

class ExpenseDonutChart extends StatelessWidget {
  final int primaryPercent;
  const ExpenseDonutChart({super.key, this.primaryPercent = 60});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(78, 78),
            painter: _DonutPainter(),
          ),
          Text(
            '$primaryPercent%',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    const stroke = 12.0;

    void arc(double startDeg, double sweepDeg, Color color) {
      canvas.drawArc(
        rect,
        startDeg * math.pi / 180,
        sweepDeg * math.pi / 180,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt,
      );
    }

    arc(-90, 216, AppColors.primary); // 60%
    arc(126, 108, AppColors.accentBright); // 30%
    arc(234, 36, const Color(0xFF9AC96B)); // 10%
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MarginGaugeChart extends StatelessWidget {
  final double ratio;
  const MarginGaugeChart({super.key, required this.ratio});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 46,
      child: CustomPaint(
        painter: _GaugePainter(ratio: ratio.clamp(0.0, 1.0)),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double ratio;
  _GaugePainter({required this.ratio});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(6, 6, size.width - 12, (size.height - 4) * 2);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * ratio,
      false,
      Paint()
        ..color = ratio <= 0.40 ? AppColors.success : AppColors.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.ratio != ratio;
}

String agentToolLabel(String tool) {
  const labels = {
    'parse_order': 'Membaca pesanan',
    'expand_to_ingredients': 'Menghitung kebutuhan bahan',
    'fetch_reference_prices': 'Mengambil harga rujukan',
    'request_quotes': 'Menghubungi toko',
    'parse_quote_reply': 'Membaca balasan toko',
    'compute_landed_cost': 'Menghitung total biaya',
    'negotiate_counter': 'Menawar harga',
    'build_basket': 'Menyusun keranjang',
    'apply_recipe_change': 'Menerapkan opsi',
    'confirm_order': 'Mengirim pesanan',
    'verify_confirmation': 'Memeriksa konfirmasi toko',
    'record_delivery': 'Mencatat jadwal antar',
    'channel_adapter': 'Mengubah kanal toko',
  };
  return labels[tool] ?? tool;
}

String agentAutonomyLabel(ToolAutonomy autonomy) {
  switch (autonomy) {
    case ToolAutonomy.l0ReadOnly:
      return 'Otomatis';
    case ToolAutonomy.l1Reversible:
      return 'Bisa dibatalkan';
    case ToolAutonomy.l2NeedsApproval:
      return 'Butuh persetujuan';
  }
}

IconData agentAutonomyIcon(ToolAutonomy autonomy) {
  switch (autonomy) {
    case ToolAutonomy.l0ReadOnly:
      return Icons.visibility_rounded;
    case ToolAutonomy.l1Reversible:
      return Icons.undo_rounded;
    case ToolAutonomy.l2NeedsApproval:
      return Icons.verified_user_rounded;
  }
}

void showAgentTraceSheet(BuildContext context) {
  final controller = JinawiScope.of(context);
  final warnings = controller.trace.where((t) => t.isWarning || t.isBlocked).length;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.82,
        maxChildSize: 0.94,
        minChildSize: 0.45,
        builder: (_, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(ctx).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.timeline_rounded, color: AppColors.primaryDark),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aktivitas Asisten',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Semua langkah yang dilakukan asisten, dari membaca pesanan sampai konfirmasi toko.',
                              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _TraceStat(
                        icon: Icons.list_alt_rounded,
                        label: '${controller.trace.length} langkah',
                        color: AppColors.primaryDark,
                        background: AppColors.primarySoft,
                      ),
                      const SizedBox(width: 8),
                      _TraceStat(
                        icon: Icons.warning_amber_rounded,
                        label: warnings == 0 ? 'Tanpa peringatan' : '$warnings peringatan',
                        color: warnings == 0 ? AppColors.success : AppColors.warning,
                        background: warnings == 0 ? AppColors.successSoft : AppColors.warningSoft,
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Row(
                    children: [
                      _LegendDot(icon: Icons.visibility_rounded, label: 'Otomatis'),
                      const SizedBox(width: 12),
                      _LegendDot(icon: Icons.undo_rounded, label: 'Bisa dibatalkan'),
                      const SizedBox(width: 12),
                      _LegendDot(icon: Icons.verified_user_rounded, label: 'Butuh persetujuan'),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: controller.trace.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text(
                              'Belum ada aktivitas. Tulis pesanan di tab Asisten untuk memulai.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: controller.trace.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final entry = controller.trace[i];
                            final bg = entry.isBlocked
                                ? AppColors.dangerSoft
                                : entry.isWarning
                                    ? AppColors.warningSoft
                                    : AppColors.surface;
                            final border = entry.isBlocked
                                ? AppColors.danger
                                : entry.isWarning
                                    ? AppColors.warning
                                    : AppColors.border;
                            final badgeColor = entry.autonomy == ToolAutonomy.l2NeedsApproval
                                ? AppColors.warning
                                : AppColors.primaryDark;

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        agentAutonomyIcon(entry.autonomy),
                                        size: 16,
                                        color: badgeColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          agentToolLabel(entry.toolName),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: entry.autonomy == ToolAutonomy.l2NeedsApproval
                                              ? AppColors.warningSoft
                                              : AppColors.primarySoft,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          agentAutonomyLabel(entry.autonomy),
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: badgeColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    entry.summary,
                                    style: const TextStyle(fontSize: 12.5, height: 1.4),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${entry.toolName} • ${entry.timestamp} • ${entry.id}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _TraceStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  const _TraceStat({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LegendDot({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

