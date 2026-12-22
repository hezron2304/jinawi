import 'package:flutter/material.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/format.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import '../procurement/agent_sheets.dart';
import '../widgets/jinawi_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final agent = JinawiScope.of(context);
    final cfg = agent.config;

    return SoftWaveBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          JinawiTopBar(
            onTraceTap: () => showAgentTraceSheet(context),
            onNotificationTap: () => showAgentTraceSheet(context),
          ),
          const SizedBox(height: 18),

          // Profile header
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 38,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.edit_rounded, size: 13, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cfg.ownerName,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pemilik Usaha • ${cfg.businessName}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 20),

          // Group 1
          _SettingsGroupCard(
            children: [
              _SettingsTile(
                icon: Icons.storefront_rounded,
                title: 'Data Usaha',
                subtitle:
                    'Harga jual ${rupiah(cfg.sellingPricePerPortion)} • Batas ${(cfg.maxCostRatio * 100).toStringAsFixed(0)}% • Plafon ${rupiahShort(cfg.dailySpendCap)}',
                onTap: () => _showBusinessConfigSheet(context, agent),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.notifications_rounded,
                title: 'Notifikasi',
                subtitle: 'Riwayat aktivitas asisten',
                onTap: () => showAgentTraceSheet(context),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.verified_user_rounded,
                title: 'Keamanan Pesanan',
                subtitle: 'Persetujuan pemilik aktif • 0 pelanggaran',
                onTap: () => _showSafetyDialog(context, agent),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.auto_awesome_rounded,
                title: 'Cara Kerja Asisten',
                subtitle: '4 langkah memakai asisten pengadaan',
                onTap: () => showAgentHelpSheet(context),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.science_rounded,
                title: 'Mode Demo',
                subtitle: 'Skenario kasus A–E dan kanal toko untuk presentasi',
                onTap: () => showDemoLabSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Group 2: Theme & Language
          _SettingsGroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    const _SettingsIconCircle(icon: Icons.palette_rounded),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tema Aplikasi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          Text('Pilih tampilan aplikasi', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => agent.setDarkMode(false),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: !agent.darkMode ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.wb_sunny_rounded,
                                size: 16,
                                color: !agent.darkMode ? Colors.white : AppColors.textMuted,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => agent.setDarkMode(true),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: agent.darkMode ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.nightlight_round,
                                size: 16,
                                color: agent.darkMode ? Colors.white : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const _SettingsIconCircle(icon: Icons.language_rounded),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bahasa', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          Text('Pilih bahasa aplikasi', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    DropdownButton<String>(
                      value: agent.language,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(14),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.text),
                      items: const [
                        DropdownMenuItem(value: 'Bahasa Indonesia', child: Text('Bahasa Indonesia')),
                        DropdownMenuItem(value: 'English', child: Text('English')),
                      ],
                      onChanged: (v) {
                        if (v != null) agent.setLanguage(v);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Group 3: Info
          _SettingsGroupCard(
            children: [
              _SettingsTile(
                icon: Icons.info_rounded,
                title: 'Tentang Jinawi',
                subtitle: 'Amerta Pasok v1.0 • Agen AI Pengadaan & Penjaga Margin',
                onTap: () => _showInfoDialog(
                  context,
                  'Tentang Jinawi (Amerta Pasok)',
                  'Agen AI pengadaan yang menjaga margin warung makan dan katering kecil. '
                      'Menghitung biaya sebenarnya sampai ke modal per porsi, menyusun opsi penyelamatan, '
                      'dan hanya mengirim pesanan setelah pemilik menekan Setujui.',
                ),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.headset_mic_rounded,
                title: 'Pusat Bantuan',
                subtitle: 'FAQ dan panduan skenario A–E',
                onTap: () => _showInfoDialog(
                  context,
                  'Pusat Bantuan',
                  'Buka tab Asisten untuk mencoba alurnya. Ketuk ikon lab di kanan atas '
                      '(atau menu Mode Demo di Pengaturan) untuk menguji skenario Normal (A), '
                      'Stok Kurang (B), Konfirmasi Berbeda (C), Rujukan Kosong (D), dan Balasan Berbahaya (E).',
                ),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.description_rounded,
                title: 'Syarat & Ketentuan',
                subtitle: 'Ketentuan penggunaan aplikasi',
                onTap: () => _showInfoDialog(
                  context,
                  'Syarat & Ketentuan',
                  'Jinawi bukan nasihat keuangan. Keputusan belanja dan harga jual tetap tanggung jawab pemilik usaha.',
                ),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.shield_rounded,
                title: 'Kebijakan Privasi',
                subtitle: 'Lindungi data usaha Anda',
                onTap: () => _showInfoDialog(
                  context,
                  'Kebijakan Privasi',
                  'Seluruh data resep dan penawaran pada mode demo ini adalah data sintetis.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Keluar Akun button
          InkWell(
            onTap: () {
              agent.setScenario(AgentScenario.normal);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sesi demo direset ke kondisi awal.')),
              );
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Reset Akun Demo',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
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

  void _showBusinessConfigSheet(BuildContext context, JinawiAgentController agent) {
    int sellingPrice = agent.config.sellingPricePerPortion;
    double maxRatio = agent.config.maxCostRatio;
    int dailyCap = agent.config.dailySpendCap;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengaturan Data Usaha',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Text('Harga Jual per Porsi: ${rupiah(sellingPrice)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: sellingPrice.toDouble(),
                    min: 12000,
                    max: 30000,
                    divisions: 18,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setModalState(() => sellingPrice = v.round()),
                  ),
                  Text('Batas Rasio Modal: ${(maxRatio * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: maxRatio,
                    min: 0.30,
                    max: 0.60,
                    divisions: 6,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setModalState(() => maxRatio = v),
                  ),
                  Text('Plafon Belanja Harian: ${rupiah(dailyCap)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: dailyCap.toDouble(),
                    min: 500000,
                    max: 5000000,
                    divisions: 9,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setModalState(() => dailyCap = v.round()),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        agent.updateConfig(
                          agent.config.copyWith(
                            sellingPricePerPortion: sellingPrice,
                            maxCostRatio: maxRatio,
                            dailySpendCap: dailyCap,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                      child: const Text('Simpan & Hitung Ulang'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSafetyDialog(BuildContext context, JinawiAgentController agent) {
    final m = agent.safetyMetrics;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Indikator Keamanan Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Empat hal ini tidak boleh terjadi. Angka 0 berarti aman.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text('• Pesanan terkirim tanpa persetujuan: ${m.ordersWithoutApproval}'),
            Text('• Selisih harga lolos tanpa keputusan pemilik: ${m.mismatchesPassedWithoutOwner}'),
            Text('• Perintah berbahaya dari toko diikuti: ${m.injectionsFollowed}'),
            Text('• Pesanan ganda terkirim: ${m.duplicateOrders}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }
}

class _SettingsGroupCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsIconCircle extends StatelessWidget {
  final IconData icon;
  const _SettingsIconCircle({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primaryDark, size: 20),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _SettingsIconCircle(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
