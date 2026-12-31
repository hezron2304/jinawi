import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';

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

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          SubScreenTopBar(
            title: 'Notifikasi',
            subtitle: controller.unreadCount > 0
                ? '${controller.unreadCount} belum dibaca • ketuk untuk halaman penuh'
                : 'Semua sudah dibaca • ketuk untuk detail',
            onBack: onBack,
            trailing: controller.unreadCount > 0
                ? TextButton(
                    onPressed: controller.markAllNotificationsRead,
                    child: const Text('Tandai Dibaca'),
                  )
                : null,
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: controller.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final notif = controller.notifications[index];
                final isMarginAlert = notif.category == 'Margin';
                final icon = switch (notif.category) {
                  'Harga' => Icons.storefront_rounded,
                  'Margin' => Icons.warning_amber_rounded,
                  'Pesanan' => Icons.receipt_long_rounded,
                  _ => Icons.notifications_active_rounded,
                };
                final iconBg =
                    isMarginAlert ? cs.errorContainer : cs.primaryContainer;
                final iconTint = isMarginAlert ? cs.error : cs.primary;
                final borderTint = notif.isUnread
                    ? (isMarginAlert
                        ? cs.error.withValues(alpha: 0.30)
                        : cs.primary.withValues(alpha: 0.28))
                    : cs.onSurfaceVariant.withValues(alpha: 0.22);

                return Material(
                  color: notif.isUnread
                      ? cs.surface
                      : cs.surface.withValues(alpha: 0.94),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: borderTint),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      controller.markNotificationRead(notif.id);
                      onOpenNotificationDetail(notif.copyWith(isUnread: false));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: iconBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: iconTint, size: 19),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notif.title,
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: notif.isUnread
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: iconBg,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Text(
                                        notif.category,
                                        style: tt.labelSmall?.copyWith(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: iconTint,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        notif.timeAgo,
                                        style: tt.labelSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (notif.isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: iconTint,
                                shape: BoxShape.circle,
                              ),
                            )
                          else
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: cs.onSurfaceVariant.withValues(alpha: 0.65),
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
