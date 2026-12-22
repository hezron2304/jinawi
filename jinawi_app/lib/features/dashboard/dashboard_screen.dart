import 'package:flutter/material.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import '../procurement/agent_sheets.dart';
import '../widgets/jinawi_widgets.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _promptController = TextEditingController();

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _submitOrderPrompt(JinawiAgentController agent) {
    final text = _promptController.text.trim().isEmpty
        ? 'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00'
        : _promptController.text.trim();
    agent.runOrder(text);
    widget.onNavigateTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final agent = JinawiScope.of(context);
    final margin = agent.marginReport;

    return SoftWaveBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          JinawiTopBar(
            onTraceTap: () => showAgentTraceSheet(context),
            onNotificationTap: () => showAgentTraceSheet(context),
            hasUnread: agent.activityFeed.any((e) => e.isUnread),
          ),
          const SizedBox(height: 18),

          // Greeting + Warung Illustration
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat pagi,\nPemilik Warung!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Mari wujudkan usaha yang lebih untung bersama Jinawi.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 68,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: AppColors.accentBright,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const WarungHeroIllustration(),
            ],
          ),
          const SizedBox(height: 18),

          // AI Command Input Pill
          Container(
            padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitOrderPrompt(agent),
                    decoration: const InputDecoration(
                      hintText: 'Coba ketik: "150 nasi kotak besok"',
                      hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _submitOrderPrompt(agent),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryDark,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              '150 nasi kotak besok jam 06.00',
              '80 nasi kotak jam 07.00',
            ]
                .map(
                  (example) => ActionChip(
                    label: Text(example, style: const TextStyle(fontSize: 11)),
                    onPressed: () {
                      _promptController.text = example;
                      _submitOrderPrompt(agent);
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),

          // 4 Quick Actions
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Pesan\nBahan',
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.trending_up_rounded,
                  label: 'Pantau\nMargin',
                  onTap: () => widget.onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.menu_book_rounded,
                  label: 'Katalog\nHarga',
                  onTap: () => showIngredientCatalogSheet(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.timeline_rounded,
                  label: 'Aktivitas\nAsisten',
                  onTap: () => showAgentTraceSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Hero Green Gradient Card: Penjaga Margin
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1F6B4B), Color(0xFF318A63)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penjaga Margin\nuntuk Usaha Anda',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        margin != null && margin.isOverTarget
                            ? 'Modal ${(margin.costRatio * 100).toStringAsFixed(1)}% melewati batas ${(margin.targetRatio * 100).toStringAsFixed(0)}%. Asisten sudah menyiapkan opsi penyelamatan.'
                            : 'Asisten bisa bantu cari harga, hitung modal, dan siapkan pesanan.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () => widget.onNavigateTab(1),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Buka Asisten',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: AppColors.primaryDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const MarginBannerGraphic(),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Aktivitas Terbaru
          Row(
            children: [
              const Icon(Icons.show_chart_rounded, color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 6),
              const Text(
                'Aktivitas Terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              InkWell(
                onTap: () => showAgentTraceSheet(context),
                child: const Row(
                  children: [
                    Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryDark),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...agent.activityFeed.take(3).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ActivityCard(item: item),
                ),
              ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final ActivityFeedItem item;
  const _ActivityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 3),
                Text(
                  item.detail,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Text(
                item.timeAgo,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              if (item.isUnread) ...[
                const SizedBox(width: 5),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
