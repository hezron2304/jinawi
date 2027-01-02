import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../components/localized_text.dart';
import '../theme/jinawi_theme.dart';

enum _HistoryFilter { all, confirmed, held }

class HistoryScreen extends StatefulWidget {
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
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  List<OrderRecord> _filteredOrders(List<OrderRecord> all) {
    return switch (_filter) {
      _HistoryFilter.all => all,
      _HistoryFilter.confirmed =>
        all.where((o) => o.status == ApprovalStatus.confirmed).toList(),
      _HistoryFilter.held =>
        all.where((o) => o.status == ApprovalStatus.mismatchHeld).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final orders = _filteredOrders(widget.controller.orderHistory);
    final totalSpend = orders.fold<int>(0, (sum, o) => sum + o.totalSpend);

    return ColoredBox(
      color: cs.surface,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          if (widget.isTopLevelTab) ...[
            JinawiTopBar(
              title: 'Riwayat Transaksi',
              subtitle: 'Pantau seluruh pesanan & audit keranjang',
              unreadCount: widget.controller.unreadCount,
              onNotificationClick: widget.onOpenNotifications,
            ),
            const SizedBox(height: 4),
          ] else
            SubScreenTopBar(
              title: 'Riwayat Transaksi',
              subtitle: 'Ketuk transaksi untuk melihat rincian pesanan',
              onBack: widget.onBack,
            ),

          // ShopeePay-style horizontal filter pills
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _HistoryFilterPill(
                  label: 'Semua',
                  selected: _filter == _HistoryFilter.all,
                  onTap: () => setState(() => _filter = _HistoryFilter.all),
                ),
                const SizedBox(width: 8),
                _HistoryFilterPill(
                  label: 'Terkonfirmasi',
                  selected: _filter == _HistoryFilter.confirmed,
                  onTap: () =>
                      setState(() => _filter = _HistoryFilter.confirmed),
                ),
                const SizedBox(width: 8),
                _HistoryFilterPill(
                  label: 'Ditahan',
                  selected: _filter == _HistoryFilter.held,
                  onTap: () => setState(() => _filter = _HistoryFilter.held),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // DANA-style section header bar with total spend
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
              children: [
                Expanded(
                  child: Text(
                    'Transaksi Terbaru',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '-${formatRupiah(totalSpend)}',
                  style: tt.labelMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
          ),

          // Clean edge-to-edge flat list with hairline dividers
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Belum ada transaksi pada filter ini.',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.only(
                      bottom: widget.isTopLevelTab ? 124 : 32,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      thickness: 0.8,
                      indent: 74,
                      endIndent: 20,
                      color: cs.outline.withValues(alpha: 0.28),
                    ),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _OrderHistoryRow(
                        order: order,
                        onTap: () => widget.onOpenOrderDetail(order),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HistoryFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? cs.primaryContainer.withValues(alpha: 0.45)
              : cs.surface,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: selected ? cs.primary : cs.outline.withValues(alpha: 0.45),
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: tt.labelMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderHistoryRow extends StatelessWidget {
  final OrderRecord order;
  final VoidCallback onTap;

  const _OrderHistoryRow({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isMismatch = order.status == ApprovalStatus.mismatchHeld;
    final iconBg = isMismatch
        ? cs.errorContainer.withValues(alpha: 0.7)
        : cs.primaryContainer.withValues(alpha: 0.65);
    final iconFg = isMismatch ? cs.error : JinawiColors.emeraldPrimary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // DANA-style clean rounded square icon tile
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: iconFg.withValues(alpha: 0.16),
                ),
              ),
              child: Icon(
                isMismatch
                    ? Icons.gpp_maybe_rounded
                    : Icons.receipt_long_rounded,
                color: iconFg,
                size: 21,
              ),
            ),
            const SizedBox(width: 14),

            // Title + date/status subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.purchasedSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    order.dateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Right side: crisp compact nominal + tiny status indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '-${formatRupiah(order.totalSpend)}',
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isMismatch ? 'Ditahan' : order.status.label,
                  style: tt.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isMismatch ? cs.error : JinawiColors.emeraldPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
