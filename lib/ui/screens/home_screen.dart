import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import '../../domain/models.dart';
import '../components/category_artwork.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../jinawi_controller.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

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
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: const EdgeInsets.only(top: 0, bottom: 132),
        children: [
          // Curved Full-Bleed Jinawi Emerald Header with Seamless Continuous Wave + Glass Margin Card
          Stack(
            children: [
              // Single continuous Jinawi emerald background ending right at the Divider above Transaksi/Margin
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topPad + 269,
                child: CustomPaint(
                  painter: _EmeraldWaveHeaderPainter(
                    backdropHeight: topPad + 340,
                  ),
                ),
              ),

              // Foreground content: Profile Row + Translucent Glass Margin Card (wave flows seamlessly through it!)
              Padding(
                padding: EdgeInsets.fromLTRB(20, topPad + 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Row
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: JinawiColors.emeraldPrimary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.profile.ownerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  color: Colors.white,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pantau margin & bahan usahamu ›',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            InkWell(
                              onTap: widget.onOpenNotifications,
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                            ),
                            if (c.unreadCount > 0)
                              Positioned(
                                top: 6,
                                right: 7,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF5252),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: JinawiColors.emeraldPrimary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Solid Opaque Margin Card whose wave aligns mathematically to the exact pixel with the header wave!
                    GestureDetector(
                      onTap: widget.onOpenAgentWorkflow,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: JinawiColors.emeraldDark
                                  .withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: CustomPaint(
                            painter: _AlignedCardWavePainter(
                              screenWidth: MediaQuery.of(context).size.width,
                              backdropHeight: topPad + 340,
                              cardOffsetX: 20,
                              cardOffsetY: topPad + 78,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  width: 1.1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.trending_up_rounded,
                                  color: Color(0xFFD9FF9E),
                                  size: 17,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Total margin yang dijaga',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.92),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    '+${avgMarginPct.toStringAsFixed(1).replaceAll('.', ',')}%',
                                    style: tt.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: JinawiColors.emeraldDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatRupiah(guardedMargin)
                                  .replaceFirst('Rp', 'Rp '),
                              style: tt.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 25,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    'Margin bulan ini',
                                    style: tt.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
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
                            const SizedBox(height: 7),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: LinearProgressIndicator(
                                value: monthProgress,
                                minHeight: 7,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFC5F6D3),
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Target aman: ${(100 - c.profile.maxCostRatio * 100).round()}%',
                              style: tt.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Divider(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.receipt_long_rounded,
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        size: 21,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Transaksi terpantau',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: tt.labelSmall?.copyWith(
                                                color: Colors.white
                                                    .withValues(alpha: 0.8),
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
                                  height: 28,
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.pie_chart_rounded,
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        size: 21,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Margin rata-rata',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: tt.labelSmall?.copyWith(
                                                color: Colors.white
                                                    .withValues(alpha: 0.8),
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
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Quick Actions Row directly on background (no box/card)
          Padding(
            key: const Key('home_quick_actions_box'),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Belanja',
                    onTap: widget.onOpenProcurement,
                  ),
                ),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.forum_outlined,
                    label: 'Chat',
                    onTap: widget.onOpenStoreChat,
                  ),
                ),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.inventory_2_outlined,
                    label: 'Stok',
                    onTap: widget.onOpenKitchenStock,
                  ),
                ),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.menu_book_outlined,
                    label: 'Menu',
                    onTap: widget.onOpenMenuRecipes,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Bright Airy Jinawi Mint-Wave Promo Banner Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: widget.onOpenAgentWorkflow,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: JinawiColors.emeraldDark.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  painter: _PromoBannerWavePainter(),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -4,
                        bottom: -8,
                        top: 2,
                        width: 142,
                        child: Image.asset(
                          JinawiAssets.onboarding3,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 134, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Jaga margin,\nbisnis lebih mudah',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: Colors.white,
                                height: 1.22,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'otomatis bersama agen AI.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFD9FF9E),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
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
                          ],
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

        const SizedBox(height: 20),

        // Pantauan Harga Hari Ini (compact horizontal live Bapanas strip)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Pantauan Harga Hari Ini',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              InkWell(
                onTap: widget.onOpenProcurement,
                borderRadius: BorderRadius.circular(50),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        const SizedBox(height: 6),
        Builder(
          builder: (context) {
            final cs = Theme.of(context).colorScheme;
            final alerts = c.marketAlerts.isNotEmpty
                ? c.marketAlerts.take(4).toList()
                : c.catalog
                    .where((e) => e.changePercent != 0)
                    .take(4)
                    .toList();
            return Column(
              children: List.generate(alerts.length, (index) {
                final raw = alerts[index];
                final String name;
                final int price;
                final int? prevPrice;
                final String unit;
                final bool isUp;
                final String badge;
                final String tip;
                final IngredientCategory category;
                final String? imgUrl;

                if (raw is IngredientCatalogItem) {
                  name = raw.name;
                  price = raw.todayAvgPrice;
                  prevPrice = raw.changePercent != 0
                      ? (price / (1 + raw.changePercent / 100.0)).round()
                      : null;
                  unit = raw.unit;
                  isUp = raw.changePercent > 0;
                  badge = '${isUp ? '+' : '-'}${raw.changePercent.abs()}%';
                  tip = isUp
                      ? 'Harga pasar sedang naik, bandingkan penawaran toko sebelum beli.'
                      : 'Harga pasar turun dari kemarin, waktu bagus untuk stok bahan.';
                  category = raw.category;
                  imgUrl = null;
                } else {
                  final a = raw as dynamic;
                  name = a.name as String;
                  price = a.todayPrice as int;
                  prevPrice = a.yesterdayPrice as int?;
                  unit = a.unit as String;
                  isUp = a.isUp as bool;
                  final pct = (a.gapPercent as double).abs();
                  final pctStr = pct == pct.roundToDouble()
                      ? pct.round().toString()
                      : pct.toStringAsFixed(1).replaceAll('.', ',');
                  badge = '${isUp ? '+' : '-'}$pctStr%';
                  tip = isUp
                      ? 'Harga naik hari ini, agen siap bantu cari toko termurah.'
                      : 'Harga sedang turun dari kemarin, cocok untuk tambah stok.';
                  category = a.category as IngredientCategory;
                  imgUrl = a.imageUrl as String?;
                }

                final accentColor = isUp
                    ? const Color(0xFFC62828)
                    : JinawiColors.emeraldPrimary;
                final thumbBg = isUp
                    ? const Color(0xFFFFF3F2)
                    : const Color(0xFFF0F8F3);

                return Column(
                  children: [
                    InkWell(
                      onTap: widget.onOpenProcurement,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Large clean rounded-square thumbnail with corner ribbon badge
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                color: thumbBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                children: [
                                  Center(
                                    child: SizedBox(
                                      width: 82,
                                      height: 82,
                                      child: imgUrl != null
                                          ? Transform.scale(
                                              scale: 1.48,
                                              child: Image.network(
                                                imgUrl,
                                                fit: BoxFit.contain,
                                                errorBuilder: (_, _, _) =>
                                                    CommodityIllustration(
                                                  name: name,
                                                  category: category,
                                                  size: 72,
                                                ),
                                              ),
                                            )
                                          : CommodityIllustration(
                                              name: name,
                                              category: category,
                                              size: 72,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius: const BorderRadius.only(
                                          bottomRight: Radius.circular(8),
                                        ),
                                      ),
                                      child: Text(
                                        badge,
                                        style: tt.labelSmall?.copyWith(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Right column: title, description, price + strikethrough prev price
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 2),
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tip,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: tt.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        '${formatRupiah(price)}/$unit',
                                        style: tt.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          color: accentColor,
                                        ),
                                      ),
                                      if (prevPrice != null &&
                                          prevPrice != price) ...[
                                        const SizedBox(width: 7),
                                        Flexible(
                                          child: Text(
                                            formatRupiah(prevPrice),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: tt.labelSmall?.copyWith(
                                              color: cs.onSurfaceVariant
                                                  .withValues(alpha: 0.7),
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index < alerts.length - 1)
                      Divider(
                        height: 1,
                        thickness: 0.8,
                        indent: 20,
                        endIndent: 20,
                        color: cs.outline.withValues(alpha: 0.25),
                      ),
                  ],
                );
              }),
            );
          },
        ),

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

        // Clean Trust Footer (DANA / ShopeePay style)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Column(
            children: [
              Divider(
                height: 1,
                thickness: 0.8,
                color: Theme.of(context)
                    .colorScheme
                    .outline
                    .withValues(alpha: 0.28),
              ),
              const SizedBox(height: 20),
              Text(
                'Data harga pangan didukung secara real-time oleh',
                textAlign: TextAlign.center,
                style: tt.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.78),
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Badan Pangan Nasional (Bapanas) & Gemini AI',
                textAlign: TextAlign.center,
                style: tt.labelMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.92),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: JinawiColors.emeraldPrimary,
              size: 32,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared Jinawi emerald gradient + wide silky layered waves in screen coordinates,
/// matching the soft, cohesive multi-arc flow across both the header and solid Margin Card.
void _paintJinawiEmeraldWaveField(Canvas canvas, double w, double totalH) {
  // Base rich Jinawi emerald gradient (deeper at bottom-left, luminous at top-center)
  canvas.drawRect(
    Rect.fromLTWH(0, 0, w, totalH),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomLeft,
        colors: [
          Color(0xFF197A42),
          JinawiColors.emeraldPrimary,
          JinawiColors.emeraldDark,
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, totalH)),
  );

  // Soft ambient radial glow on upper-left/center so the left side feels alive too
  canvas.drawCircle(
    Offset(w * 0.24, totalH * 0.34),
    w * 0.62,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF39A96B).withValues(alpha: 0.22),
          const Color(0xFF39A96B).withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.24, totalH * 0.34),
          radius: w * 0.62,
        ),
      ),
  );

  // Wave 1: Wide, silky sweeping arc from upper-right across the center to bottom-left-center
  final wave1 = Path()
    ..moveTo(w * 0.84, 0)
    ..cubicTo(
      w * 0.78,
      totalH * 0.36,
      w * 0.54,
      totalH * 0.58,
      w * 0.32,
      totalH,
    )
    ..lineTo(w, totalH)
    ..lineTo(w, 0)
    ..close();
  canvas.drawPath(
    wave1,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          const Color(0xFF4CC381).withValues(alpha: 0.20),
          const Color(0xFF288E54).withValues(alpha: 0.08),
          const Color(0xFF146334).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(w * 0.25, 0, w * 0.75, totalH)),
  );

  // Wave 2: Broad overlapping diagonal arc sweeping across the middle-right
  final wave2 = Path()
    ..moveTo(w, totalH * 0.20)
    ..cubicTo(
      w * 0.74,
      totalH * 0.34,
      w * 0.60,
      totalH * 0.66,
      w * 0.50,
      totalH,
    )
    ..lineTo(w, totalH)
    ..close();
  canvas.drawPath(
    wave2,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          const Color(0xFF66D698).withValues(alpha: 0.18),
          const Color(0xFF2E9A5D).withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(w * 0.45, totalH * 0.18, w * 0.55, totalH * 0.82)),
  );

  // Wave 3: Subtle bottom-right counter-curve for extra depth
  final wave3 = Path()
    ..moveTo(w, totalH * 0.52)
    ..quadraticBezierTo(w * 0.76, totalH * 0.70, w * 0.68, totalH)
    ..lineTo(w, totalH)
    ..close();
  canvas.drawPath(
    wave3,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Colors.white.withValues(alpha: 0.09),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.65, totalH * 0.5, w * 0.35, totalH * 0.5)),
  );
}

