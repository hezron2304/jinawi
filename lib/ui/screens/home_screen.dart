import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class HomeScreen extends StatefulWidget {
  final JinawiController controller;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenStoreChat;
  final VoidCallback onOpenKitchenStock;
  final VoidCallback onOpenMenuRecipes;
  final ValueChanged<Recipe> onOpenRecipeDetail;
  final VoidCallback onOpenProcurement;
  final VoidCallback onOpenNotifications;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenAgentWorkflow,
    required this.onOpenStoreChat,
    required this.onOpenKitchenStock,
    required this.onOpenMenuRecipes,
    required this.onOpenRecipeDetail,
    required this.onOpenProcurement,
    required this.onOpenNotifications,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _promptCtrl;

  @override
  void initState() {
    super.initState();
    _promptCtrl = TextEditingController(text: widget.controller.orderPromptText);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_promptCtrl.text != widget.controller.orderPromptText) {
      _promptCtrl.text = widget.controller.orderPromptText;
    }
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  void _submitPrompt() {
    widget.controller.updateOrderPrompt(_promptCtrl.text);
    widget.controller.runProcurementFromPrompt();
    widget.onOpenAgentWorkflow();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final latest = c.notifications.firstOrNull;
    final run = c.activeRun;

    // Live margin metrics computed from real order history
    final confirmedOrders = c.orderHistory
        .where((o) => o.status == ApprovalStatus.confirmed)
        .toList();
    final txCount = c.orderHistory.length;
    final totalRevenue = confirmedOrders.fold<int>(
      0,
      (sum, o) => sum + (o.portions * c.profile.sellPricePerPortion),
    );
    final totalSpend =
        confirmedOrders.fold<int>(0, (sum, o) => sum + o.totalSpend);
    final guardedMargin = (totalRevenue - totalSpend).clamp(0, 999999999);
    final avgMarginPct = totalRevenue > 0
        ? ((totalRevenue - totalSpend) / totalRevenue * 100).clamp(0.0, 99.9)
        : 0.0;
    final safeOrdersCount = confirmedOrders
        .where((o) => o.costRatioPercent <= c.profile.maxCostRatio * 100)
        .length;
    final monthProgress = confirmedOrders.isNotEmpty
        ? (safeOrdersCount / confirmedOrders.length).clamp(0.15, 1.0)
        : 0.78;
    final monthPctLabel = '${(monthProgress * 100).round()}%';

    return ListView(
      padding: EdgeInsets.only(top: topPad, bottom: 132),
      children: [
        // Profile Header (Avatar + User Name + small caption, NO Jinawi logo)
        JinawiTopBar(
          showProfile: true,
          profileName: c.profile.ownerName,
          profileSubtitle: 'Pantau margin & bahan usahamu',
          unreadCount: c.unreadCount,
          onNotificationClick: widget.onOpenNotifications,
        ),
        const SizedBox(height: 8),

        // Big Emerald Margin Dashboard Hero Card (matching Image 2)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: widget.onOpenAgentWorkflow,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1F7A43),
                    JinawiColors.emeraldPrimary,
                    JinawiColors.emeraldDark,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: JinawiColors.emeraldDark.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: Color(0xFFD9FF9E),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Total margin yang dijaga',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD7F7E0),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          '↗ +${avgMarginPct.toStringAsFixed(1).replaceAll('.', ',')}%',
                          style: tt.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(guardedMargin),
                    style: tt.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Margin bulan ini',
                          style: tt.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        monthPctLabel,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: LinearProgressIndicator(
                      value: monthProgress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFC5F6D3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Target aman: ${(100 - c.profile.maxCostRatio * 100).round()}%',
                    style: tt.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              color: Colors.white.withValues(alpha: 0.9),
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Transaksi terpantau',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.labelSmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                      fontSize: 10.5,
                                    ),
                                  ),
                                  Text(
                                    '$txCount',
                                    style: tt.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.pie_chart_rounded,
                              color: Colors.white.withValues(alpha: 0.9),
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Margin rata-rata',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.labelSmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                      fontSize: 10.5,
                                    ),
                                  ),
                                  Text(
                                    '${avgMarginPct.toStringAsFixed(1).replaceAll('.', ',')}%',
                                    style: tt.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Smart AI Prompt Pill Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: cs.surface,
            elevation: 2,
            shadowColor: Colors.black12,
            shape: StadiumBorder(
              side: BorderSide(color: cs.outline.withValues(alpha: 0.45)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 5, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: JinawiColors.emeraldPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('home_order_prompt_input'),
                      controller: _promptCtrl,
                      onChanged: c.updateOrderPrompt,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitPrompt(),
                      style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: tr('Coba ketik: “50 nasi kotak besok”'),
                        hintStyle: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: JinawiColors.emeraldPrimary,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('home_prompt_send_button'),
                      onPressed: _submitPrompt,
                      icon: c.isAgentRunning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Aktivitas Cepat (matching Image 2)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Aktivitas Cepat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.onOpenProcurement,
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: tt.labelLarge?.copyWith(
                          color: JinawiColors.emeraldPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: JinawiColors.emeraldPrimary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 4 Quick Action Menu inside 1 clean white box
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            key: const Key('home_quick_actions_box'),
            color: cs.surface,
            elevation: 1.5,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.35)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.shopping_cart_rounded,
                      label: 'Belanja',
                      onTap: widget.onOpenProcurement,
                    ),
                  ),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.forum_rounded,
                      label: 'Chat',
                      onTap: widget.onOpenStoreChat,
                    ),
                  ),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.inventory_2_rounded,
                      label: 'Stok',
                      onTap: widget.onOpenKitchenStock,
                    ),
                  ),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.menu_book_rounded,
                      label: 'Menu',
                      onTap: widget.onOpenMenuRecipes,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Emerald Promo Banner Card (matching Image 2)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: widget.onOpenAgentWorkflow,
            child: Container(
              height: 148,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF196E3B),
                    JinawiColors.emeraldDark,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: JinawiColors.emeraldDark.withValues(alpha: 0.2),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -8,
                    bottom: -8,
                    top: 10,
                    width: 112,
                    child: Image.asset(
                      JinawiAssets.onboarding3,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 112, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jaga margin,\nkelola bisnis lebih mudah',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.24,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'otomatis bersama agen AI.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFD9FF9E),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'Mulai Sekarang',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: JinawiColors.emeraldDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: JinawiColors.emeraldDark,
                              ),
                            ],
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

        const SizedBox(height: 20),

        // Menu Anda Preview Strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menu Anda',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              InkWell(
                onTap: widget.onOpenMenuRecipes,
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'Kelola',
                        style: tt.labelLarge?.copyWith(
                          color: JinawiColors.emeraldPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: JinawiColors.emeraldPrimary,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 146,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: c.recipes.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == c.recipes.length) {
                return InkWell(
                  onTap: widget.onOpenMenuRecipes,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 120,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF8F2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: JinawiColors.emeraldPrimary.withValues(alpha: 0.3),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: JinawiColors.emeraldPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tambah\nMenu AI',
                          textAlign: TextAlign.center,
                          style: tt.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final recipe = c.recipes[index];
              return GestureDetector(
                onTap: () => widget.onOpenRecipeDetail(recipe),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 196,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          JinawiAssets.recipeImage(recipe),
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.45, 1.0],
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.16),
                                Colors.black.withValues(alpha: 0.78),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.menuName,
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${recipe.ingredients.length} bahan • ${formatRupiah(recipe.sellPricePerPortion ?? c.profile.sellPricePerPortion)}/porsi',
                                style: tt.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        if (latest != null) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: widget.onOpenNotifications,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: cs.outline.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE7F5EC),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: JinawiColors.emeraldPrimary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            latest.title,
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            latest.subtitle,
                            style: tt.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(latest.timeAgo, style: tt.labelSmall),
                  ],
                ),
              ),
            ),
          ),
        ],

        if (run != null && c.hasUserRunAgent) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: widget.onOpenAgentWorkflow,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF8F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pesanan aktif: ${run.portions} ${run.menuName}',
                            style: tt.labelLarge?.copyWith(
                              color: JinawiColors.emeraldDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Modal ${formatPercent(run.breakdown.costRatio)} • ${run.approvalStatus.label}',
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: JinawiColors.emeraldPrimary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFEBF7EF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                color: JinawiColors.emeraldPrimary,
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
