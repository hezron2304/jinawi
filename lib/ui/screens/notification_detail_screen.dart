import 'package:flutter/material.dart' hide Text;
import '../../data/mock_store_simulator.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/image_mappers.dart';
import '../components/jinawi_header.dart';
import '../theme/jinawi_theme.dart';
import '../components/localized_text.dart';

class NotificationDetailScreen extends StatelessWidget {
  final NotificationItem notif;
  final VoidCallback onBack;
  final ValueChanged<String> onOpenIngredientStores;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenHistory;

  const NotificationDetailScreen({
    super.key,
    required this.notif,
    required this.onBack,
    required this.onOpenIngredientStores,
    required this.onOpenAgentWorkflow,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final lowerText = '${notif.title} ${notif.subtitle}'.toLowerCase();

    final pageSubtitle = switch (notif.category) {
      'Harga' => 'Penawaran toko • ${notif.timeAgo}',
      'Margin' => 'Peringatan AI • ${notif.timeAgo}',
      'Pesanan' => 'Konfirmasi pesanan • ${notif.timeAgo}',
      _ => 'Informasi AI • ${notif.timeAgo}',
    };

    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback onPrimary;

    if (notif.category == 'Harga' && lowerText.contains('telur')) {
      primaryLabel = 'Cek Daftar Toko Telur';
      primaryIcon = Icons.storefront_rounded;
      onPrimary = () => onOpenIngredientStores('telur_ayam');
    } else if (notif.category == 'Harga' && lowerText.contains('cabai')) {
      primaryLabel = 'Cek Daftar Toko Cabai';
      primaryIcon = Icons.storefront_rounded;
      onPrimary = () => onOpenIngredientStores('cabai_rawit');
    } else if (notif.category == 'Harga') {
      primaryLabel = 'Bandingkan Toko Bahan';
      primaryIcon = Icons.storefront_rounded;
      onPrimary = () => onOpenIngredientStores('telur_ayam');
    } else if (notif.category == 'Pesanan') {
      primaryLabel = 'Lihat Riwayat Transaksi';
      primaryIcon = Icons.receipt_long_rounded;
      onPrimary = onOpenHistory;
    } else {
      primaryLabel = 'Buka Penjaga Margin & Agen';
      primaryIcon = Icons.auto_awesome_rounded;
      onPrimary = onOpenAgentWorkflow;
    }

    final ingKey = lowerText.contains('telur')
        ? 'telur_ayam'
        : lowerText.contains('cabai')
            ? 'cabai_rawit'
            : lowerText.contains('ayam')
                ? 'ayam'
                : lowerText.contains('beras')
                    ? 'beras'
                    : 'telur_ayam';
    final catItem = MockStoreSimulator.catalogItems
        .where((e) => e.key == ingKey)
        .firstOrNull;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              SubScreenTopBar(
                title: 'Detail Notifikasi',
                subtitle: pageSubtitle,
                onBack: onBack,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 104 + bottomPad),
                  children: [
                    if (notif.category == 'Harga') ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          height: 190,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                JinawiAssets.ingredientImage(ingKey),
                                fit: BoxFit.cover,
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: const [0.0, 0.55, 1.0],
                                    colors: [
                                      Colors.transparent,
                                      JinawiColors.emeraldDark
                                          .withValues(alpha: 0.25),
                                      JinawiColors.emeraldDark
                                          .withValues(alpha: 0.88),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 16,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notif.title,
                                      style: tt.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      notif.subtitle,
                                      style: tt.bodySmall?.copyWith(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: cs.outline.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Harga Ditawarkan', style: tt.labelSmall),
                            Text(
                              '${formatRupiah(catItem?.todayAvgPrice ?? 28000)}/${catItem?.unit ?? 'kg'}',
                              style: tt.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Pemasok: ${catItem?.bestStoreName ?? 'Toko Maju Jaya'} • Estimasi antar 05.00–05.30',
                              style: tt.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ] else if (notif.category == 'Margin') ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF8F221E),
                              JinawiColors.coralError,
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peringatan Margin AI',
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notif.title,
                              style: tt.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.subtitle,
                              style: tt.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Saran Opsi Penyelamatan dari AI',
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      _RescueTile(
                        badge: 'Opsi 1',
                        title: 'Sambal Campur 50:50',
                        desc:
                            'Ganti separuh cabai rawit dengan cabai keriting yang sedang turun harga.',
                      ),
                      const SizedBox(height: 8),
                      _RescueTile(
                        badge: 'Opsi 2',
                        title: 'Sesuaikan Porsi Protein',
                        desc:
                            'Kurangi takaran 10g/porsi bila disetujui pemilik (izin L2).',
                      ),
                      const SizedBox(height: 8),
                      _RescueTile(
                        badge: 'Opsi 3',
                        title: 'Cek Toko Alternatif',
                        desc:
                            'Bandingkan harga & ongkir langsung di seluruh pemasok hari ini.',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => onOpenIngredientStores(
                            lowerText.contains('cabai') ? 'cabai_rawit' : 'ayam',
                          ),
                          icon: const Icon(Icons.storefront_rounded, size: 17),
                          label: const Text('Cek Daftar Toko Bahan Ini'),
                        ),
                      ),
                    ] else if (notif.category == 'Pesanan') ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [
                              JinawiColors.emeraldDark,
                              JinawiColors.emeraldPrimary,
                              JinawiColors.emeraldSoft,
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Terverifikasi & Tercatat',
                              style: tt.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notif.title,
                              style: tt.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.subtitle,
                              style: tt.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: cs.outline.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ringkasan Alur 2 Gerbang',
                              style: tt.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            const _TimelineCheck(
                                'Gerbang 1 (L1): Toko dihubungi untuk cek harga'),
                            const _TimelineCheck(
                                'Negosiasi terbatas & hitung ulang margin selesai'),
                            const _TimelineCheck(
                                'Gerbang 2 (L2): Pesanan final disetujui pemilik'),
                            const _TimelineCheck(
                                'Daftar belanja siap kirim tersusun deterministik'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: onOpenAgentWorkflow,
                          icon: const Icon(Icons.security_rounded, size: 17),
                          label: const Text('Lihat Log Kerja Agen'),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notif.title,
                              style: tt.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(notif.subtitle, style: tt.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomPad),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outline.withValues(alpha: 0.55)),
                ),
              ),
              child: SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: onPrimary,
                  icon: Icon(primaryIcon, size: 18),
                  label: Text(primaryLabel),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RescueTile extends StatelessWidget {
  final String badge;
  final String title;
  final String desc;

  const _RescueTile({
    required this.badge,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badge,
              style: tt.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(desc, style: tt.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineCheck extends StatelessWidget {
  final String text;
  const _TimelineCheck(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: cs.primary, size: 17),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: tt.bodySmall)),
        ],
      ),
    );
  }
}

