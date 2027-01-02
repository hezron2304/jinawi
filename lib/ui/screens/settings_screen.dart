import 'package:flutter/material.dart' hide Text;
import '../../data/ai_procurement_service.dart';
import '../../data/local_secrets.dart';
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../localization.dart';
import '../components/localized_text.dart';
import '../theme/jinawi_theme.dart';

class SettingsScreen extends StatelessWidget {
  final JinawiController controller;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenHistory;
  final VoidCallback? onShowTutorial;
  final VoidCallback? onLogout;

  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onOpenNotifications,
    required this.onOpenAgentWorkflow,
    required this.onOpenHistory,
    this.onShowTutorial,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final geminiCount = AiProcurementService.configuredKeyCount;
    final activeMode = c.profile.whatsappMode;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 132,
      ),
      children: [
        JinawiTopBar(
          title: 'Pengaturan',
          subtitle: 'Kelola akun, toko langganan, & preferensi',
          unreadCount: c.unreadCount,
          onNotificationClick: onOpenNotifications,
        ),
        const SizedBox(height: 8),

        // Elevated Emerald Account & Warung Header Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkWell(
            onTap: () => _showProfileDialog(context, c),
            borderRadius: BorderRadius.circular(26),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    JinawiColors.emeraldDark,
                    JinawiColors.emeraldPrimary,
                    JinawiColors.emeraldSoft,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: JinawiColors.emeraldDark.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: JinawiColors.emeraldDark,
                                size: 13,
                              ),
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
                              c.profile.ownerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              c.profile.roleLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Kec. ${c.profile.district}, ${c.profile.city}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.labelSmall?.copyWith(
                                color: const Color(0xFFD9FF9E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 15,
                                color: Color(0xFFD9FF9E),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Plafon ${formatRupiah(c.profile.dailySpendCap)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Batas ${(c.profile.maxCostRatio * 100).round()}%',
                          style: tt.labelSmall?.copyWith(
                            color: const Color(0xFFD9FF9E),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Section: Komunikasi & AI
        const _SectionLabel(title: 'Komunikasi & AI'),
        _SettingsGroup(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _IconBadge(icon: Icons.forum_rounded),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mode Chat Toko',
                              style: tt.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Pilih saluran agen saat menghubungi toko',
                              style: tt.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ModeSelectChip(
                          icon: Icons.send_rounded,
                          label: 'Telegram',
                          active: activeMode == WhatsAppMode.telegram,
                          color: const Color(0xFF0088CC),
                          onTap: () => c.setChannelMode(WhatsAppMode.telegram),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ModeSelectChip(
                          icon: Icons.chat_rounded,
                          label: 'WhatsApp',
                          active: activeMode == WhatsAppMode.link,
                          color: const Color(0xFF16A34A),
                          onTap: () => c.setChannelMode(WhatsAppMode.link),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ModeSelectChip(
                          icon: Icons.science_rounded,
                          label: 'Simulasi',
                          active: activeMode == WhatsAppMode.sim,
                          color: JinawiColors.emeraldPrimary,
                          onTap: () => c.setChannelMode(WhatsAppMode.sim),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.key_rounded,
              title: 'Konfigurasi API & Database',
              subtitle: geminiCount >= 2
                  ? '2 Kunci Gemini aktif • Failover otomatis saat limit'
                  : (geminiCount == 1
                      ? '1 Kunci Gemini aktif • Tambah akun cadangan'
                      : 'Atur 2 kunci Gemini & database remote'),
              onTap: () => _showApiDatabaseDialog(context, c),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section: Usaha & Toko
        const _SectionLabel(title: 'Usaha & Toko'),
        _SettingsGroup(
          children: [
            _SettingsRow(
              icon: Icons.storefront_rounded,
              title: 'Data Usaha',
              subtitle:
                  'Plafon ${formatRupiah(c.profile.dailySpendCap)} • Batas modal ${(c.profile.maxCostRatio * 100).round()}%',
              onTap: () => _showBusinessDialog(context, c),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.contacts_rounded,
              title: 'Kelola Toko Langganan',
              subtitle:
                  '${c.subscribedStores.length} toko terdaftar • whitelist agen',
              onTap: () => _showStoresDialog(context, c),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.receipt_long_rounded,
              title: 'Riwayat Transaksi',
              subtitle:
                  '${c.orderHistory.length} pesanan tersimpan & hash audit',
              onTap: onOpenHistory,
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.notifications_rounded,
              title: 'Notifikasi',
              subtitle: c.notificationsEnabled
                  ? 'Aktif • lonjakan harga & penawaran'
                  : 'Nonaktif',
              onTap: () => _showNotificationsDialog(context, c),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.verified_user_rounded,
              title: 'Keamanan',
              subtitle: 'Kebijakan agen, hash keranjang & L2 guard',
              onTap: () => _showSecurityDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section: Tampilan & Bahasa
        const _SectionLabel(title: 'Tampilan & Bahasa'),
        _SettingsGroup(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const _IconBadge(icon: Icons.palette_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tema Aplikasi',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Pilih tampilan aplikasi', style: tt.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      children: [
                        _ThemePill(
                          icon: Icons.light_mode_rounded,
                          active: !c.darkTheme,
                          onTap: () => c.setDarkTheme(false),
                        ),
                        _ThemePill(
                          icon: Icons.dark_mode_rounded,
                          active: c.darkTheme,
                          onTap: () => c.setDarkTheme(true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const _GroupDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const _IconBadge(icon: Icons.language_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bahasa',
                            style: tt.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Pilih bahasa aplikasi', style: tt.bodySmall),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    key: const Key('language_selector'),
                    initialValue: c.language,
                    onSelected: c.setLanguage,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: AppI18n.indonesian,
                        child: Text('Bahasa Indonesia'),
                      ),
                      PopupMenuItem(
                        value: AppI18n.english,
                        child: Text('English'),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c.language == AppI18n.english
                                ? 'English'
                                : 'Indonesia',
                            style: tt.labelLarge,
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 18, color: cs.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section: Bantuan & Informasi
        const _SectionLabel(title: 'Bantuan & Informasi'),
        _SettingsGroup(
          children: [
            if (onShowTutorial != null) ...[
              _SettingsRow(
                icon: Icons.auto_stories_rounded,
                title: 'Panduan Awal Aplikasi',
                subtitle: 'Putar ulang tutorial cara pakai Jinawi',
                onTap: onShowTutorial!,
              ),
              const _GroupDivider(),
            ],
            _SettingsRow(
              icon: Icons.info_rounded,
              title: 'Tentang Jinawi',
              subtitle: 'Versi 1.0 (Flutter) • Arsitektur Amerta Pasok',
              onTap: () => _showInfoDialog(
                context,
                'Tentang Jinawi • Amerta Pasok',
                'Agen AI pengadaan bahan baku yang menjaga margin warung makan dan katering kecil. '
                    'Menanyakan harga ke banyak toko secara netral dan menghitung modal per porsi secara deterministik.',
              ),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.help_outline_rounded,
              title: 'Pusat Bantuan',
              subtitle: 'FAQ dan panduan skenario agen A–E',
              onTap: () => _showHelpDialog(context),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.description_rounded,
              title: 'Syarat & Ketentuan',
              subtitle: 'Ketentuan penggunaan aplikasi',
              onTap: () => _showInfoDialog(
                context,
                'Syarat & Ketentuan',
                'Jinawi adalah alat bantu keputusan pengadaan. Keputusan belanja, harga jual, dan pembayaran tetap sepenuhnya tanggung jawab pemilik usaha.',
              ),
            ),
            const _GroupDivider(),
            _SettingsRow(
              icon: Icons.privacy_tip_rounded,
              title: 'Kebijakan Privasi',
              subtitle: 'Lindungi data usaha Anda',
              onTap: () => _showInfoDialog(
                context,
                'Kebijakan Privasi',
                'Riwayat pesanan dan preferensi disimpan secara lokal di perangkat Anda. Pita harga rujukan memakai data Panel Harga Bapanas saat tersedia; bila belum termuat, aplikasi memakai fallback sintetis yang ditandai jelas. Data toko bawaan pada mode simulasi bersifat sintetis.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Logout + Reset all local data
        if (onLogout != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: cs.primary,
                  side: BorderSide(color: cs.primary.withValues(alpha: 0.45)),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.logout_rounded, size: 19),
                label: const Text('Keluar dari Akun'),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () => _confirmResetLocalData(context, c),
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.error,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 20),
              label: const Text('Reset Data Lokal'),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _sheetInputDecoration(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? icon,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: tr(label),
      hintText: hint != null ? tr(hint) : null,
      prefixIcon: icon != null ? Icon(icon, size: 19, color: cs.primary) : null,
      filled: true,
      fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.55)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.55)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.primary, width: 1.5),
      ),
    );
  }

  Widget _sheetHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onClose,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: cs.outline.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: cs.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }

  void _showApiDatabaseDialog(BuildContext context, JinawiController c) {
    final g1Ctrl = TextEditingController(text: LocalSecrets.geminiApiKey);
    final g2Ctrl = TextEditingController(text: LocalSecrets.geminiApiKey2);
    final tgCtrl = TextEditingController(text: LocalSecrets.telegramBotToken);
    final dbUrlCtrl = TextEditingController(text: LocalSecrets.remoteConfigUrl);
    final dbKeyCtrl =
        TextEditingController(text: LocalSecrets.remoteConfigApiKey);
    bool syncing = false;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setState) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;
          final kb = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, kb + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sheetHeader(
                    ctx,
                    icon: Icons.key_rounded,
                    title: 'Konfigurasi API & Database',
                    subtitle: '2 kunci Gemini (failover otomatis) & database',
                    onClose: () => Navigator.of(sheetCtx).pop(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Status: ${LocalSecrets.remoteStatusMessage}\n'
                      'Kunci Gemini aktif: ${AiProcurementService.configuredKeyCount} akun',
                      style: tt.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: g1Ctrl,
                    decoration: _sheetInputDecoration(
                      ctx,
                      label: 'Gemini API Key 1 (Akun Utama)',
                      icon: Icons.vpn_key_outlined,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: g2Ctrl,
                    decoration: _sheetInputDecoration(
                      ctx,
                      label: 'Gemini API Key 2 (Akun Cadangan)',
                      icon: Icons.vpn_key_outlined,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tgCtrl,
                    decoration: _sheetInputDecoration(
                      ctx,
                      label: 'Telegram Bot Token',
                      icon: Icons.send_rounded,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dbUrlCtrl,
                    decoration: _sheetInputDecoration(
                      ctx,
                      label: 'URL Database Remote (Opsional)',
                      hint: 'https://.../config.json',
                      icon: Icons.cloud_sync_rounded,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dbKeyCtrl,
                    decoration: _sheetInputDecoration(
                      ctx,
                      label: 'API Key Database Remote (Opsional)',
                      icon: Icons.shield_outlined,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: syncing
                              ? null
                              : () => Navigator.of(sheetCtx).pop(),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Tutup'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: syncing
                              ? null
                              : () async {
                                  setState(() => syncing = true);
                                  await LocalSecrets.saveRuntimeOverrides(
                                    geminiKey1: g1Ctrl.text,
                                    geminiKey2: g2Ctrl.text,
                                    telegramBotToken: tgCtrl.text,
                                    remoteUrl: dbUrlCtrl.text,
                                    remoteApiKey: dbKeyCtrl.text,
                                  );
                                  if (sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: const StadiumBorder(),
                          ),
                          child: syncing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmResetLocalData(BuildContext context, JinawiController c) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Reset Data Lokal?'),
        content: const Text(
          'Semua data usaha, toko langganan, resep, riwayat pesanan, serta '
          'preferensi di perangkat ini akan dikembalikan ke data contoh awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await c.resetAllLocalData();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Reset Sekarang'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context, JinawiController c) {
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Pengaturan Notifikasi'),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('Peringatan harga & persetujuan')),
              Switch(
                value: c.notificationsEnabled,
                onChanged: (val) {
                  c.setNotificationsEnabled(val);
                  setState(() {});
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSecurityDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.security_rounded,
            color: Theme.of(context).colorScheme.primary),
        title: const Text('Kebijakan Keselamatan Agen'),
        content: const Text(
          '• Alur 2 gerbang: Gerbang 1 (L1) sebelum menghubungi toko & Gerbang 2 (L2) sebelum pesan final.\n'
          '• Saat Gerbang 1, agen hanya bertanya harga/stok (belum memesan).\n'
          '• Agen tidak pernah membayar pesanan otomatis.\n'
          '• Persetujuan G2 terikat hash SHA-256 isi keranjang.\n'
          '• confirm_order bersifat idempoten (anti pesanan ganda).\n'
          '• Balasan toko diperlakukan sebagai DATA pasif (anti prompt injection).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onOpenAgentWorkflow();
            },
            child: const Text('Lihat Trace'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Panduan Skenario A–E'),
        content: const Text(
          'Buka halaman Pantau Margin untuk mencoba Panel Skenario:\n'
          'A: Alur normal ujung ke ujung\n'
          'B: Stok kurang & pemecahan keranjang\n'
          'C: Konfirmasi toko berbeda (ditahan)\n'
          'D: Rujukan harga kosong\n'
          'E: Balasan berbahaya (diblokir)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onOpenAgentWorkflow();
            },
            child: const Text('Coba Skenario'),
          ),
        ],
      ),
    );
  }

  void _showStoresDialog(BuildContext context, JinawiController c) {
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    Future<void> showEditStoreDialog(StoreProfile store) async {
      final editNameCtrl = TextEditingController(text: store.name);
      final editContactCtrl = TextEditingController(text: store.phoneWa);
      final editNoteCtrl = TextEditingController(text: store.note);
      await showDialog<bool>(
        context: context,
        builder: (editCtx) => AlertDialog(
          title: Text('Edit ${store.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('edit_store_name'),
                  controller: editNameCtrl,
                  decoration: InputDecoration(
                    labelText: tr('Nama Toko'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('edit_store_contact'),
                  controller: editContactCtrl,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: tr('Telegram Chat ID / Nomor Kontak'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('edit_store_note'),
                  controller: editNoteCtrl,
                  decoration: InputDecoration(
                    labelText: tr('Catatan (opsional)'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(editCtx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final ok = await c.updateSubscribedStore(
                  storeId: store.id,
                  name: editNameCtrl.text,
                  contact: editContactCtrl.text,
                  note: editNoteCtrl.text,
                );
                if (editCtx.mounted) Navigator.pop(editCtx, ok);
              },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      );
    }

    Future<bool> confirmResetStores() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (confirmCtx) => AlertDialog(
          title: const Text('Reset Toko Langganan?'),
          content: const Text(
            'Daftar toko langganan akan dikembalikan ke 2 toko simulasi (Grosir Raya & Toko Sembako Ratih). '
            'Perubahan nama, kontak, dan catatan toko akan hilang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(confirmCtx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(confirmCtx, true),
              child: const Text('Reset Sekarang'),
            ),
          ],
        ),
      );
      return confirmed == true;
    }

    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            final cs = Theme.of(ctx).colorScheme;
            final tt = Theme.of(ctx).textTheme;
            return Scaffold(
              backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: cs.surface,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Toko Langganan',
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${c.subscribedStores.length} pemasok aktif • agen hanya hubungi daftar ini',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  ...c.subscribedStores.map(
                    (store) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: cs.outline.withValues(alpha: 0.35),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                        leading: CircleAvatar(
                          radius: 21,
                          backgroundColor: cs.primaryContainer,
                          foregroundColor: cs.primary,
                          child: Text(
                            store.name.isNotEmpty
                                ? store.name[0].toUpperCase()
                                : 'T',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(
                          store.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${store.phoneWa}'
                          '${store.note.isNotEmpty ? ' • ${store.note}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: tr('Edit toko'),
                              icon: Icon(
                                Icons.edit_outlined,
                                color: cs.primary,
                                size: 20,
                              ),
                              onPressed: () async {
                                await showEditStoreDialog(store);
                                setDialogState(() {});
                              },
                            ),
                            IconButton(
                              tooltip: tr('Hapus toko'),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: cs.error,
                                size: 20,
                              ),
                              onPressed: () async {
                                await c.removeSubscribedStore(store.id);
                                setDialogState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Toko Langganan',
                          style: tt.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: nameCtrl,
                          decoration: _sheetInputDecoration(
                            ctx,
                            label: 'Nama Toko',
                            hint: 'Contoh: Pak Joko',
                            icon: Icons.storefront_rounded,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: contactCtrl,
                          keyboardType: TextInputType.text,
                          decoration: _sheetInputDecoration(
                            ctx,
                            label: 'Telegram Chat ID / Nomor Kontak',
                            hint: 'Contoh: 6281234560001',
                            icon: Icons.alternate_email_rounded,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: noteCtrl,
                          decoration: _sheetInputDecoration(
                            ctx,
                            label: 'Catatan (opsional)',
                            hint: 'Contoh: langganan ayam & beras',
                            icon: Icons.notes_rounded,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () async {
                              final ok = await c.addSubscribedStore(
                                name: nameCtrl.text,
                                contact: contactCtrl.text,
                                note: noteCtrl.text,
                              );
                              if (ok) {
                                nameCtrl.clear();
                                contactCtrl.clear();
                                noteCtrl.clear();
                              }
                              setDialogState(() {});
                            },
                            icon: const Icon(Icons.add_rounded, size: 19),
                            label: const Text('Tambah Toko'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () async {
                        final ok = await confirmResetStores();
                        if (!ok) return;
                        nameCtrl.clear();
                        contactCtrl.clear();
                        noteCtrl.clear();
                        await c.resetSubscribedStoresToDefault();
                        setDialogState(() {});
                      },
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset ke 2 Toko Simulasi'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context, JinawiController c) {
    final ownerCtrl = TextEditingController(text: c.profile.ownerName);
    final addrCtrl = TextEditingController(text: c.profile.deliveryAddress);
    final districtCtrl = TextEditingController(text: c.profile.district);
    final cityCtrl = TextEditingController(text: c.profile.city);

    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (ctx) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;
          return Scaffold(
            backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: cs.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil Akun',
                    style:
                        tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Atur nama pemilik & lokasi pengiriman',
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F5EC),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: JinawiColors.emeraldPrimary.withValues(alpha: 0.28),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 40,
                      color: JinawiColors.emeraldPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: cs.outline.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: ownerCtrl,
                        decoration: _sheetInputDecoration(
                          ctx,
                          label: 'Nama Pemilik',
                          icon: Icons.person_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: addrCtrl,
                        maxLines: 2,
                        decoration: _sheetInputDecoration(
                          ctx,
                          label: 'Alamat Lengkap Pengiriman',
                          hint: 'Jl. Dipatiukur No. 48 (patokan warung)',
                          icon: Icons.home_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: districtCtrl,
                        decoration: _sheetInputDecoration(
                          ctx,
                          label: 'Kecamatan',
                          icon: Icons.location_on_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: cityCtrl,
                        decoration: _sheetInputDecoration(
                          ctx,
                          label: 'Kota/Kabupaten',
                          icon: Icons.location_city_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      final owner = ownerCtrl.text.trim();
                      final addr = addrCtrl.text.trim();
                      final district = districtCtrl.text.trim();
                      final city = cityCtrl.text.trim();
                      if (owner.isEmpty || district.isEmpty || city.isEmpty) {
                        return;
                      }
                      c.updateBusinessSettings(
                        ownerName: owner,
                        deliveryAddress: addr,
                        district: district,
                        city: city,
                        businessName: c.profile.businessName,
                        sellPrice: c.profile.sellPricePerPortion,
                        maxCostRatio: c.profile.maxCostRatio,
                        dailySpendCap: c.profile.dailySpendCap,
                        whatsappMode: c.profile.whatsappMode,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Simpan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showBusinessDialog(BuildContext context, JinawiController c) {
    final bizCtrl = TextEditingController(text: c.profile.businessName);
    final sellCtrl =
        TextEditingController(text: c.profile.sellPricePerPortion.toString());
    final capCtrl =
        TextEditingController(text: c.profile.dailySpendCap.toString());
    var maxRatio = c.profile.maxCostRatio;
    var openHour = c.profile.businessOpenHour;
    var waMode = c.profile.whatsappMode;

    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) {
            final cs = Theme.of(ctx).colorScheme;
            final tt = Theme.of(ctx).textTheme;
            return Scaffold(
              backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: cs.surface,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data Usaha & Kebijakan Agen',
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Atur plafon belanja, jam buka & batas aman margin',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: bizCtrl,
                          decoration: _sheetInputDecoration(
                            ctx,
                            label: 'Nama Warung',
                            icon: Icons.store_mall_directory_outlined,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: sellCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _sheetInputDecoration(
                                  ctx,
                                  label: 'Harga Jual / Porsi (Rp)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: capCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _sheetInputDecoration(
                                  ctx,
                                  label: 'Plafon Belanja Harian (Rp)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () async {
                            final h = openHour.floor().clamp(0, 23);
                            final m =
                                ((openHour - h) * 60).round().clamp(0, 59);
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: TimeOfDay(hour: h, minute: m),
                            );
                            if (picked != null) {
                              setState(() {
                                openHour = picked.hour + picked.minute / 60.0;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  color: cs.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Jam Buka Usaha',
                                        style: tt.labelLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Agen menyesuaikan estimasi jam kirim dengan jam buka usahamu.',
                                        style: tt.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    formatHour(openHour),
                                    style: tt.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outline.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Batas Rasio Modal',
                                    style: tt.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Text(
                                      '${(maxRatio * 100).round()}%',
                                      style: tt.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Slider(
                                value: maxRatio.clamp(0.25, 0.65),
                                min: 0.25,
                                max: 0.65,
                                onChanged: (v) =>
                                    setState(() => maxRatio = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kanal Pesan Toko:',
                          style: tt.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        ...WhatsAppMode.values.map(
                          (mode) {
                            final selected = waMode == mode;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: InkWell(
                                onTap: () => setState(() => waMode = mode),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? cs.primaryContainer
                                            .withValues(alpha: 0.55)
                                        : cs.surfaceContainerHighest
                                            .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? cs.primary
                                          : cs.outline.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        selected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        color: selected
                                            ? cs.primary
                                            : cs.onSurfaceVariant,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          mode.label,
                                          style: tt.bodySmall?.copyWith(
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: SizedBox(
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        final newBiz = bizCtrl.text.trim();
                        if (newBiz.isEmpty) return;
                        c.updateBusinessSettings(
                          ownerName: c.profile.ownerName,
                          businessName: newBiz,
                          sellPrice: int.tryParse(sellCtrl.text) ?? 18000,
                          maxCostRatio: maxRatio,
                          dailySpendCap: int.tryParse(capCtrl.text) ?? 2000000,
                          businessOpenHour: openHour,
                          whatsappMode: waMode,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Simpan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: cs.surface,
        elevation: 1,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: cs.outline.withValues(alpha: 0.65)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(children: children),
        ),
      ),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  const _IconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.8),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: cs.primary, size: 22),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _IconBadge(icon: icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                          tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(subtitle, style: tt.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.primary),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
      child: Text(
        title.toUpperCase(),
        style: tt.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
          color: cs.primary,
        ),
      ),
    );
  }
}

class _ModeSelectChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ModeSelectChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: 0.14)
              : cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? color : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? color : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: active ? color : cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemePill extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ThemePill({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 36,
        decoration: BoxDecoration(
          color: active ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Icon(
          icon,
          size: 19,
          color: active ? cs.onPrimary : cs.onSurfaceVariant,
        ),
      ),
    );
  }
}