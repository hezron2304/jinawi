import 'package:flutter/material.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/jinawi_widgets.dart';

class FinanceScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  const FinanceScreen({super.key, required this.onNavigateTab});

  static const _ranges = ['7 Hari', '30 Hari', '3 Bulan', '1 Tahun'];

  @override
  Widget build(BuildContext context) {
    final agent = JinawiScope.of(context);
    final selectedRange = agent.selectedAnalyticsRange;
    final values = MockRepository.profitSeriesForRange(selectedRange);
    final labels = MockRepository.profitLabelsForRange(selectedRange);
    final headline = MockRepository.profitHeadlineForRange(selectedRange);

    final margin = agent.marginReport;
    final profitMarginPct = margin != null
        ? ((1.0 - margin.costRatio) * 100).round().clamp(0, 99)
        : 32;
    final isHealthy = profitMarginPct >= 30;

    return SoftWaveBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          JinawiTopBar(
            onTraceTap: () => showAgentTraceSheet(context),
            onNotificationTap: () => showAgentTraceSheet(context),
          ),
          const SizedBox(height: 14),

          // Timeframe selector pill bar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: _ranges.map((r) {
                final active = r == selectedRange;
                return Expanded(
                  child: InkWell(
                    onTap: () => agent.setAnalyticsRange(r),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        r,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Hero Profit Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF3F8F2), Color(0xFFE7F2E4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.trending_up_rounded,
                              color: AppColors.primary,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Keuntungan $selectedRange',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        headline,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          '↑ +18% dibanding periode lalu',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const _AscendingBarsGraphic(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tren Keuntungan Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.bar_chart_rounded, color: AppColors.primaryDark, size: 20),
                    const SizedBox(width: 6),
                    const Text(
                      'Tren Keuntungan',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        headline,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ProfitLineChart(
                  values: values,
                  labels: labels,
                  highlightLabel: headline,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2-Column Row: Komposisi Pengeluaran & Penjaga Margin
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.pie_chart_rounded, size: 17, color: AppColors.primary),
                          SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Komposisi\nPengeluaran',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, height: 1.15),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Center(child: ExpenseDonutChart(primaryPercent: 60)),
                      SizedBox(height: 12),
                      _LegendDot(color: AppColors.primary, label: 'Bahan Baku 60%'),
                      SizedBox(height: 4),
                      _LegendDot(color: AppColors.accentBright, label: 'Operasional 30%'),
                      SizedBox(height: 4),
                      _LegendDot(color: Color(0xFF9AC96B), label: 'Lainnya 10%'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.verified_user_rounded, size: 17, color: AppColors.primary),
                          SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Penjaga\nMargin',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, height: 1.15),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$profitMarginPct%',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: isHealthy ? AppColors.primaryDark : AppColors.danger,
                            ),
                          ),
                          const Spacer(),
                          MarginGaugeChart(
                            ratio: margin?.costRatio ?? 0.40,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Margin keuntungan saat ini',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isHealthy ? AppColors.limeSoft : AppColors.warningSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lightbulb_rounded,
                              size: 16,
                              color: isHealthy ? AppColors.primaryDark : AppColors.warning,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isHealthy
                                    ? 'Sudah sesuai target (min. 30%)'
                                    : 'Modal di atas 40%, cek opsi penyelamatan',
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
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
          const SizedBox(height: 16),

          // Rekomendasi Jinawi Robot Card
          InkWell(
            onTap: () => onNavigateTab(1),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE9F4E1), Color(0xFFF3F9EE)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.smart_toy_rounded, color: AppColors.primaryDark, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rekomendasi Jinawi',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppColors.text),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Cabai keriting turun 15%. Gunakan sambal campur untuk hemat Rp530/porsi!',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.primaryDark),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AscendingBarsGraphic extends StatelessWidget {
  const _AscendingBarsGraphic();

  @override
  Widget build(BuildContext context) {
    final heights = [18.0, 26.0, 34.0, 44.0, 56.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: heights
          .map(
            (h) => Container(
              width: 11,
              height: h,
              margin: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF81C784), AppColors.primary],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
