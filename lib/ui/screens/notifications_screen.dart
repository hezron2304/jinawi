import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';
import '../theme/jinawi_theme.dart';

class NotificationsScreen extends StatelessWidget {
  final JinawiController controller;
  final VoidCallback onBack;
  final ValueChanged<NotificationItem> onOpenNotificationDetail;

  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenNotificationDetail,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final unread = controller.unreadCount;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Notifikasi',
            onBack: onBack,
          ),

          // ShopeePay-style section subheader: Info Jinawi | Baca Semua(X)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.42),
              border: Border(
                top: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
                bottom: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Info Jinawi',
                  style: tt.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                if (unread > 0)
                  InkWell(
                    onTap: controller.markAllNotificationsRead,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        'Baca Semua ($unread)',
                        style: tt.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    'Semua terbaca',
                    style: tt.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),

          // Clean edge-to-edge ShopeePay-style flat rows with hairline dividers
          Expanded(
            child: controller.notifications.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada notifikasi.',
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 28),
                    itemCount: controller.notifications.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      thickness: 0.8,
                      indent: 74,
                      endIndent: 20,
                      color: cs.outline.withValues(alpha: 0.25),
                    ),
                    itemBuilder: (context, index) {
                      final notif = controller.notifications[index];
                      final isMarginAlert = notif.category == 'Margin';
                      final icon = switch (notif.category) {
                        'Harga' => Icons.storefront_rounded,
                        'Margin' => Icons.warning_amber_rounded,
                        'Pesanan' => Icons.receipt_long_rounded,
                        _ => Icons.notifications_active_rounded,
                      };
                      final circleColor = isMarginAlert
                          ? const Color(0xFFEA580C)
                          : (notif.category == 'Harga'
                              ? const Color(0xFFD97706)
                              : JinawiColors.emeraldPrimary);

                      return Material(
                        color: notif.isUnread
                            ? cs.primaryContainer.withValues(alpha: 0.22)
                            : cs.surface,
                        child: InkWell(
                          onTap: () {
                            controller.markNotificationRead(notif.id);
                            onOpenNotificationDetail(
                              notif.copyWith(isUnread: false),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Crisp colored circle badge like ShopeePay
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: circleColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    icon,
                                    color: Colors.white,
                                    size: 21,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notif.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.titleSmall?.copyWith(
                                          fontWeight: notif.isUnread
                                              ? FontWeight.w800
                                              : FontWeight.w700,
                                          fontSize: 14.5,
                                          color: cs.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notif.subtitle,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: tt.bodySmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          height: 1.4,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        notif.timeAgo,
                                        style: tt.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant
                                              .withValues(alpha: 0.78),
                                          fontSize: 11.5,
                                        ),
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
        ],
      ),
    );
  }
}
