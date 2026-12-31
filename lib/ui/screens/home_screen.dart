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
  final VoidCallback onOpenCompare;
  final VoidCallback onOpenMenuRecipes;
  final ValueChanged<Recipe> onOpenRecipeDetail;
  final VoidCallback onOpenProcurement;
  final VoidCallback onOpenNotifications;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenAgentWorkflow,
    required this.onOpenStoreChat,
    required this.onOpenCompare,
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
    final isDark = c.darkTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compactHero = screenWidth < 360;
    final latest = c.notifications.firstOrNull;
    final run = c.activeRun;

    return ListView(
      padding: const EdgeInsets.only(bottom: 132),
      children: [
        // Hero Header with cozy Warung illustration
        SizedBox(
          height: (compactHero ? 352 : 306) + topPad,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                JinawiAssets.heroWarung,
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.52, 1.0],
                    colors: [
                      Theme.of(context)
                          .scaffoldBackgroundColor
                          .withValues(alpha: isDark ? 0.94 : 0.92),
                      Theme.of(context)
                          .scaffoldBackgroundColor
                          .withValues(alpha: isDark ? 0.78 : 0.70),
                      Theme.of(context)
                          .scaffoldBackgroundColor
                          .withValues(alpha: isDark ? 0.36 : 0.06),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Theme.of(context).scaffoldBackgroundColor,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: topPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JinawiTopBar(
                      unreadCount: c.unreadCount,
                      onNotificationClick: widget.onOpenNotifications,
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: FractionallySizedBox(
                        widthFactor: 0.72,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat pagi,\nPemilik Warung!',
                              style: tt.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 27,
                                height: 1.18,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Mari wujudkan usaha yang lebih untung bersama Jinawi.',
                              style: tt.bodyMedium?.copyWith(
                                height: 1.45,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CustomPaint(
                              size: const Size(66, 8),
                              painter: _GoldBrushPainter(),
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

        // Smart AI Prompt Pill Bar overlapping Hero
        Transform.translate(
          offset: const Offset(0, -24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: cs.surface,
              elevation: 6,
              shadowColor: Colors.black26,
              shape: StadiumBorder(
                side: BorderSide(color: cs.outline.withValues(alpha: 0.7)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: cs.primary, size: 22),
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
                          hintText: tr('Coba ketik: “150 nasi kotak besok”'),
                          hintStyle: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: cs.primary,
                      shape: const CircleBorder(),
                      child: IconButton(
                        key: const Key('home_prompt_send_button'),
                        onPressed: _submitPrompt,
                        icon: c.isAgentRunning
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : Icon(
                                Icons.arrow_forward_rounded,
                                color: cs.onPrimary,
                                size: 20,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 4 Quick Action Tiles
        Transform.translate(
          offset: const Offset(0, -8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.shopping_cart_rounded,
                    label: 'Belanja',
                    onTap: widget.onOpenProcurement,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.forum_rounded,
                    label: 'Chat',
                    onTap: widget.onOpenStoreChat,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.verified_user_rounded,
                    label: 'Banding',
                    onTap: widget.onOpenCompare,
                  ),
                ),
                const SizedBox(width: 4),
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

        const SizedBox(height: 10),

        // Hero Banner: Penjaga Margin untuk Usaha Anda
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: widget.onOpenAgentWorkflow,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: compactHero ? 288 : 214,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      JinawiAssets.marginGuard,
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [0.0, 0.55, 1.0],
                          colors: [
                            JinawiColors.emeraldDark.withValues(alpha: 0.90),
                            JinawiColors.emeraldPrimary.withValues(alpha: 0.72),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      child: FractionallySizedBox(
                        widthFactor: compactHero ? 0.88 : 0.78,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Penjaga Margin\nuntuk Usaha Anda',
                                  style: tt.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 19,
                                    height: 1.24,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Dapatkan rekomendasi terbaik agar keuntungan tetap terjaga.',
                                  style: tt.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.90),
                                    height: 1.35,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              onPressed: widget.onOpenAgentWorkflow,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: JinawiColors.emeraldDark,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 36),
                              ),
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                              label: const Text(
                                'Lihat Detail',
                                style: TextStyle(fontSize: 12.5),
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
        ),

        const SizedBox(height: 20),

        // Menu Anda Preview Strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.restaurant_menu_rounded, color: cs.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Menu Anda',
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              InkWell(
                onTap: widget.onOpenMenuRecipes,
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      Text(
                        'Kelola',
                        style: tt.labelLarge?.copyWith(color: cs.primary),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, color: cs.primary, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 154,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: c.recipes.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == c.recipes.length) {
                return InkWell(
                  onTap: widget.onOpenMenuRecipes,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 126,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.80),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: cs.primary.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Tambah\nMenu AI',
                          textAlign: TextAlign.center,
                          style: tt.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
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
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    width: 204,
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
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              '${recipe.ingredients.length} bahan',
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: JinawiColors.emeraldDark,
                              ),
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
                                'Biaya tetap ${formatRupiah(recipe.fixedCostPerPortion)} • Lihat resep',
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

        const SizedBox(height: 20),

        // Aktivitas Terbaru header + latest notification card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.show_chart_rounded, color: cs.primary, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Aktivitas Terbaru',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.onOpenNotifications,
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      Text(
                        'Lihat Semua',
                        style: tt.labelLarge?.copyWith(color: cs.primary),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, color: cs.primary, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        if (latest != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: widget.onOpenNotifications,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: cs.outline.withValues(alpha: 0.7)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.storefront_rounded,
                        color: cs.primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            latest.title,
                            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            latest.subtitle,
                            style: tt.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        Text(latest.timeAgo, style: tt.labelSmall),
                        if (latest.isUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

        if (run != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: widget.onOpenAgentWorkflow,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulasi aktif: ${run.portions} ${run.menuName}',
                            style: tt.labelLarge?.copyWith(
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                          Text(
                            'Modal ${formatPercent(run.breakdown.costRatio)} • Status: ${run.approvalStatus.label}',
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: cs.primary, size: 18),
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

    return Material(
      color: cs.surface,
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.65)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.78),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: cs.primary, size: 26),
              ),
              const SizedBox(height: 2),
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
      ),
    );
  }
}

class _GoldBrushPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.5, 0, size.width, size.height * 0.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = JinawiColors.goldTertiary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
