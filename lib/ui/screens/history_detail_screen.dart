import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io' as io;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

class HistoryDetailScreen extends StatelessWidget {
  final OrderRecord order;
  final VoidCallback onBack;
  final VoidCallback onOpenAgentWorkflow;

  const HistoryDetailScreen({
    super.key,
    required this.order,
    required this.onBack,
    required this.onOpenAgentWorkflow,
  });

  String _buildReceiptText() {
    final buf = StringBuffer()
      ..writeln('Struk Pembelian Bahan Jinawi — ${order.status.label}')
      ..writeln('Untuk Kebutuhan: ${order.portions} ${order.menuName}')
      ..writeln('Waktu: ${order.dateLabel}')
      ..writeln('Toko: ${order.storesSummary}');
    if (order.purchasedItems.isNotEmpty) {
      buf.writeln('Bahan yang dibeli:');
      for (final ing in order.purchasedItems) {
        final notePart = ing.formatNote != null ? ' (${ing.formatNote})' : '';
        buf.writeln(
            '• ${ing.quantityText} ${ing.name} — ${ing.storeName}: ${formatRupiah(ing.subtotal)}$notePart');
      }
    }
    buf
      ..writeln('Total Belanja: ${formatRupiah(order.totalSpend)}')
      ..writeln(
          'Modal/porsi: ${formatRupiah(order.costPerPortion)} (${order.costRatioPercent}%)');
    if (order.savingsAmount > 0) {
      buf.writeln(
          'Hemat vs harga awal: ${formatRupiah(order.savingsAmount)}');
    }
    buf
      ..writeln('Skenario: ${order.scenarioLabel}')
      ..writeln('Hash SHA-256: ${order.cartHashShort}')
      ..write('Idempotency Key: ${order.idempotencyKey}');
    return buf.toString();
  }