/// Full-bleed curved Jinawi emerald header.
class _EmeraldWaveHeaderPainter extends CustomPainter {
  final double backdropHeight;
  const _EmeraldWaveHeaderPainter({required this.backdropHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final basePath = Path()
      ..lineTo(0, h - 30)
      ..quadraticBezierTo(w * 0.5, h + 18, w, h - 30)
      ..lineTo(w, 0)
      ..close();

    canvas.save();
    canvas.clipPath(basePath);
    _paintJinawiEmeraldWaveField(canvas, w, backdropHeight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmeraldWaveHeaderPainter oldDelegate) =>
      oldDelegate.backdropHeight != backdropHeight;
}

/// Solid opaque Margin Card painter that draws the exact same wave field shifted by card offset,
/// so the wave connects seamlessly with the header behind it without any transparency bleed.
class _AlignedCardWavePainter extends CustomPainter {
  final double screenWidth;
  final double backdropHeight;
  final double cardOffsetX;
  final double cardOffsetY;

  const _AlignedCardWavePainter({
    required this.screenWidth,
    required this.backdropHeight,
    required this.cardOffsetX,
    required this.cardOffsetY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(-cardOffsetX, -cardOffsetY);
    _paintJinawiEmeraldWaveField(canvas, screenWidth, backdropHeight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AlignedCardWavePainter oldDelegate) =>
      oldDelegate.screenWidth != screenWidth ||
      oldDelegate.backdropHeight != backdropHeight ||
      oldDelegate.cardOffsetY != cardOffsetY;
}

/// Jinawi emerald promo card painter (slightly brighter than primary emerald) with subtle wave.
class _PromoBannerWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF228B4E),
            Color(0xFF176E3B),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final hill = Path()
      ..moveTo(w * 0.48, h)
      ..quadraticBezierTo(w * 0.72, h * 0.48, w, h * 0.60)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTWH(w * 0.45, h * 0.45, w * 0.55, h * 0.55)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
