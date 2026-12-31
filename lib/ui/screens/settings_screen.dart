import 'package:flutter/material.dart' hide Text;
import '../../domain/models.dart';
import '../components/formatters.dart';
import '../components/jinawi_header.dart';
import '../jinawi_controller.dart';
import '../localization.dart';
import '../components/localized_text.dart';

class SettingsScreen extends StatelessWidget {
  final JinawiController controller;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenAgentWorkflow;
  final VoidCallback onOpenHistory;

  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onOpenNotifications,
    required this.onOpenAgentWorkflow,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 132,
      ),
      children: [
        JinawiTopBar(
          unreadCount: c.unreadCount,
          onNotificationClick: onOpenNotifications,
        ),
        const SizedBox(height: 6),

        // Profile Header -> buka dialog Profil Akun
        InkWell(
          onTap: () => _showProfileDialog(context, c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person_rounded,
                          color: cs.primary, size: 40),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: cs.surface,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.edit_rounded,
                              color: cs.primary, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.profile.ownerName,
                        style: tt.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${c.profile.roleLabel} • ${c.profile.businessName}\n'
                        'Kec. ${c.profile.district}, ${c.profile.city}',
                        style: tt.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.primary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Group 1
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
        const SizedBox(height: 14),

        // Group 2: Theme & Language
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
        const SizedBox(height: 14),

        // Group 3: About & Help
        _SettingsGroup(
          children: [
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

        // Reset all local data
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: () => _confirmResetLocalData(context, c),
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.error,
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 20),
              label: const Text('Reset Data Lokal'),
            ),
          ),
        ),
      ],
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

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;
          return AlertDialog(
            title: const Text('Kelola Toko Langganan'),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daftarkan pemasok langganan Anda. Agen hanya menghubungi kontak di daftar ini — penjual cukup membalas chat biasa tanpa aplikasi khusus.',
                      style: tt.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    ...c.subscribedStores.map(
                      (store) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: CircleAvatar(
                          radius: 18,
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
                          style: tt.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${store.phoneWa}'
                          '${store.note.isNotEmpty ? ' • ${store.note}' : ''}',
                          maxLines: 2,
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
                                size: 21,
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
                                size: 21,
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
                    const Divider(),
                    Text(
                      'Tambah Toko Langganan',
                      style: tt.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: tr('Nama Toko'),
                        hintText: tr('Contoh: Pak Joko'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: contactCtrl,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        labelText: tr('Telegram Chat ID / Nomor Kontak'),
                        hintText: tr('Contoh: 6281234560001'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteCtrl,
                      decoration: InputDecoration(
                        labelText: tr('Catatan (opsional)'),
                        hintText: tr('Contoh: langganan ayam & beras'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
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
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tambah Toko'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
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
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showProfileDialog(BuildContext context, JinawiController c) {
    final ownerCtrl = TextEditingController(text: c.profile.ownerName);
    final districtCtrl = TextEditingController(text: c.profile.district);
    final cityCtrl = TextEditingController(text: c.profile.city);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profil Akun'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ownerCtrl,
                decoration: const InputDecoration(labelText: 'Nama Pemilik'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: districtCtrl,
                decoration: const InputDecoration(labelText: 'Kecamatan'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'Kota/Kabupaten'),
              ),
              const SizedBox(height: 12),
              Text(
                'Peran: ${c.profile.roleLabel}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              Text(
                'Usaha: ${c.profile.businessName}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final owner = ownerCtrl.text.trim();
              final district = districtCtrl.text.trim();
              final city = cityCtrl.text.trim();
              if (owner.isEmpty || district.isEmpty || city.isEmpty) return;
              c.updateBusinessSettings(
                ownerName: owner,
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
            child: const Text('Simpan'),
          ),
        ],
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
    var waMode = c.profile.whatsappMode;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Data Usaha & Kebijakan Agen'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: bizCtrl,
                  decoration: InputDecoration(labelText: tr('Nama Warung')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sellCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: tr('Harga Jual / Porsi (Rp)'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: capCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: tr('Plafon Belanja Harian (Rp)'),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Batas Rasio Modal: ${(maxRatio * 100).round()}%'),
                Slider(
                  value: maxRatio.clamp(0.25, 0.65),
                  min: 0.25,
                  max: 0.65,
                  onChanged: (v) => setState(() => maxRatio = v),
                ),
                const Text('Kanal Pesan Toko:'),
                ...WhatsAppMode.values.map(
                  (mode) => InkWell(
                    onTap: () => setState(() => waMode = mode),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            waMode == mode
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: waMode == mode
                                ? Theme.of(ctx).colorScheme.primary
                                : Theme.of(ctx).colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              mode.label,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final newBiz = bizCtrl.text.trim();
                if (newBiz.isEmpty) return;
                c.updateBusinessSettings(
                  ownerName: c.profile.ownerName,
                  businessName: newBiz,
                  sellPrice: int.tryParse(sellCtrl.text) ?? 18000,
                  maxCostRatio: maxRatio,
                  dailySpendCap: int.tryParse(capCtrl.text) ?? 2000000,
                  whatsappMode: waMode,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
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