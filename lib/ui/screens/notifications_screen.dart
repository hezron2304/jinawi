import 'package:flutter/material.dart';
import '../../domain/models.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';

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
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              itemCount: controller.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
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
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: borderTint),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      controller.markNotificationRead(notif.id);
                      onOpenNotificationDetail(notif.copyWith(isUnread: false));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  notif.category,
                                  style: tt.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: iconTint,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Text(notif.timeAgo, style: tt.labelSmall),
                                  const SizedBox(width: 6),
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
                                      Icons.arrow_forward_rounded,
                                      size: 13,
                                      color: cs.onSurfaceVariant
                                          .withValues(alpha: 0.55),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, color: iconTint, size: 22),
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
                                    ),
                                    const SizedBox(height: 4),
                                    Text(notif.subtitle, style: tt.bodySmall),
                                  ],
                                ),
                              ),
                            ],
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
