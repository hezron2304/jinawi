import 'package:flutter/material.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';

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
            separatorBuilder: (_, _) => const SizedBox(height: 14),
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
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(order.dateLabel, style: tt.labelMedium),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      order.status.label,
                      style: tt.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      isMismatch
                          ? Icons.gpp_maybe_rounded
                          : Icons.receipt_long_rounded,
                      color: fg,
                      size: 21,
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
                            height: 1.38,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Untuk: ${order.portions} ${order.menuName}',
                          style: tt.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.primary.withValues(alpha: 0.85),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.storesSummary} • ${order.purchasedItems.isEmpty ? 1 : order.purchasedItems.length} bahan',
                          style: tt.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: cs.onSurfaceVariant.withValues(alpha: 0.14),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modal ${formatRupiah(order.costPerPortion)}/porsi • ${order.costRatioPercent}%',
                          style: tt.labelSmall?.copyWith(fontSize: 11.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${order.scenarioLabel} • #${order.cartHashShort}',
                          style: tt.labelSmall?.copyWith(
                            fontFamily: 'monospace',
                            fontSize: 10.5,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.72),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupiah(order.totalSpend),
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            'Lihat Detail',
                            style: tt.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: cs.primary,
                            size: 12,
                          ),
                        ],
                      ),
                    ],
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
