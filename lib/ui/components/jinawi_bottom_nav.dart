import 'package:flutter/material.dart' hide Text;
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

enum JinawiTab {
  home('/home', 'Beranda', Icons.home_rounded, Icons.home_outlined, 'nav_home'),
  analytics('/analytics', 'Analitik', Icons.bar_chart_rounded, Icons.bar_chart_outlined, 'nav_analytics'),
  margin('/agent_workflow', 'Margin', Icons.auto_awesome_rounded, Icons.auto_awesome_outlined, 'nav_margin'),
  history('/history', 'Riwayat', Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'nav_history'),
  settings('/settings', 'Pengaturan', Icons.settings_rounded, Icons.settings_outlined, 'nav_settings');

  final String route;
  final String label;
  final IconData selectedIcon;
  final IconData unselectedIcon;
  final String testKey;

  const JinawiTab(
    this.route,
    this.label,
    this.selectedIcon,
    this.unselectedIcon,
    this.testKey,
  );
}

class JinawiBottomNav extends StatelessWidget {
  final String currentRoute;
  final ValueChanged<JinawiTab> onTabSelected;

  const JinawiBottomNav({
    super.key,
    required this.currentRoute,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isCenterSelected = currentRoute == JinawiTab.margin.route;

    return SizedBox(
      height: 70 + bottomInset + 24,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Base rounded surface bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.only(
                left: 6,
                right: 6,
                top: 6,
                bottom: 6 + bottomInset,
              ),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _RegularNavItem(
                      tab: JinawiTab.home,
                      selected: currentRoute == JinawiTab.home.route,
                      onTap: () => onTabSelected(JinawiTab.home),
                    ),
                  ),
                  Expanded(
                    child: _RegularNavItem(
                      tab: JinawiTab.analytics,
                      selected: currentRoute == JinawiTab.analytics.route,
                      onTap: () => onTabSelected(JinawiTab.analytics),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () => onTabSelected(JinawiTab.margin),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: 58,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 24),
                            const SizedBox(height: 3),
                            Text(
                              JinawiTab.margin.label,
                              style: tt.labelMedium?.copyWith(
                                fontWeight: isCenterSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 10.5,
                                color: isCenterSelected
                                    ? cs.primary
                                    : cs.onSurfaceVariant
                                        .withValues(alpha: 0.72),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              width: isCenterSelected ? 34 : 0,
                              height: 3,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _RegularNavItem(
                      tab: JinawiTab.history,
                      selected: currentRoute == JinawiTab.history.route,
                      onTap: () => onTabSelected(JinawiTab.history),
                    ),
                  ),
                  Expanded(
                    child: _RegularNavItem(
                      tab: JinawiTab.settings,
                      selected: currentRoute == JinawiTab.settings.route,
                      onTap: () => onTabSelected(JinawiTab.settings),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Raised circular emerald Margin/Agen AI button (raised 2px above aligned label)
          Positioned(
            top: 0,
            child: AnimatedScale(
              scale: isCenterSelected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.elasticOut,
              child: GestureDetector(
                key: Key(JinawiTab.margin.testKey),
                onTap: () => onTabSelected(JinawiTab.margin),
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isCenterSelected
                          ? const [
                              JinawiColors.leafSecondary,
                              JinawiColors.emeraldPrimary,
                              JinawiColors.emeraldDark,
                            ]
                          : const [
                              JinawiColors.emeraldPrimary,
                              JinawiColors.emeraldDark,
                            ],
                    ),
                    border: Border.all(color: cs.surface, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: JinawiColors.emeraldPrimary
                            .withValues(alpha: isCenterSelected ? 0.45 : 0.35),
                        blurRadius: isCenterSelected ? 14 : 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isCenterSelected
                        ? Icons.auto_awesome_rounded
                        : Icons.auto_awesome_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegularNavItem extends StatelessWidget {
  final JinawiTab tab;
  final bool selected;
  final VoidCallback onTap;

  const _RegularNavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tint = selected
        ? cs.primary
        : cs.onSurfaceVariant.withValues(alpha: 0.72);

    return InkWell(
      key: Key(tab.testKey),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? tab.selectedIcon : tab.unselectedIcon,
              color: tint,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              tab.label,
              style: tt.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 10.5,
                color: tint,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: selected ? 34 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