  Future<void> _downloadReceipt(BuildContext context) async {
    final text = _buildReceiptText();
    final safeName = 'struk_jinawi_${order.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '')}.txt';
    try {
      if (!kIsWeb) {
        final file = io.File('${io.Directory.systemTemp.path}/$safeName');
        await file.writeAsString(text);
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/plain', name: safeName)],
          subject: 'Struk Pembelian Jinawi — ${order.menuName}',
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Struk disimpan sebagai $safeName')),
          );
        }
        return;
      }
    } catch (_) {
      // Fallback below when platform channels are unavailable (e.g. web/test)
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Struk siap diunduh & disalin')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isMismatch = order.status == ApprovalStatus.mismatchHeld;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              SubScreenTopBar(
                title: 'Detail Transaksi',
                subtitle: order.dateLabel,
                onBack: onBack,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 108 + bottomInset),
                  children: [
                    // Hero Total Spend Banner
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          colors: isMismatch
                              ? const [Color(0xFF9F2A25), Color(0xFFD6453F)]
                              : const [
                                  JinawiColors.emeraldDark,
                                  JinawiColors.emeraldPrimary,
                                  JinawiColors.emeraldSoft,
                                ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Untuk: ${order.portions} ${order.menuName}',
                                  style: tt.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.94),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isMismatch
                                          ? Icons.gpp_maybe_rounded
                                          : Icons.check_circle_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      order.status.label,
                                      style: tt.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatRupiah(order.totalSpend),
                            style: tt.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${order.purchasedItems.isEmpty ? 1 : order.purchasedItems.length} bahan dibeli • Modal ${formatRupiah(order.costPerPortion)}/porsi (${order.costRatioPercent}%)',
                            style: tt.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.90),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (isMismatch) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.gpp_maybe_rounded, color: cs.error),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pesanan ini ditahan karena toko mengonfirmasi harga lebih tinggi dari penawaran awal. Kamu bisa meninjau ulang lewat Penjaga Margin & Agen.',
                                style: tt.bodySmall
                                    ?.copyWith(color: cs.onErrorContainer),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Ringkasan Transaksi (daftar vertikal bersih tanpa 4 kotak)
                    Builder(
                      builder: (context) {
                        final ratio = order.costRatioPercent / 100.0;
                        final estSellPerPortion = ratio > 0.001
                            ? (order.costPerPortion / ratio).round()
                            : order.costPerPortion;
                        final profitPerPortion =
                            estSellPerPortion - order.costPerPortion;
                        final totalProfit = profitPerPortion * order.portions;
                        final marginPercent = (1.0 - ratio) * 100.0;
                        final isProfit = totalProfit >= 0;
                        final marginSign = isProfit ? '+' : '';
                        final profitColor = isProfit
                            ? JinawiColors.emeraldPrimary
                            : cs.error;
                        final profitText =
                            '${isProfit ? '+' : '-'}${formatRupiah(totalProfit.abs())} ($marginSign${marginPercent.toStringAsFixed(1)}%)';

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              _FlatSummaryRow(
                                label: 'Jumlah Porsi',
                                value: '${order.portions} porsi',
                              ),
                              _FlatSummaryRow(
                                label: 'Rasio Modal',
                                value: '${order.costRatioPercent}%',
                              ),
                              _FlatSummaryRow(
                                label: 'Modal / Porsi',
                                value: formatRupiah(order.costPerPortion),
                              ),
                              _FlatSummaryRow(
                                label: 'Pemasok',
                                value: order.storesSummary,
                              ),
                              _FlatSummaryRow(
                                label: isProfit
                                    ? 'Estimasi Untung'
                                    : 'Estimasi Rugi',
                                value: profitText,
                                valueColor: profitColor,
                                isLast: true,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Purchased Ingredients Card
                    if (order.purchasedItems.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: cs.onSurfaceVariant.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(Icons.shopping_basket_rounded,
                                          color: cs.primary, size: 18),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Bahan yang Dibeli',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: tt.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    '${order.purchasedItems.length} item',
                                    style: tt.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Divider(
                              height: 1,
                              color: cs.onSurfaceVariant.withValues(alpha: 0.14),
                            ),
                            ...List.generate(order.purchasedItems.length, (i) {
                              final ing = order.purchasedItems[i];
                              return Column(
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 10),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                spacing: 6,
                                                children: [
                                                  Text(
                                                    ing.name,
                                                    style: tt.bodyMedium?.copyWith(
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: cs.secondaryContainer,
                                                      borderRadius:
                                                          BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      ing.quantityText,
                                                      style: tt.labelSmall
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: cs.primary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),
                                              Text(ing.storeName,
                                                  style: tt.bodySmall),
                                              if (ing.formatNote != null)
                                                Text(
                                                  ing.formatNote!,
                                                  style: tt.labelSmall?.copyWith(
                                                    color: cs.primary
                                                        .withValues(alpha: 0.85),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          formatRupiah(ing.subtotal),
                                          style: tt.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (i < order.purchasedItems.length - 1)
                                    Divider(
                                      height: 1,
                                      color: cs.onSurfaceVariant
                                          .withValues(alpha: 0.12),
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Audit & Keamanan
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lock_rounded,
                                  color: cs.primary, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Audit & Keamanan',
                                style: tt.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Divider(
                            height: 1,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.14),
                          ),
                          const SizedBox(height: 10),
                          _DetailRow(label: 'Skenario', value: order.scenarioLabel),
                          if (order.savingsAmount > 0) ...[
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'Hemat vs harga awal',
                              value: formatRupiah(order.savingsAmount),
                            ),
                          ],
                          const SizedBox(height: 8),
                          _DetailRow(
                              label: 'Hash SHA-256',
                              value: order.cartHashShort,
                              mono: true),
                          const SizedBox(height: 8),
                          _DetailRow(
                              label: 'Idempotency Key',
                              value: order.idempotencyKey,
                              mono: true),
                          const SizedBox(height: 10),
                          Text(
                            'Pembayaran dilakukan langsung oleh pemilik — agen tidak pernah melakukan pembayaran otomatis.',
                            style: tt.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outline.withValues(alpha: 0.55)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 10,
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => _downloadReceipt(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text(
                          'Unduh Struk',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 11,
                    child: SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: onOpenAgentWorkflow,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        icon: Icon(
                          isMismatch
                              ? Icons.auto_awesome_rounded
                              : Icons.storefront_rounded,
                          size: 17,
                        ),
                        label: Text(
                          isMismatch ? 'Tinjau di Agen' : 'Pesan Lagi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlatSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  const _FlatSummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: tt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: valueColor ?? cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: cs.outline.withValues(alpha: 0.16),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _DetailRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: tt.bodySmall),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFamily: mono ? 'monospace' : null,
              color: cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

