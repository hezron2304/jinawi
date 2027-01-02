import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

class AnalyticsScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenNotifications;

  const AnalyticsScreen({
    super.key,
    required this.controller,
    required this.onOpenAgentWorkflow,
    required this.onOpenNotifications,
  });

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int? _selectedIdx;
  AnalyticsRange? _lastRange;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final snapshot = c.analyticsSnapshot;

    if (_lastRange != snapshot.range) {
      _lastRange = snapshot.range;
      _selectedIdx = snapshot.peakIndex;
    }

    final maxIdx = math.max(0, snapshot.trendPoints.length - 1);
    final safeIdx = (_selectedIdx ?? snapshot.peakIndex).clamp(0, maxIdx);
    final selectedPoint =
        snapshot.trendPoints.isNotEmpty ? snapshot.trendPoints[safeIdx] : null;
    final selectedValueLabel = selectedPoint != null
        ? (selectedPoint.value % 1.0 == 0.0
            ? 'Rp${selectedPoint.value.toInt()} jt'
            : 'Rp${selectedPoint.value.toStringAsFixed(1).replaceAll('.', ',')} jt')
        : snapshot.peakLabel;

    final estRevenueLabel = snapshot.estimatedRevenueLabel;

    final maxChartVal = (snapshot.trendPoints
                .map((e) => e.value)
                .fold<double>(1.0, math.max)) *
        1.15;
    final onTarget = snapshot.currentMarginPct >= snapshot.targetMarginPct;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 136,
      ),
      children: [
        JinawiTopBar(
          title: 'Analitik',
          subtitle: 'Ringkasan penghematan & tren margin usaha',
          unreadCount: c.unreadCount,
          onNotificationClick: widget.onOpenNotifications,
        ),
        const SizedBox(height: 8),

        // Segmented Range Filter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: cs.outline.withValues(alpha: 0.8)),
            ),
            child: Row(
              children: AnalyticsRange.values.map((range) {
                final selected = c.selectedAnalyticsRange == range;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => c.selectAnalyticsRange(range),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: selected ? cs.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        range.label,
                        maxLines: 1,
                        style: tt.labelMedium?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 11.5,
                          color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Deep-Emerald Gradient Profit Hero Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    JinawiColors.emeraldDark,
                    JinawiColors.emeraldPrimary,
                    JinawiColors.emeraldSoft,
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 13,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.18),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.trending_up_rounded,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Keuntungan ${snapshot.range.label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.labelLarge?.copyWith(
                                        color:
                                            Colors.white.withValues(alpha: 0.88),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                snapshot.totalProfitLabel,
                                style: tt.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 34,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: JinawiColors.leafSecondary
                                      .withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.22),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Color(0xFFD9FF9E),
                                      size: 13,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        snapshot.growthLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10.5,
                                          color: const Color(0xFFECFFCE),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 7,
                          child: SizedBox(
                            height: 88,
                            child: CustomPaint(
                              painter: _HeroMiniBarsPainter(
                                points:
                                    snapshot.trendPoints.map((e) => e.value).toList(),
                                selectedIndex: safeIdx,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Estimasi Omzet',
                                  style: tt.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                                Text(
                                  estRevenueLabel,
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 26,
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Target Margin Min.',
                                    style: tt.labelSmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                  Text(
                                    '${snapshot.targetMarginPct}% / porsi',
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFECFFCE),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Penghematan Nyata Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            key: const Key('analytics_savings_card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.outline.withValues(alpha: 0.75)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(Icons.savings_rounded,
                          color: cs.primary, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Penghematan Nyata',
                            style: tt.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            snapshot.confirmedOrderCount == 0
                                ? 'Belum ada pesanan terkonfirmasi'
                                : '${snapshot.savingsOrderCount} dari ${snapshot.confirmedOrderCount} pesanan tercatat lebih hemat',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tt.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    if (snapshot.totalSavings > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          '${snapshot.savingsPercent}%',
                          style: tt.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total hemat', style: tt.labelSmall),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              formatRupiah(snapshot.totalSavings),
                              style: tt.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Harga awal', style: tt.labelSmall),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatRupiah(snapshot.totalBaselineSpend),
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Setelah Jinawi', style: tt.labelSmall),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatRupiah(snapshot.totalAfterSpend),
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Estimasi dari harga awal sebelum negosiasi, pilihan format beli, dan optimasi keranjang.',
                  style: tt.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Interactive Tren Keuntungan Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.outline.withValues(alpha: 0.75)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.bar_chart_rounded,
                                color: cs.primary, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tren Keuntungan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'Ketuk label waktu di bawah',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _showProfitTrendDetailSheet(
                        context,
                        snapshot,
                        estRevenueLabel,
                      ),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Detail',
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(Icons.arrow_forward_rounded,
                                color: cs.primary, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedPoint != null
                          ? 'Periode: ${selectedPoint.key}'
                          : '',
                      style: tt.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: JinawiColors.emeraldDark,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        selectedValueLabel,
                        style: tt.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 146,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              maxChartVal >= 5
                                  ? '${maxChartVal.toInt()} jt'
                                  : '${maxChartVal.toStringAsFixed(1).replaceAll('.', ',')} jt',
                              style: tt.labelSmall?.copyWith(fontSize: 9.5),
                            ),
                            Text(
                              maxChartVal >= 5
                                  ? '${(maxChartVal / 2).toInt()} jt'
                                  : '${(maxChartVal / 2).toStringAsFixed(1).replaceAll('.', ',')} jt',
                              style: tt.labelSmall?.copyWith(fontSize: 9.5),
                            ),
                            Text('0',
                                style: tt.labelSmall?.copyWith(fontSize: 9.5)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _SmoothProfitChartPainter(
                            points: snapshot.trendPoints,
                            selectedIndex: safeIdx,
                            maxVal: maxChartVal,
                            lineColor: cs.primary,
                            fillTop: cs.secondary.withValues(alpha: 0.34),
                            fillBottom: cs.secondary.withValues(alpha: 0.01),
                            gridColor: cs.outline.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: Row(
                    children: List.generate(snapshot.trendPoints.length, (idx) {
                      final isSel = idx == safeIdx;
                      return Expanded(
                        child: Center(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedIdx = idx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? cs.primaryContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                snapshot.trendPoints[idx].key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: isSel
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  fontSize: 10.5,
                                  color: isSel
                                      ? cs.primary
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Unified Single Container: Komposisi Donut + Margin Semi-Circle Gauge
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.outline.withValues(alpha: 0.75)),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.pie_chart_rounded,
                                  color: cs.primary, size: 15),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Komposisi',
                                style: tt.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 92,
                          height: 92,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(92, 92),
                                painter: _DonutChartPainter(
                                  rawPct: snapshot.rawMaterialPct,
                                  opPct: snapshot.operationalPct,
                                  otherPct: snapshot.otherPct,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${snapshot.rawMaterialPct}%',
                                    style: tt.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    'Bahan',
                                    style: tt.labelSmall?.copyWith(fontSize: 9.5),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: [
                            _LegendRow(
                              color: JinawiColors.emeraldPrimary,
                              label: 'Bahan Baku',
                              value: '${snapshot.rawMaterialPct}%',
                            ),
                            const SizedBox(height: 3),
                            _LegendRow(
                              color: JinawiColors.goldTertiary,
                              label: 'Operasional',
                              value: '${snapshot.operationalPct}%',
                            ),
                            const SizedBox(height: 3),
                            _LegendRow(
                              color: JinawiColors.leafSecondary,
                              label: 'Lainnya',
                              value: '${snapshot.otherPct}%',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  VerticalDivider(
                    width: 20,
                    thickness: 1,
                    color: cs.outline.withValues(alpha: 0.65),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onOpenAgentWorkflow,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: onTarget
                                      ? cs.primaryContainer
                                      : cs.errorContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.verified_user_rounded,
                                  color: onTarget ? cs.primary : cs.error,
                                  size: 15,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Margin',
                                  style: tt.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children: [
                              SizedBox(
                                height: 78,
                                width: double.infinity,
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    CustomPaint(
                                      size: Size.infinite,
                                      painter: _MarginGaugePainter(
                                        marginPct: snapshot.currentMarginPct,
                                        targetPct: snapshot.targetMarginPct,
                                        isOnTarget: onTarget,
                                        trackColor:
                                            cs.outline.withValues(alpha: 0.65),
                                        activeColor: onTarget
                                            ? JinawiColors.emeraldPrimary
                                            : cs.error,
                                        markerColor:
                                            cs.onSurface.withValues(alpha: 0.72),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        '${snapshot.currentMarginPct}%',
                                        style: tt.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 24,
                                          color: onTarget ? cs.primary : cs.error,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Keuntungan bersih\nsaat ini',
                                textAlign: TextAlign.center,
                                style: tt.labelSmall?.copyWith(height: 1.25),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: onTarget
                                  ? cs.primaryContainer.withValues(alpha: 0.78)
                                  : cs.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  onTarget
                                      ? Icons.check_circle_rounded
                                      : Icons.warning_rounded,
                                  color: onTarget ? cs.primary : cs.error,
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    onTarget
                                        ? 'Aman • Min ${snapshot.targetMarginPct}%'
                                        : 'Waspada < ${snapshot.targetMarginPct}%',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                      color: onTarget ? cs.primary : cs.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Rekomendasi Jinawi AI Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkWell(
            onTap: c.requestAiRecommendation,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.3),
                  width: 1.2,
                ),
                gradient: LinearGradient(
                  colors: [
                    cs.secondaryContainer.withValues(alpha: 0.85),
                    cs.primaryContainer.withValues(alpha: 0.5),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        JinawiAssets.aiMascot,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                snapshot.aiTipTitle,
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.auto_awesome_rounded,
                                      size: 10, color: cs.primary),
                                  const SizedBox(width: 2),
                                  Text(
                                    'AI',
                                    style: tt.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 9.5,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          c.aiInsightError != null
                              ? 'AI belum terhubung: ${c.aiInsightError}'
                              : snapshot.aiTipBody,
                          style: tt.bodySmall?.copyWith(
                            height: 1.4,
                            color: c.aiInsightError != null
                                ? cs.error
                                : cs.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          c.aiInsightStreaming
                              ? 'Menyusun analisis…'
                              : 'Ketuk untuk analisis terbaru',
                          style: tt.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                    ),
                    child: c.aiInsightStreaming
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showProfitTrendDetailSheet(
    BuildContext context,
    AnalyticsSnapshot snapshot,
    String estRevenueLabel,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final points = snapshot.trendPoints;
    final maxVal = points.map((e) => e.value).fold<double>(0.0, math.max);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(sheetCtx).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detail Tren Keuntungan',
                        style: tt.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Periode ${snapshot.range.label} • ${snapshot.growthLabel}',
                        style: tt.bodySmall,
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Keuntungan', style: tt.labelSmall),
                          Text(
                            snapshot.totalProfitLabel,
                            style: tt.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Estimasi Omzet', style: tt.labelSmall),
                          Text(
                            estRevenueLabel,
                            style: tt.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: points.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final pt = points[i];
                    final isPeak = pt.value == maxVal;
                    final prev = i > 0 ? points[i - 1].value : pt.value;
                    final deltaPct = prev > 0
                        ? (((pt.value - prev) / prev) * 100).round()
                        : 0;
                    final valLabel = pt.value % 1.0 == 0.0
                        ? 'Rp${pt.value.toInt()} jt'
                        : 'Rp${pt.value.toStringAsFixed(1).replaceAll('.', ',')} jt';

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isPeak
                              ? cs.primary.withValues(alpha: 0.6)
                              : cs.outline.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            child: Text(
                              pt.key,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isPeak ? cs.primary : cs.onSurface,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  valLabel,
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (isPeak) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Text(
                                      'Tertinggi',
                                      style: tt.labelSmall?.copyWith(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (i > 0)
                            Text(
                              deltaPct >= 0 ? '+$deltaPct%' : '$deltaPct%',
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: deltaPct >= 0
                                    ? JinawiColors.emeraldPrimary
                                    : cs.error,
                              ),
                            )
                          else
                            Text('Awal', style: tt.labelSmall),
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
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelSmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: tt.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _HeroMiniBarsPainter extends CustomPainter {
  final List<double> points;
  final int selectedIndex;

  _HeroMiniBarsPainter({required this.points, required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final maxVal = points.fold<double>(1.0, math.max);
    const gap = 6.0;
    final barW = math.max(
      6.0,
      (size.width - gap * (points.length - 1)) / points.length,
    );
    for (var i = 0; i < points.length; i++) {
      final frac = (points[i] / maxVal).clamp(0.2, 1.0);
      final h = size.height * frac;
      final x = i * (barW + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          Radius.circular(barW / 2),
        ),
        Paint()
          ..color = i == selectedIndex
              ? const Color(0xFFD9FF9E)
              : Colors.white.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroMiniBarsPainter old) =>
      old.selectedIndex != selectedIndex || old.points != points;
}

class _SmoothProfitChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> points;
  final int selectedIndex;
  final double maxVal;
  final Color lineColor;
  final Color fillTop;
  final Color fillBottom;
  final Color gridColor;

  _SmoothProfitChartPainter({
    required this.points,
    required this.selectedIndex,
    required this.maxVal,
    required this.lineColor,
    required this.fillTop,
    required this.fillBottom,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final safeMax = math.max(1.0, maxVal);
    const padH = 6.0;
    final usableW = size.width - padH * 2;
    final stepX = usableW / (points.length - 1);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = 6 + (size.height - 12) * (i / 2.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final coords = List.generate(points.length, (i) {
      final v = points[i].value;
      return Offset(
        padH + i * stepX,
        size.height - (v / safeMax) * (size.height - 16) - 6,
      );
    });

    final strokePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      strokePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(strokePath)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fillTop, fillBottom],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawPath(
      strokePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < coords.length; i++) {
      final pt = coords[i];
      final isSel = i == selectedIndex;
      if (isSel) {
        canvas.drawCircle(
          pt,
          12,
          Paint()..color = JinawiColors.leafSecondary.withValues(alpha: 0.30),
        );
      }
      canvas.drawCircle(
        pt,
        isSel ? 6.5 : 4,
        Paint()..color = isSel ? JinawiColors.leafSecondary : lineColor,
      );
      canvas.drawCircle(pt, isSel ? 3 : 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothProfitChartPainter old) =>
      old.selectedIndex != selectedIndex || old.points != points;
}

class _DonutChartPainter extends CustomPainter {
  final int rawPct;
  final int opPct;
  final int otherPct;

  _DonutChartPainter({
    required this.rawPct,
    required this.opPct,
    required this.otherPct,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeW = 14.0;
    const inset = strokeW / 2 + 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    const gap = 0.05;
    final rawSweep = math.max(0.02, (rawPct / 100.0) * 2 * math.pi - gap);
    final opSweep = math.max(0.02, (opPct / 100.0) * 2 * math.pi - gap);
    final otherSweep = math.max(0.02, (otherPct / 100.0) * 2 * math.pi - gap);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    double start = -math.pi / 2;
    canvas.drawArc(rect, start, rawSweep, false,
        paint..color = JinawiColors.emeraldPrimary);
    start += rawSweep + gap;
    canvas.drawArc(rect, start, opSweep, false,
        paint..color = JinawiColors.goldTertiary);
    start += opSweep + gap;
    canvas.drawArc(rect, start, otherSweep, false,
        paint..color = JinawiColors.leafSecondary);
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter old) =>
      old.rawPct != rawPct || old.opPct != opPct || old.otherPct != otherPct;
}

class _MarginGaugePainter extends CustomPainter {
  final int marginPct;
  final int targetPct;
  final bool isOnTarget;
  final Color trackColor;
  final Color activeColor;
  final Color markerColor;

  _MarginGaugePainter({
    required this.marginPct,
    required this.targetPct,
    required this.isOnTarget,
    required this.trackColor,
    required this.activeColor,
    required this.markerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeW = 11.0;
    final maxRW = (size.width - strokeW * 1.4) / 2;
    final maxRH = size.height - strokeW;
    final radius = math.max(24.0, math.min(maxRW, maxRH));
    final cx = size.width / 2;
    final cy = size.height - strokeW / 2;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    const maxScale = 70.0;
    final sweep = (marginPct.clamp(0, 70) / maxScale) * math.pi;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, sweep, false, activePaint);

    final targetRad = math.pi + (targetPct.clamp(0, 70) / maxScale) * math.pi;
    final mx = cx + radius * math.cos(targetRad);
    final my = cy + radius * math.sin(targetRad);
    canvas.drawCircle(Offset(mx, my), 5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(mx, my), 3, Paint()..color = markerColor);
  }

  @override
  bool shouldRepaint(covariant _MarginGaugePainter old) =>
      old.marginPct != marginPct || old.targetPct != targetPct;
}

