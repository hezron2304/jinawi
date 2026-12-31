import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';

class HistoryScreen extends StatelessWidget {
  final JinawiController controller;
  final bool isTopLevelTab;
  final VoidCallback onBack;
  final VoidCallback onOpenNotifications;
  final ValueChanged<OrderRecord> onOpenOrderDetail;

  const HistoryScreen({
    super.key,
    required this.controller,
    this.isTopLevelTab = true,
    required this.onBack,
    required this.onOpenNotifications,
    required this.onOpenOrderDetail,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top),
        if (isTopLevelTab) ...[
          JinawiTopBar(
            unreadCount: controller.unreadCount,
            onNotificationClick: onOpenNotifications,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Transaksi',
                    style: tt.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${controller.orderHistory.length} pesanan tersimpan • ketuk untuk halaman detail',
                    style: tt.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ] else
          SubScreenTopBar(
            title: 'Riwayat Transaksi',
            subtitle: 'Ketuk kartu untuk melihat rincian pesanan',
            onBack: onBack,
          ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              isTopLevelTab ? 132 : 36,
            ),
            itemCount: controller.orderHistory.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final order = controller.orderHistory[index];
              return _OrderHistoryCard(
                order: order,
                onTap: () => onOpenOrderDetail(order),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  final OrderRecord order;
  final VoidCallback onTap;

  const _OrderHistoryCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isMismatch = order.status == ApprovalStatus.mismatchHeld;
    final bg = switch (order.status) {
      ApprovalStatus.confirmed => cs.primaryContainer,
      ApprovalStatus.mismatchHeld => cs.errorContainer,
      _ => cs.surfaceContainerHighest,
    };
    final fg = switch (order.status) {
      ApprovalStatus.confirmed => cs.primary,
      ApprovalStatus.mismatchHeld => cs.error,
      _ => cs.onSurfaceVariant,
    };
    final borderColor = isMismatch
        ? cs.error.withValues(alpha: 0.30)
        : cs.onSurfaceVariant.withValues(alpha: 0.24);

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isMismatch
                      ? Icons.gpp_maybe_rounded
                      : Icons.receipt_long_rounded,
                  color: fg,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.purchasedSummary,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          order.dateLabel,
                          style: tt.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            isMismatch ? 'Ditahan' : order.status.label,
                            style: tt.labelSmall?.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRupiah(order.totalSpend),
                    style: tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
