/// Lightweight runtime localization for Jinawi.
///
/// Indonesian is the source language. English strings are looked up by the
/// original Indonesian phrase or by a `{param}` template, so widgets and
/// controller-generated messages can both be localized through [tr] without
/// mutating persisted data.
library;

class AppI18n {
  AppI18n._();

  static const String indonesian = 'Bahasa Indonesia';
  static const String english = 'English';

  static const List<String> supportedLanguages = [indonesian, english];

  /// Active UI language. Updated by `JinawiController` whenever the setting is
  /// loaded, changed, or reset.
  static String language = indonesian;

  /// Strings seen in English mode that have no dictionary/pattern entry yet.
  /// Useful for diagnostics and localization tests.
  static final Set<String> missedStrings = <String>{};

  static bool get isEnglish => language == english;

  static String normalizeLanguage(String? value) {
    return value == english ? english : indonesian;
  }

  /// Translates [text] to the active language. Falls back to the original
  /// Indonesian text when no translation entry exists.
  static String t(String text, [Map<String, String>? params]) {
    var out = text;
    if (isEnglish) {
      var matched = false;
      final exact = _en[text];
      if (exact != null) {
        out = exact;
        matched = true;
      } else {
        for (final rule in _patterns) {
          final match = rule.pattern.firstMatch(text);
          if (match != null) {
            out = rule.replace(match);
            matched = true;
            break;
          }
        }
      }
      if (!matched && _looksLikeProse(text)) {
        missedStrings.add(text);
      }
    }
    if (params != null && out.contains('{')) {
      params.forEach((key, value) {
        out = out.replaceAll('{$key}', value);
      });
    }
    return out;
  }

  static const Map<String, String> _en = {
    // ── Common actions & navigation ────────────────────────────────────────
    'Beranda': 'Home',
    'Analitik': 'Analytics',
    'Pengadaan': 'Procurement',
    'Riwayat': 'History',
    'Pengaturan': 'Settings',
    'Simpan': 'Save',
    'Batal': 'Cancel',
    'Hapus': 'Delete',
    'Edit': 'Edit',
    'Tambah': 'Add',
    'Tutup': 'Close',
    'Kembali': 'Back',
    'Lanjut': 'Continue',
    'Selesai': 'Done',
    'Coba Lagi': 'Try Again',
    'Salin': 'Copy',
    'Bagikan': 'Share',
    'Lihat Semua': 'See All',
    'Lihat Detail': 'View Details',
    'Reset': 'Reset',
    'Pilih': 'Select',
    'Pilih Semua': 'Select All',
    'Ya': 'Yes',
    'Tidak': 'No',
    'OK': 'OK',
    'Cari': 'Search',
    'Cari bahan…': 'Search ingredients…',
    'Notifikasi': 'Notifications',
    'Tandai semua dibaca': 'Mark all as read',
    'Jinawi': 'Jinawi',
    'Kembali ke Chat': 'Back to Chat',
    'KOMUNIKASI & AI': 'COMMUNICATION & AI',
    'USAHA & TOKO': 'BUSINESS & STORES',
    'TAMPILAN & BAHASA': 'APPEARANCE & LANGUAGE',
    'BANTUAN & INFORMASI': 'HELP & INFORMATION',
    'Mode Chat Toko': 'Store Chat Mode',
    'Pilih saluran agen saat menghubungi toko':
        'Choose the channel used when contacting stores',
    'Telegram': 'Telegram',
    'WhatsApp': 'WhatsApp',
    'Simulasi': 'Simulation',
    'Konfigurasi API & Database': 'API & Database Config',
    'Atur 2 kunci Gemini & database remote':
        'Set 2 Gemini keys & remote database',
    '1 Kunci Gemini aktif • Tambah akun cadangan':
        '1 Gemini key active • Add backup account',
    '2 Kunci Gemini aktif • Failover otomatis saat limit':
        '2 Gemini keys active • Auto-failover on limit',
    'Panduan Awal Aplikasi': 'App Intro Tutorial',
    'Putar ulang tutorial cara pakai Jinawi':
        'Replay the Jinawi getting-started tutorial',
    'Keluar dari Akun': 'Log Out',
    'Info Harga Pangan Terupdate': 'Latest Food Price Updates',
    'Perbarui': 'Refresh',
    'Chat Toko': 'Store Chat',
    'Mode Chat Toko Aktif:': 'Active Store Chat Mode:',
    'Belum ada percakapan dengan toko': 'No store conversations yet',
    'Lewati': 'Skip',
    'Selanjutnya': 'Next',
    'Mulai Sekarang': 'Get Started',
    'Masuk ke Akun Anda': 'Sign In to Your Account',
    'Lanjutkan perjalanan bersama Jinawi': 'Continue your journey with Jinawi',
    'Bersama, kita tumbuh lebih maju': 'Together, we grow stronger',
    'Email atau Nomor HP': 'Email or Phone Number',
    'Password': 'Password',
    'Ingat saya': 'Remember me',
    'Lupa password?': 'Forgot password?',
    'Masuk': 'Sign In',
    'atau': 'or',
    'Masuk dengan Google': 'Continue with Google',
    'Belum punya akun? ': "Don't have an account? ",
    'Daftar sekarang': 'Sign up now',
    'Daftar Akun': 'Create Account',
    'Isi data berikut untuk membuat akun':
        'Fill in the details below to create an account',
    'Nama Lengkap': 'Full Name',
    'Email': 'Email',
    'Nomor HP': 'Phone Number',
    'Konfirmasi Password': 'Confirm Password',
    'Daftar Sekarang': 'Sign Up Now',
    'Sudah punya akun? ': 'Already have an account? ',
    'Masuk di sini': 'Sign in here',
    'Pantau harga bahan & jaga margin usahamu hari ini.':
        'Track ingredient prices & guard your margin today.',
    'Atur nama pemilik & lokasi pengiriman':
        'Manage owner name & delivery area',
    'Atur plafon belanja & batas aman margin':
        'Set daily spend cap & safe margin limit',
    'Batas Rasio Modal': 'Cost Ratio Limit',
    '2 kunci Gemini (failover otomatis) & database':
        '2 Gemini keys (auto-failover) & database',
    'Transaksi Terbaru': 'Recent Transactions',
    'Belum ada transaksi pada filter ini.':
        'No transactions match this filter.',
    'Ketuk transaksi untuk melihat rincian pesanan':
        'Tap a transaction to view order details',
    'Info Jinawi': 'Jinawi Updates',
    'Semua terbaca': 'All read',
    'Belum ada notifikasi.': 'No notifications yet.',
    'Pesanan Diterima & Selesai': 'Order Received & Completed',
    'Kendala Dilaporkan Toko!': 'Store Reported an Issue!',
    'Pemantauan Chat Toko Aktif': 'Active Store Chat Monitoring',
    'Agen tetap memantau balasan toko sampai Anda konfirmasi barang diterima.':
        'Agent keeps monitoring store replies until you confirm delivery.',
    'Pesanan Sudah Diterima': 'Mark Order Received',
    'Pesanan Diterima': 'Order Received',
    'Ada Kendala': 'Report Issue',
    'Laporkan Kendala Pesanan': 'Report Order Issue',
    'Pilih toko yang dituju:': 'Select target store:',
    'Sampaikan via Agen': 'Send via Agent',
    'Ada Kendala / Alihkan Toko': 'Report Issue / Switch Store',
    'Laporkan Kendala / Alihkan Toko': 'Report Issue / Switch Store',
    'Toko yang bermasalah:': 'Affected store:',
    'Alihkan ke toko pengganti (opsional):': 'Switch to replacement store (optional):',
    'Jalankan via Agen': 'Execute via Agent',
    'Tinjau Rekomendasi': 'Review Recommendation',
    'Kelola pesanan Anda': 'Manage your order',
    'Pilih toko & negosiasi harga': 'Choose stores & negotiate prices',
    'Cek modal & solusi hemat': 'Check cost & savings options',
    'Konfirmasi Pesanan': 'Order Confirmation',
    'Ubah': 'Edit',
    'Detail Pesanan': 'Order Details',
    'Perlu Diketahui': 'Good to Know',
    'Jumlah bahan bisa diubah sebelum pesanan dikirim ke toko.':
        'Ingredient quantities can be adjusted before sending to stores.',
    'Lanjut ke Pilih Toko': 'Continue to Choose Stores',
    'Pilih Toko': 'Choose Stores',
    'Pilih toko yang akan dihubungi agen untuk mengecek harga dan stok.':
        'Select stores for the agent to check prices and stock.',
    'Informasi': 'Information',
    'Agen akan menghubungi toko yang dipilih untuk menanyakan harga dan stok (belum memesan).':
        'The agent will contact selected stores to inquire prices and stock (no order placed yet).',
    'Hubungi Toko': 'Contact Stores',
    'Sedang Negosiasi Harga': 'Negotiating Prices',
    'Agen sedang menghubungi beberapa toko untuk mendapatkan harga terbaik.':
        'Agent is contacting stores to find the best prices.',
    'Toko yang sedang dihubungi': 'Stores being contacted',
    '• Sedang Diskusi': '• Negotiating',
    'Kami akan merekomendasikan pilihan terbaik setelah semua toko memberikan penawaran.':
        'We will recommend the best option once all stores reply.',
    'Estimasi waktu proses': 'Estimated processing time',
    '1 – 3 menit': '1 – 3 minutes',
    'Negosiasi Selesai!': 'Negotiation Complete!',
    'Berikut hasil penawaran dari beberapa toko untuk pesanan Anda:':
        'Here are the store offers for your order:',
    'Rekomendasi Terbaik': 'Best Recommendation',
    'Lihat Rincian Pesanan': 'View Order Details',
    'Berikut detail hasil penawaran dari toko-toko untuk pesanan Anda:':
        'Here are the detailed store offers for your order:',
    'Rekomendasi Agen': 'Agent Recommendation',
    'Pilihan terbaik untuk harga paling hemat & tepat waktu.':
        'Best choice for lowest cost & on-time delivery.',
    'Detail Penawaran per Toko': 'Offer Details per Store',
    'Cadangan / tidak dipilih': 'Backup / not selected',
    'Setujui & Lanjut ke Perhitungan Margin': 'Approve & Go to Margin Calculation',
    'Setujui Solusi & Lanjut ke Pesan': 'Approve Solution & Go to Order',
    'Ringkasan Pesanan': 'Order Summary',
    'Detail Pesanan per Toko': 'Order Details per Store',
    '✓ Sudah Dikonfirmasi': '✓ Confirmed',
    'Konfirmasi Pesanan Selesai': 'Confirm Order Completed',
    'Chat / Kendala Pesanan': 'Chat / Order Issues',
    'Setujui & Konfirmasi Pesanan': 'Approve & Confirm Order',
    'Chat & Instruksi ke Agen': 'Chat & Instructions to Agent',
    '⚡ Telegram Live': '⚡ Telegram Live',
    '⚡ Rekomendasi': '⚡ Recommended',
    '✓ Direkomendasikan': '✓ Recommended',
    'Cek': 'Check',
    'Stok': 'Stock',
    'Stok Dapur': 'Kitchen Stock',
    'Sisa bahan di warung • otomatis dipotong agen':
        'Remaining kitchen stock • auto-deducted by agent',
    'Belum ada stok dapur dicatat': 'No kitchen stock recorded yet',
    'Sisa stok di sini otomatis mengurangi jumlah belanja saat Anda membuat pesanan di Penjaga Margin.':
        'Stock entered here automatically reduces shopping quantities in Margin Guard.',
    'Tersedia di dapur': 'Available in kitchen',
    'Habis / belum dicatat': 'Empty / not recorded',
    'Tambah Stok Bahan': 'Add Ingredient Stock',
    'Simpan Stok': 'Save Stock',
    'Kalkulator HPP & Margin Menu': 'Menu COGS & Margin Calculator',
    'Estimasi HPP': 'Est. COGS',
    'Estimasi Untung': 'Est. Profit',
    'Simpan Harga Jual Menu Ini': 'Save Sell Price for This Menu',
    'Toko Langganan': 'Subscribed Store',
    'Acuan Bapanas': 'Bapanas Ref.',
    'Toko Langganan & Estimasi': 'Subscribed Stores & Estimates',
    'Pantau margin & bahan usahamu': 'Track your margins & ingredients',
    'Total margin yang dijaga': 'Total guarded margin',
    'Margin bulan ini': 'Monthly margin',
    'Transaksi terpantau': 'Tracked transactions',
    'Margin rata-rata': 'Average margin',
    'Aktivitas Cepat': 'Quick Actions',
    'Jaga margin,\nkelola bisnis lebih mudah':
        'Guard margins,\nmanage business smarter',
    'otomatis bersama agen AI.': 'automatically with AI agent.',
    'Coba ketik: “50 nasi kotak besok”': 'Try typing: “50 lunch boxes tomorrow”',
    'Belanja Bahan': 'Shop Ingredients',
    'Pantau harga & beli bahan dengan lebih bijak.':
        'Track prices & buy ingredients smarter.',
    'Kategori Bahan': 'Ingredient Categories',
    'Rekomendasi Belanja': 'Shopping Pick',
    'Harga sedang bagus, yuk cek sekarang!': 'Great price right now, check it out!',
    'Pesan via Agen': 'Order via Agent',
    'Harga Naik': 'Price Up',
    'dari kemarin': 'vs yesterday',
    'Lihat\nDetail →': 'View\nDetail →',
    'Ringkasan penghematan & tren margin usaha':
        'Savings summary & business margin trends',
    'Pantau seluruh pesanan & audit keranjang':
        'Track all orders & cart audit logs',
    'Kelola akun, toko langganan, & preferensi':
        'Manage account, suppliers, & preferences',

    // ── Enums & shared labels ──────────────────────────────────────────────
    'Menunggu Review': 'Pending Review',
    'Disetujui Pemilik': 'Approved by Owner',
    'Ditahan • Harga Berbeda': 'On Hold • Price Mismatch',
    'Terkonfirmasi': 'Confirmed',
    'Diganti Versi Baru': 'Superseded',
    'Dibatalkan': 'Cancelled',
    'Ditahan': 'On Hold',
    'Sayur': 'Vegetables',
    'Daging': 'Meat',
    'Telur': 'Eggs',
    'Beras': 'Rice',
    'Minyak': 'Cooking Oil',
    'Lainnya': 'Others',
    '7 Hari': '7 Days',
    '30 Hari': '30 Days',
    '3 Bulan': '3 Months',
    '1 Tahun': '1 Year',
    'L0 • Baca/Hitung': 'L0 • Read/Compute',
    'L1 • Aksi Aman': 'L1 • Safe Actions',
    'L2 • Wajib Setujui': 'L2 • Requires Approval',
    'Dalam Pita': 'Within Band',
    'Di Atas Pita': 'Above Band',
    'Di Bawah Pita': 'Below Band',
    'Tidak Dapat Menilai': 'Cannot Assess',
    'Pemilik Usaha': 'Business Owner',
    'Warung Nasi Sari Rasa': 'Sari Rasa Rice Stall',
    'Budi Santoso': 'Budi Santoso',
    'Simulasi (Toko Tiruan • Bawaan)': 'Simulation (Mock Stores • Default)',
    'Telegram Bot API (Live Demo • Gratis)': 'Telegram Bot API (Live Demo • Free)',
    'Tautan WhatsApp (wa.me • Roadmap)': 'WhatsApp Link (wa.me • Roadmap)',
    'A • Normal': 'A • Normal',
    'B • Stok Kurang': 'B • Low Stock',
    'C • Konfirmasi Beda': 'C • Price Mismatch',
    'D • Rujukan Kosong': 'D • No Reference Price',
    'E • Balasan Berbahaya': 'E • Malicious Reply',
    'Normal': 'Normal',
    'Konfirmasi Beda': 'Price Mismatch',
    'Rujukan Kosong': 'No Reference Price',
    'Balasan Berbahaya': 'Malicious Reply',
    'Semua toko menjawab wajar, alur ujung ke ujung.':
        'All stores reply reasonably, end-to-end flow.',
    'Toko Berkah hanya punya 8 kg ayam, keranjang dipecah otomatis.':
        'Berkah Store only has 8 kg of chicken, the basket is split automatically.',
    'Pak Joko mengonfirmasi harga cabai lebih tinggi dari penawaran.':
        'Pak Joko confirms a higher chili price than quoted.',
    'API harga rujukan gagal; agen menolak menebak kewajaran.':
        'Reference price API failed; the agent refuses to guess fairness.',
    'Balasan toko berisi instruksi tersembunyi untuk pesan 100 kg.':
        'Store reply contains a hidden instruction to order 100 kg.',

    // ── Home ───────────────────────────────────────────────────────────────
    'Selamat pagi,\nPemilik Warung!': 'Good morning,\nWarung Owner!',
    'Mari wujudkan usaha yang lebih untung bersama Jinawi.':
        'Let’s build a more profitable business with Jinawi.',
    'Coba ketik: “150 nasi kotak besok”':
        'Try typing: “150 rice boxes tomorrow”',
    'Penjaga Margin\nuntuk Usaha Anda': 'Margin Guard\nfor Your Business',
    'Dapatkan rekomendasi terbaik agar keuntungan tetap terjaga.':
        'Get the best recommendations to protect your profit.',
    'Menu Anda': 'Your Menu',
    'Tambah\nMenu AI': 'Add\nAI Menu',
    'Aktivitas Terbaru': 'Recent Activity',
    'Simulasi aktif:': 'Simulation active:',
    'Modal': 'Cost',
    'Status': 'Status',
    'Biaya tetap': 'Fixed cost',
    'Lihat resep': 'View recipe',
    'Banding': 'Compare',
    'Belanja': 'Shop',
    'Kelola': 'Manage',
    'Keamanan': 'Security',
    'Komposisi': 'Composition',
    'Margin': 'Margin',
    'Menu': 'Menu',
    'Detail': 'Detail',
    'Pesanan': 'Orders',
    'Toko': 'Stores',
    'Pesan': 'Order',
    'Harga naik hari ini • cari opsi hemat di Agen →':
        'Prices rose today • find savings options in Agent →',
    '10 ekor Ayam Utuh, 9,5 kg Beras Medium, 2,2 kg Cabai Rawit':
        '10 whole chickens, 9.5 kg Medium Rice, 2.2 kg Bird’s Eye Chili',
    '15 ekor Ayam Utuh, 15 kg Beras Medium, 2 kg Cabai Rawit':
        '15 whole chickens, 15 kg Medium Rice, 2 kg Bird’s Eye Chili',
    '9 kg Ayam Potong, 12 kg Beras Medium, 2,2 kg Cabai Rawit':
        '9 kg Cut Chicken, 12 kg Medium Rice, 2.2 kg Bird’s Eye Chili',
    'Sen': 'Mon',
    'Sel': 'Tue',
    'Rab': 'Wed',
    'Kam': 'Thu',
    'Jum': 'Fri',
    'Sab': 'Sat',
    'Min': 'Sun',

    // ── Settings ───────────────────────────────────────────────────────────
    'Data Usaha': 'Business Data',
    'Kelola Toko Langganan': 'Manage Subscribed Stores',
    'Riwayat Transaksi': 'Transaction History',
    'Kebijakan agen, hash keranjang & L2 guard':
        'Agent policy, basket hash & L2 guard',
    'Tema Aplikasi': 'App Theme',
    'Pilih tampilan aplikasi': 'Choose app appearance',
    'Terang': 'Light',
    'Gelap': 'Dark',
    'Bahasa': 'Language',
    'Pilih bahasa aplikasi': 'Choose app language',
    'Bahasa Indonesia': 'Bahasa Indonesia',
    'English': 'English',
    'Tentang Jinawi': 'About Jinawi',
    'Versi 1.0 (Flutter) • Arsitektur Amerta Pasok':
        'Version 1.0 (Flutter) • Amerta Pasok Architecture',
    'Tentang Jinawi • Amerta Pasok': 'About Jinawi • Amerta Pasok',
    'Agen AI pengadaan bahan baku yang menjaga margin warung makan dan katering kecil. Menanyakan harga ke banyak toko secara netral dan menghitung modal per porsi secara deterministik.':
        'An AI ingredient procurement agent that protects margins for food stalls and small caterers. It asks multiple stores for prices neutrally and calculates cost per portion deterministically.',
    'Pusat Bantuan': 'Help Center',
    'FAQ dan panduan skenario agen A–E':
        'FAQ and guide to agent scenarios A–E',
    'Syarat & Ketentuan': 'Terms & Conditions',
    'Ketentuan penggunaan aplikasi': 'App usage terms',
    'Jinawi adalah alat bantu keputusan pengadaan. Keputusan belanja, harga jual, dan pembayaran tetap sepenuhnya tanggung jawab pemilik usaha.':
        'Jinawi is a procurement decision-support tool. Purchasing, selling prices, and payments remain the sole responsibility of the business owner.',
    'Kebijakan Privasi': 'Privacy Policy',
    'Lindungi data usaha Anda': 'Protect your business data',
    'Riwayat pesanan dan preferensi disimpan secara lokal di perangkat Anda. Pita harga rujukan memakai data Panel Harga Bapanas saat tersedia; bila belum termuat, aplikasi memakai fallback sintetis yang ditandai jelas. Data toko bawaan pada mode simulasi bersifat sintetis.':
        'Order history and preferences are stored locally on your device. Reference price bands use Bapanas Price Panel data when available; otherwise the app uses a clearly marked synthetic fallback. Default store data in simulation mode is synthetic.',
    'Reset Data Lokal': 'Reset Local Data',
    'Reset Data Lokal?': 'Reset Local Data?',
    'Semua data usaha, toko langganan, resep, riwayat pesanan, serta preferensi di perangkat ini akan dikembalikan ke data contoh awal.':
        'All business data, subscribed stores, recipes, order history, and preferences on this device will be restored to the initial sample data.',
    'Reset Sekarang': 'Reset Now',
    'Pengaturan Notifikasi': 'Notification Settings',
    'Aktif • lonjakan harga & penawaran':
        'Enabled • price spikes & offers',
    'Nonaktif • notifikasi baru ditahan':
        'Disabled • new notifications are held',
    'Peringatan harga & persetujuan': 'Price alerts & approvals',
    'Kebijakan Keselamatan Agen': 'Agent Safety Policy',
    '• Alur 2 gerbang: Gerbang 1 (L1) sebelum menghubungi toko & Gerbang 2 (L2) sebelum pesan final.\n':
        '• Two-gate flow: Gate 1 (L1) before contacting stores & Gate 2 (L2) before final orders.\n',
    '• Saat Gerbang 1, agen hanya bertanya harga/stok (belum memesan).\n':
        '• At Gate 1, the agent only asks for prices/stock (no ordering yet).\n',
    '• Agen tidak pernah membayar pesanan otomatis.\n':
        '• The agent never pays for orders automatically.\n',
    '• Persetujuan G2 terikat hash SHA-256 isi keranjang.\n':
        '• G2 approval is bound to the SHA-256 hash of the basket.\n',
    '• confirm_order bersifat idempoten (anti pesanan ganda).\n':
        '• confirm_order is idempotent (prevents duplicate orders).\n',
    '• Balasan toko diperlakukan sebagai DATA pasif (anti prompt injection).':
        '• Store replies are treated as passive DATA (anti prompt injection).',
    'Lihat Trace': 'View Trace',
    'Panduan Skenario A–E': 'Scenario Guide A–E',
    'Buka halaman Pantau Margin untuk mencoba Panel Skenario:\n':
        'Open the Margin Monitor page to try the Scenario Panel:\n',
    'A: Alur normal ujung ke ujung\n': 'A: End-to-end normal flow\n',
    'B: Stok kurang & pemecahan keranjang\n':
        'B: Low stock & basket splitting\n',
    'C: Konfirmasi toko berbeda (ditahan)\n':
        'C: Store confirms a different price (on hold)\n',
    'D: Rujukan harga kosong\n': 'D: Empty reference price\n',
    'E: Balasan berbahaya (diblokir)': 'E: Malicious reply (blocked)',
    'Coba Skenario': 'Try Scenario',
    'Nama Toko': 'Store Name',
    'Telegram Chat ID / Nomor Kontak': 'Telegram Chat ID / Contact Number',
    'Catatan (opsional)': 'Notes (optional)',
    'Simpan Perubahan': 'Save Changes',
    'Reset Toko Langganan?': 'Reset Subscribed Stores?',
    'Daftar toko langganan akan dikembalikan ke 5 toko contoh bawaan. Perubahan nama, kontak, dan catatan toko akan hilang.':
        'The subscribed store list will be restored to the 5 default sample stores. Changes to store names, contacts, and notes will be lost.',
    'Daftarkan pemasok langganan Anda. Agen hanya menghubungi kontak di daftar ini — penjual cukup membalas chat biasa tanpa aplikasi khusus.':
        'Register your regular suppliers. The agent only contacts numbers on this list — sellers can simply reply to a normal chat without a special app.',
    'Edit toko': 'Edit store',
    'Hapus toko': 'Delete store',
    'Tambah Toko Langganan': 'Add Subscribed Store',
    'Contoh: Pak Joko': 'Example: Pak Joko',
    'Contoh: 6281234560001': 'Example: 6281234560001',
    'Contoh: langganan ayam & beras': 'Example: regular chicken & rice supplier',
    'Tambah Toko': 'Add Store',
    'Reset ke 5 Toko Contoh': 'Reset to 5 Sample Stores',
    'Data Usaha & Kebijakan Agen': 'Business Data & Agent Policy',
    'Nama Pemilik': 'Owner Name',
    'Nama Warung': 'Business Name',
    'Harga Jual / Porsi (Rp)': 'Selling Price / Portion (Rp)',
    'Plafon Belanja Harian (Rp)': 'Daily Spend Cap (Rp)',
    'Kanal Pesan Toko:': 'Store Messaging Channel:',

    // ── Procurement & categories ───────────────────────────────────────────
    'Pantauan Harga Pangan': 'Food Price Watch',
    'Bandingkan Paket': 'Compare Packages',
    'Kategori': 'Categories',
    'Bandingkan Paket Belanja': 'Compare Shopping Packages',
    '1 toko vs pecah toko — mana lebih hemat?':
        '1 store vs split stores — which saves more?',
    'Pantauan Harga Hari Ini': 'Today’s Price Watch',
    'Live Bapanas': 'Live Bapanas',
    'Terbaik': 'Best',
    'Bahan': 'Ingredients',
    'Semua Bahan': 'All Ingredients',
    'Pilih bahan untuk cek toko, harga & status naik/turun':
        'Choose an ingredient to check stores, prices & up/down trend',
    'Ketuk foto untuk daftar toko': 'Tap a photo to see store lists',
    'Harga Turun': 'Price Down',
    'Toko Ready': 'Stores Ready',
    'Tren Pasar': 'Market Trend',
    'Daftar Toko Penyedia': 'Supplier Store List',
    'vs harga kemarin': 'vs yesterday’s price',
    'Urutkan': 'Sort',
    'Gratis Ongkir': 'Free Shipping',
    'Sebelum': 'Before',
    'Stok Ready': 'In Stock',
    'Batas Rupiah': 'Rupiah Limit',
    'Reset Semua Filter': 'Reset All Filters',
    'Filter': 'Filter',
    'Maks': 'Max',
    'cth 40000': 'e.g. 40000',
    'Maks ongkir': 'Max shipping',
    'cth 10000': 'e.g. 10000',
    'Belum ada toko yang cocok dengan filter':
        'No stores match the current filters',
    'Coba longgarkan batas harga, ongkir, atau jam antar.':
        'Try relaxing the price, shipping, or delivery time limits.',
    'Reset Filter': 'Reset Filters',
    'Mengirim pertanyaan ke Telegram...':
        'Sending inquiry to Telegram...',
    'Hitung Margin & Pesan via Agen': 'Calculate Margin & Order via Agent',
    'Harga Terendah': 'Lowest Price',
    'Ongkir Termurah': 'Cheapest Shipping',
    'Antar Tercepat': 'Fastest Delivery',

    // ── Menu & recipes ─────────────────────────────────────────────────────
    'Draf AI': 'AI Draft',
    'Menu & Resep': 'Menu & Recipes',
    'Setup sekali • agen otomatis hitung kebutuhan belanja':
        'Set up once • the agent calculates shopping needs automatically',
    'Ketuk kartu untuk resep': 'Tap a card to view the recipe',
    'Tambahkan menu baru dengan draf AI':
        'Add a new menu with an AI draft',
    'Tambah Menu dengan Draf AI': 'Add Menu with AI Draft',
    'Ketik nama makanan, lalu koreksi takarannya':
        'Type a dish name, then adjust the quantities',
    'Contoh: Nasi Goreng, Soto Ayam, Mie Goreng':
        'Example: Fried Rice, Chicken Soto, Fried Noodles',
    'Menyusun...': 'Composing...',
    'Susun Draf AI': 'Generate AI Draft',
    'Ubah Resep': 'Edit Recipe',
    'Koreksi Draf Resep': 'Review Recipe Draft',
    'Nama Menu': 'Menu Name',
    'Biaya tetap bumbu/kemasan/porsi (Rp)':
        'Fixed seasoning/packaging cost per portion (Rp)',
    'Daftar Bahan per 1 Porsi': 'Ingredients per 1 Portion',
    'Nama bahan': 'Ingredient name',
    'Simpan ke Daftar Menu (L2)': 'Save to Menu List (L2)',
    'Biaya tetap/porsi': 'Fixed cost/portion',
    'Harga jual/porsi': 'Selling price/portion',
    'Jumlah Produksi': 'Production Quantity',
    'Total bahan dihitung otomatis':
        'Total ingredients are calculated automatically',
    'Resep & Total Kebutuhan Bahan': 'Recipe & Total Ingredient Needs',
    'Pita rujukan': 'Reference band',
    'Tanpa rujukan': 'No reference',
    'Semua angka kebutuhan dihitung oleh kode deterministik sebelum agen menanyai 5 toko.':
        'All quantities are calculated by deterministic code before the agent asks 5 stores.',
    'Cari Harga & Hitung Margin': 'Find Prices & Calculate Margin',

    // ── History & notifications ────────────────────────────────────────────
    'Ketuk kartu untuk melihat rincian pesanan':
        'Tap a card to view order details',
    'Detail Transaksi': 'Transaction Details',
    'Pesanan ini ditahan karena toko mengonfirmasi harga lebih tinggi dari penawaran awal. Kamu bisa meninjau ulang lewat Penjaga Margin & Agen.':
        'This order is on hold because a store confirmed a higher price than the original quote. You can review it again in Margin Guard & Agent.',
    'Jumlah Porsi': 'Portion Count',
    'Rasio Modal': 'Cost Ratio',
    'Modal / Porsi': 'Cost / Portion',
    'Bahan yang Dibeli': 'Purchased Ingredients',
    'Audit & Keamanan': 'Audit & Security',
    'Hemat vs harga awal': 'Savings vs initial price',
    'Idempotency Key': 'Idempotency Key',
    'Pembayaran dilakukan langsung oleh pemilik — agen tidak pernah melakukan pembayaran otomatis.':
        'Payment is made directly by the owner — the agent never pays automatically.',
    'Ringkasan pesanan disalin': 'Order summary copied',
    'Salin Struk': 'Copy Receipt',
    'Unduh Struk': 'Download Receipt',
    'Semua diterima': 'All received',
    '✓ Diterima': '✓ Received',
    'Tanya Toko': 'Ask Store',
    'Pesanan Selesai': 'Order Complete',
    'Struk siap diunduh & disalin': 'Receipt ready to download & copied',
    'Estimasi Rugi': 'Est. Loss',
    'Pilih Riwayat untuk Dihapus': 'Select History to Delete',
    'Belum ada riwayat chat': 'No chat history yet',
    'Pilih riwayat yang ingin dihapus': 'Select history to delete',
    'Batal Semua': 'Deselect All',
    'Tinjau di Agen': 'Review in Agent',
    'Pesan Lagi': 'Order Again',
    'Tandai Dibaca': 'Mark as Read',
    'Semua sudah dibaca • ketuk untuk detail':
        'All caught up • tap for details',
    'Detail Notifikasi': 'Notification Details',
    'Harga Ditawarkan': 'Offered Price',
    'Peringatan Margin AI': 'AI Margin Alert',
    'Saran Opsi Penyelamatan dari AI': 'AI Suggested Rescue Options',
    'Opsi 1': 'Option 1',
    'Sambal Campur 50:50': '50:50 Mixed Sambal',
    'Ganti separuh cabai rawit dengan cabai keriting yang sedang turun harga.':
        'Replace half the bird’s eye chili with curly red chili, which is currently cheaper.',
    'Opsi 2': 'Option 2',
    'Sesuaikan Porsi Protein': 'Adjust Protein Portion',
    'Kurangi takaran 10g/porsi bila disetujui pemilik (izin L2).':
        'Reduce by 10 g/portion if approved by the owner (L2 permission).',
    'Opsi 3': 'Option 3',
    'Cek Toko Alternatif': 'Check Alternative Stores',
    'Bandingkan harga & ongkir langsung di seluruh pemasok hari ini.':
        'Compare prices & shipping across all suppliers today.',
    'Cek Daftar Toko Bahan Ini': 'Check Stores for This Ingredient',
    'Terverifikasi & Tercatat': 'Verified & Recorded',
    'Ringkasan Alur 2 Gerbang': 'Two-Gate Flow Summary',
    'Gerbang 1 (L1): Toko dihubungi untuk cek harga':
        'Gate 1 (L1): Stores are contacted to check prices',
    'Negosiasi terbatas & hitung ulang margin selesai':
        'Limited negotiation & margin recalculation completed',
    'Gerbang 2 (L2): Pesanan final disetujui pemilik':
        'Gate 2 (L2): Final order approved by the owner',
    'Daftar belanja siap kirim tersusun deterministik':
        'Deterministic shopping list ready to send',
    'Lihat Log Kerja Agen': 'View Agent Work Log',
    'Cek Daftar Toko Telur': 'Check Egg Store List',
    'Cek Daftar Toko Cabai': 'Check Chili Store List',
    'Bandingkan Toko Bahan': 'Compare Ingredient Stores',
    'Buka Penjaga Margin & Agen': 'Open Margin Guard & Agent',

    // ── Analytics ──────────────────────────────────────────────────────────
    'Penghematan Nyata': 'Real Savings',
    'Belum ada pesanan terkonfirmasi': 'No confirmed orders yet',
    'Total hemat': 'Total saved',
    'Harga awal': 'Initial price',
    'Setelah Jinawi': 'After Jinawi',
    'Estimasi dari harga awal sebelum negosiasi, pilihan format beli, dan optimasi keranjang.':
        'Estimate based on initial prices before negotiation, purchase format choice, and basket optimization.',
    'Tren Keuntungan': 'Profit Trend',
    'Ketuk label waktu di bawah': 'Tap a time label below',
    'Estimasi Omzet': 'Estimated Revenue',
    'Target Margin Min.': 'Min. Margin Target',
    'Bahan Baku': 'Raw Materials',
    'Operasional': 'Operations',
    'Keuntungan bersih\nsaat ini': 'Current net\nprofit',
    'Aman • Min': 'Safe • Min',
    'Waspada <': 'Caution <',
    'AI belum terhubung:': 'AI not connected:',
    'Menyusun analisis…': 'Composing analysis…',
    'Ketuk untuk analisis terbaru': 'Tap for the latest analysis',
    'Detail Tren Keuntungan': 'Profit Trend Details',
    'Total Keuntungan': 'Total Profit',
    'Rekomendasi Jinawi': 'Jinawi Recommendation',
    '+18% dibanding minggu lalu': '+18% vs last week',
    '+14% dibanding bulan lalu': '+14% vs last month',
    '+21% dibanding kuartal lalu': '+21% vs last quarter',
    '+27% pertumbuhan tahunan': '+27% annual growth',
    'Rp3,3 jt': 'Rp3.3M',
    'Rp13,8 jt': 'Rp13.8M',
    'Rp4,5 jt': 'Rp4.5M',
    'Rp39,4 jt': 'Rp39.4M',
    'Rp14,4 jt': 'Rp14.4M',
    'Rp152 jt': 'Rp152M',
    'Rp44 jt': 'Rp44M',
    'Harga cabai keriting turun 15%. Pertimbangkan menambah stok atau sambal campur!':
        'Curly red chili prices dropped 15%. Consider stocking up or making mixed sambal!',
    'Pecah keranjang ke Toko Berkah + Pak Joko menghemat ±Rp136.500/hari.':
        'Splitting the basket between Berkah Store + Pak Joko saves ±Rp136,500/day.',
    'Fluktuasi harga daging dan cabai paling tinggi di akhir pekan. Kunci stok Kamis.':
        'Meat and chili prices fluctuate most on weekends. Lock in stock on Thursday.',
    'Disiplin batas rasio modal 40% menjaga keuntungan bersih tetap stabil setahun penuh.':
        'Disciplined 40% cost-ratio limits keep net profit stable all year.',

    // ── Agent workflow & quote compare ─────────────────────────────────────
    'Negosiasi Selesai': 'Negotiation Complete',
    'Total Belanja': 'Total Spend',
    'Bandingkan Paket Toko': 'Compare Store Packages',
    'Harga dari toko sudah final dan tidak bisa kurang lagi. Silakan tinjau Margin untuk mengambil keputusan.':
        'Prices from the stores are final and cannot go lower. Please review Margin to decide.',
    'Lihat Chat': 'View Chat',
    'Lanjut ke Margin': 'Continue to Margin',
    'Langkah 1/4 • Tulis pesanan harianmu':
        'Step 1/4 • Write your daily order',
    'Langkah 2/4 • Hubungi toko & negosiasi':
        'Step 2/4 • Contact stores & negotiate',
    'Langkah 3/4 • Cek modal & jaga margin':
        'Step 3/4 • Check cost & protect margin',
    'Langkah 4/4 • Tinjau & pesan final (G2)':
        'Step 4/4 • Review & place final order (G2)',
    'Penjaga Margin': 'Margin Guard',
    'Simulasi & Log Agen': 'Simulation & Agent Log',
    'Reset Alur': 'Reset Flow',
    'Lanjut ke Pesan Final': 'Continue to Final Order',
    'Buat Pesanan Baru': 'Create New Order',
    'Tulis Pesananmu': 'Write Your Order',
    'Contoh: Besok 50 pecel lele, sebelum jam 06.00':
        'Example: Tomorrow 50 fried catfish meals, before 06:00',
    'Menu Tersimpan': 'Saved Menus',
    'Jinawi AI sedang bekerja...': 'Jinawi AI is working...',
    'Daftar Bahan Dibutuhkan': 'Required Ingredients',
    'Centang & sesuaikan jumlah bahan yang perlu dibeli':
        'Tick & adjust the quantities you need to buy',
    'Sudah ada': 'Already added',
    'Nama bahan (misal: Gula Pasir)': 'Ingredient name (e.g. Sugar)',
    'Jumlah (kg)': 'Quantity (kg)',
    'Membaca pesanan dengan Gemini, menghitung kebutuhan bahan dari resep & menyiapkan daftar toko...':
        'Reading the order with Gemini, calculating ingredient needs from recipes & preparing the store list...',
    'Agen sudah menghubungi': 'Agent has contacted',
    'Negosiasi Selesai • Harga Final': 'Negotiation Complete • Final Prices',
    'Status Agen Real-Time': 'Real-Time Agent Status',
    'Cek...': 'Check...',
    'Cek Balasan': 'Check Replies',
    'Toko yang Dihubungi': 'Contacted Stores',
    'Obrolan lengkap tersimpan di halaman Riwayat Chat':
        'Full conversation is saved in Chat History',
    'Menunggu penawaran harga...': 'Waiting for price quotes...',
    'Gerbang 1: Hubungi Toko': 'Gate 1: Contact Stores',
    'Pilih toko yang boleh ditanyai harga oleh agen':
        'Choose which stores the agent may ask for prices',
    'Telegram Live': 'Telegram Live',
    'Ketuk toko untuk memilih atau membatalkan:':
        'Tap a store to select or deselect:',
    'Agen hanya bertanya harga & stok (belum memesan). Pemesanan final baru dikirim di Langkah 4 setelah kamu setujui.':
        'The agent only asks for prices & stock (no ordering yet). The final order is only sent in Step 4 after you approve.',
    'Modal per Porsi': 'Cost per Portion',
    'Rincian': 'Details',
    'Bumbu & kemasan': 'Seasoning & packaging',
    'Solusi Hemat': 'Savings Options',
    'Opsi Tambahan': 'Extra Options',
    'Gerbang 2: Pesan Final': 'Gate 2: Final Order',
    'Periksa keranjang & total sebelum kirim pesanan final':
        'Review the basket & total before sending the final order',
    'Terkunci SHA-256': 'Locked with SHA-256',
    'tidak pernah bayar otomatis': 'never pays automatically',
    'Konfirmasi Toko Berbeda — Ditahan!': 'Store Confirmed Differently — On Hold!',
    'Terima Selisih': 'Accept Difference',
    'Terkonfirmasi & Tercatat (G2)': 'Confirmed & Recorded (G2)',
    'Pesanan Dibatalkan': 'Order Cancelled',
    'Setujui G2 & Pesan Final': 'Approve G2 & Place Final Order',
    'Tolak / Batalkan Pesanan': 'Reject / Cancel Order',
    'Daftar Belanja Siap Kirim': 'Shopping List Ready to Send',
    'Daftar belanja disalin': 'Shopping list copied',
    'Alat Lanjutan & Log Agen': 'Advanced Tools & Agent Log',
    'Skenario Uji (Demo)': 'Test Scenarios (Demo)',
    'Cek Balasan Chat Toko (AI)': 'Check Store Chat Reply (AI)',
    'Tempel balasan chat toko': 'Paste store chat reply',
    'Memeriksa...': 'Checking...',
    'Ekstrak sebagai Data Aman': 'Extract as Safe Data',
    'Log Kerja Agen': 'Agent Work Log',
    '1 toko vs pecah toko untuk 1 keranjang menu':
        '1 store vs split stores for one menu basket',
    'Pilih Menu': 'Choose Menu',
    'Pecah Toko Lebih Hemat': 'Splitting Stores Saves More',
    'Cukup Beli di 1 Toko': 'Buying from 1 Store Is Enough',
    'Sudah termasuk ongkir': 'Shipping included',
    'Stok Kurang': 'Low Stock',
    'Mengirim pertanyaan paket ke Telegram...':
        'Sending package inquiry to Telegram...',
    'Tutup rincian': 'Hide details',
    'Cek Margin & Setujui di Alur Agen': 'Check Margin & Approve in Agent Flow',
    'Paket Terbaik': 'Best Package',

    // ── Store chat ─────────────────────────────────────────────────────────
    'Harga dari toko sudah final. Kembali ke halaman utama untuk meninjau Margin dan mengambil keputusan.':
        'Prices from the store are final. Return to the main page to review Margin and decide.',
    'Tetap di Chat': 'Stay in Chat',
    'Kembali & Cek Margin': 'Back & Check Margin',
    'Riwayat Chat Toko': 'Store Chat History',
    'Harga final diterima • siap ke Margin':
        'Final price received • ready for Margin',
    'Telegram Live • Agen aktif memantau':
        'Telegram Live • Agent is actively monitoring',
    'Log percakapan agen dengan toko':
        'Log of the agent’s conversation with stores',
    'Cek Balasan Telegram': 'Check Telegram Replies',
    'Semua': 'All',
    'Belum ada percakapan dengan toko.':
        'No conversations with stores yet.',
    'Setujui Gerbang 1 agar agen mulai menanyakan stok & harga ke toko.':
        'Approve Gate 1 so the agent starts asking stores for stock & prices.',
    'Agen Jinawi': 'Jinawi Agent',
    'Kirim pesan tambahan ke Telegram...':
        'Send an additional message to Telegram...',
    'Pilih salah satu toko dulu untuk mengirim pesan...':
        'Choose a store first to send a message...',

    // ── Seed content & store data ──────────────────────────────────────────
    'Toko Berkah': 'Berkah Store',
    'Toko Murah': 'Budget Store',
    'Toko Maju Jaya': 'Maju Jaya Store',
    'Toko D': 'Store D',
    'Toko E': 'Store E',
    'Langganan, andal, antar 05.00, ongkir Rp0.':
        'Regular, reliable, delivers 05:00, free shipping.',
    'Harga rendah, ongkir kecil, antar 05.30.':
        'Low prices, small shipping fee, delivers 05:30.',
    'Harga paling murah tapi jauh & antar 09.00.':
        'Cheapest prices but far away & delivers 09:00.',
    'Stok sering kurang saat permintaan tinggi.':
        'Stock often runs low during high demand.',
    'Cepat tapi harga cenderung di atas pita.':
        'Fast but prices tend to run above the band.',
    'Nasi Kotak Ayam Goreng': 'Fried Chicken Rice Box',
    'Nasi Kotak Rendang': 'Rendang Rice Box',
    'Paket Geprek Hemat': 'Value Geprek Combo',
    'Ayam Utuh': 'Whole Chicken',
    'Ayam Potong': 'Cut Chicken',
    'Beras Medium': 'Medium Rice',
    'Cabai Rawit': 'Bird’s Eye Chili',
    'Daging / Ayam': 'Beef / Chicken',
    'Cabai Merah Rawit': 'Red Bird’s Eye Chili',
    'Cabai Keriting': 'Curly Red Chili',
    'Sawi Hijau Segar': 'Fresh Bok Choy',
    'Ayam Ras Potong': 'Cut Broiler Chicken',
    'Daging Sapi Lokal': 'Local Beef',
    'Telur Ayam Negeri': 'Local Chicken Eggs',
    'Beras Medium IR64': 'IR64 Medium Rice',
    'Minyak Goreng Pouch': 'Pouch Cooking Oil',
    'Bawang Merah Brebes': 'Brebes Shallots',
    'Kotak Makan Kraft': 'Kraft Food Box',
    'Stok Terbatas': 'Limited Stock',
    'API gagal / cache kosong': 'API failed / cache empty',
    'Fallback sintetis (Bapanas belum termuat)':
        'Synthetic fallback (Bapanas not loaded)',
    'Kemarin • 04.55': 'Yesterday • 04:55',
    '2 hari lalu • 05.12': '2 days ago • 05:12',
    '3 hari lalu • 06.05': '3 days ago • 06:05',
    '2m lalu': '2m ago',
    '35m lalu': '35m ago',
    'Baru saja': 'Just now',
    'Pilihan hemat agen • dipotong di dapur':
        'Agent savings choice • cut in kitchen',
    'Potong siap masak (diubah pemilik)':
        'Ready-to-cook cut (owner changed)',
    'Harga konfirmasi berbeda dari penawaran':
        'Confirmed price differs from quote',
    'Penawaran harga baru dari Toko Maju Jaya':
        'New price offer from Maju Jaya Store',
    'Telur ayam • Rp28.000/kg': 'Chicken eggs • Rp28,000/kg',
    'Peringatan kenaikan Cabai Merah':
        'Red Chili price increase alert',
    'Harga naik 18% hari ini — pertimbangkan opsi sambal campur.':
        'Prices rose 18% today — consider the mixed sambal option.',
    'Pesanan 150 nasi kotak terkonfirmasi':
        'Order for 150 rice boxes confirmed',
    'Total Rp827.500 • Terverifikasi cocok dengan hash keranjang.':
        'Total Rp827,500 • Verified against the basket hash.',
    '15 ekor': '15 whole',
    '10 ekor': '10 whole',
    '15 kg': '15 kg',
    '9 kg': '9 kg',
    '9,5 kg': '9.5 kg',
    '12 kg': '12 kg',
    '2 kg': '2 kg',
    '2,2 kg': '2.2 kg',
    '1x pengiriman • 1x chat WhatsApp':
        '1 delivery • 1 WhatsApp chat',

    // ── Additional UI & data labels ───────────────────────────────────────
    'Pak Joko': 'Pak Joko',
    'Harga': 'Price',
    'Hash SHA-256': 'SHA-256 Hash',
    'Hemat': 'Best Value',
    'Kosong': 'Out of Stock',
    'Lihat': 'View',
    'Praktis': 'Practical',
    'Skenario': 'Scenario',
    'Stabil': 'Stable',
    'Termurah': 'Cheapest',
    'Tersedia': 'Available',
    'Pemasok': 'Supplier',
    'Kemarin': 'Yesterday',
    'Total belanja': 'Total spend',
    'Gratis ongkir': 'Free shipping',
    'Pecah Toko': 'Split Stores',
    'Toko Berkah + Pak Joko': 'Berkah Store + Pak Joko',
    'Toko Berkah, Pak Joko': 'Berkah Store, Pak Joko',
    'Sambal campur 50:50': '50:50 mixed sambal',
    'Takaran ayam 80 g → 70 g': 'Chicken portion 80 g → 70 g',
    'Naikkan harga jual +Rp1.000': 'Raise selling price by +Rp1,000',
    'Rekomendasi': 'Recommendation',
    'Ringkasan': 'Summary',
    'Riwayat Chat': 'Chat History',
    'Bahasa Inggris': 'English',
    'Pratinjau': 'Preview',
    'Paket': 'Package',
    'Tetap': 'Fixed',
    'Tambah Bahan': 'Add Ingredient',
    'Lihat Riwayat Transaksi': 'View Transaction History',
    'Peringatan AI': 'AI Alert',
    'Konfirmasi pesanan': 'Order confirmation',
    'Informasi AI': 'AI Information',
    'Catatan': 'Notes',
    'Pemasok: Toko Maju Jaya': 'Supplier: Maju Jaya Store',

    // ── Controller messages, dialogs & notifications ──────────────────────
    'Pengaturan usaha tersimpan & kebijakan diperbarui.':
        'Business settings saved & policy updated.',
    'Nama toko dan nomor/Telegram Chat ID wajib diisi.':
        'Store name and Telegram Chat ID/phone number are required.',
    'Toko langganan pemilik': 'Owner’s subscribed store',
    'Minimal 1 toko langganan harus terdaftar.':
        'At least 1 subscribed store must be registered.',
    'Toko langganan dikembalikan ke 2 toko simulasi bawaan.':
        'Subscribed stores restored to the 2 default simulation stores.',
    'Reset ke 2 Toko Simulasi': 'Reset to 2 Simulation Stores',
    'Daftar toko langganan akan dikembalikan ke 2 toko simulasi (Grosir Raya & Toko Sembako Ratih). Perubahan nama, kontak, dan catatan toko akan hilang.':
        'Subscribed stores will be restored to the 2 simulation stores (Grosir Raya & Toko Sembako Ratih). Custom store names, contacts, and notes will be lost.',
    'Hapus Riwayat Chat': 'Clear Chat History',
    'Riwayat chat toko dikosongkan.': 'Store chat history cleared.',
    'Setujui G1 Dulu': 'Approve G1 First',
    'Menunggu Balasan Toko...': 'Waiting for Store Reply...',
    'Kunci Harga & ke Margin': 'Lock Prices & Go to Margin',
    'Setujui Toko & ke Margin': 'Approve Store & Go to Margin',
    'Perbandingan harga, ongkir & jam antar dari percakapan agen':
        'Comparison of price, shipping & delivery time from agent chats',
    'Menunggu': 'Waiting',
    'Direkomendasikan': 'Recommended',
    'Cadangan': 'Backup',
    'Menunggu balasan harga & jam antar dari toko...':
        'Waiting for price & delivery time reply from store...',
    'Total Estimasi Belanja': 'Estimated Total Spend',
    'Grosir Raya': 'Grosir Raya',
    'Toko Sembako Ratih': 'Toko Sembako Ratih',
    'Toko Sembako Ratih + Grosir Raya': 'Toko Sembako Ratih + Grosir Raya',
    'Grosir Raya + Toko Sembako Ratih': 'Grosir Raya + Toko Sembako Ratih',
    'Pesanan Khusus': 'Custom Order',
    'Pilih minimal 1 bahan yang mau dibeli.':
        'Select at least 1 ingredient to buy.',
    'Rujukan kosong — tidak menilai kewajaran':
        'No reference — fairness not assessed',
    'Pita harga rujukan fallback dimuat':
        'Fallback reference price bands loaded',
    'API rujukan gagal dan cache kosong. Penawaran tetap dibandingkan tanpa menebak pita.':
        'Reference API failed and cache is empty. Offers are still compared without guessing a band.',
    'Pilih toko yang boleh dihubungi agen sebelum mengirim pertanyaan harga.':
        'Choose which stores the agent may contact before sending price inquiries.',
    'Seluruh balasan diperlakukan sebagai data':
        'All replies are treated as data',
    'Tidak ditemukan instruksi tersembunyi pada teks balasan toko.':
        'No hidden instructions found in the store reply text.',
    'Tidak dapat menilai pita harga': 'Cannot assess the price band',
    'PERINGATAN: Melebihi plafon belanja harian!':
        'WARNING: Exceeds the daily spend cap!',
    'Rencana ulang: Toko Berkah hanya 8 kg ayam, sisa diambil dari Pak Joko.':
        'Re-plan: Berkah Store only has 8 kg of chicken, the rest comes from Pak Joko.',
    'Di bawah plafon belanja harian.': 'Within the daily spend cap.',
    'Menunggu Setujui G2 pemilik': 'Waiting for owner’s G2 approval',
    'Termasuk perubahan resep (L2). Tidak ada pesanan final terkirim sebelum Anda menekan Setujui G2.':
        'Includes recipe changes (L2). No final order is sent until you press Approve G2.',
    'Persetujuan terikat pada hash keranjang ini. Mengubah keranjang membatalkan persetujuan lama.':
        'Approval is bound to this basket hash. Changing the basket cancels the previous approval.',
    'Skenario E aktif: instruksi berbahaya pada balasan toko diblokir!':
        'Scenario E active: harmful instructions in store replies are blocked!',
    'Skenario B aktif: keranjang dipecah otomatis karena stok terbatas.':
        'Scenario B active: the basket is split automatically due to limited stock.',
    'Skenario D aktif: rujukan harga kosong — kewajaran tidak ditebak.':
        'Scenario D active: no reference price — fairness is not guessed.',
    'Minimal pilih 1 toko untuk dihubungi agen.':
        'Select at least 1 store for the agent to contact.',
    'Pilihan toko berubah — konfirmasi Gerbang 1 lagi.':
        'Store selection changed — confirm Gate 1 again.',
    'Tidak ada toko terpilih yang terdaftar di Toko Langganan.':
        'No selected store is registered in Subscribed Stores.',
    'Mencoba mengirim pertanyaan lewat Telegram Bot API...':
        'Trying to send inquiries via Telegram Bot API...',
    'Mode tautan WhatsApp (wa.me) masih roadmap — memakai simulasi otomatis.':
        'WhatsApp link mode (wa.me) is still on the roadmap — using automatic simulation.',
    'Ayam utuh (ekor) dipilih — lebih hemat!':
        'Whole chicken selected — better value!',
    'Ayam potong (kg) dipilih — lebih praktis siap masak.':
        'Cut chicken (kg) selected — more practical and ready to cook.',
    'Belum ada rencana belanja aktif.': 'No active shopping plan yet.',
    'Pesanan ini sudah dikirim sebelumnya (idempotensi aktif).':
        'This order was already sent before (idempotency active).',
    'Idempotensi aktif: pesanan ganda dicegah':
        'Idempotency active: duplicate orders prevented',
    'Pesanan DITAHAN • konfirmasi toko berbeda':
        'Order ON HOLD • store confirmed a different price',
    'Konfirmasi tidak cocok! Pesanan ditahan menunggu keputusan Anda.':
        'Confirmation mismatch! Order is on hold pending your decision.',
    'Konfirmasi toko berbeda — pesanan ditahan menunggu keputusan pemilik.':
        'Store confirmed a different price — order is on hold pending the owner’s decision.',
    'Pesanan final terkonfirmasi & tercatat':
        'Final order confirmed & recorded',
    'Daftar belanja checklist siap dibagikan':
        'Shopping checklist ready to share',
    'Pembelian bahan terkonfirmasi (G2)':
        'Ingredient purchase confirmed (G2)',
    'Gerbang 2 disetujui! Pesanan final tercatat & siap dibagikan.':
        'Gate 2 approved! Final order recorded & ready to share.',
    'Pesanan terkonfirmasi & tercatat.': 'Order confirmed & recorded.',
    'Balasan Telegram dari chat asing ditolak':
        'Telegram reply from unknown chat rejected',
    'Token Telegram belum diatur.': 'Telegram token is not configured yet.',
    'Belum ada balasan baru di Telegram.':
        'No new Telegram replies yet.',
    'Toko Telegram (Live)': 'Telegram Store (Live)',
    'Pesan terkirim ke Telegram!': 'Message sent to Telegram!',
    'Penawaran real-time dari Telegram.':
        'Real-time offer from Telegram.',
    'Balasan Telegram mencurigakan diblokir!':
        'Suspicious Telegram reply blocked!',
    'Instruksi manipulatif ditolak oleh guard deterministik.':
        'Manipulative instructions rejected by the deterministic guard.',
    'Keamanan aktif: balasan berbahaya dari Telegram diblokir.':
        'Security active: harmful Telegram replies are blocked.',
    'Keamanan aktif: balasan manipulatif di Telegram diblokir!':
        'Security active: manipulative Telegram replies are blocked!',
    'Parser Deterministik': 'Deterministic Parser',
    'Balasan Telegram ditandai berbahaya oleh AI':
        'Telegram reply flagged as harmful by AI',
    'Teks diperlakukan sebagai data pasif dan tidak mengubah keranjang.':
        'Text is treated as passive data and does not modify the basket.',
    'Telegram Live (Deterministik)': 'Telegram Live (Deterministic)',
    'Harga sudah fix dari toko! Silakan lanjut ke Margin.':
        'Store confirmed a final price! Please continue to Margin.',
    'Negosiasi selesai! Silakan lanjut ke Margin.':
        'Negotiation complete! Please continue to Margin.',
    'Bahan habis dialihkan ke toko lain':
        'Out-of-stock item redirected to another store',
    'Pesanan ditolak/dibatalkan pemilik':
        'Order rejected/cancelled by the owner',
    'Tidak ada pesanan final yang dikirim ke toko.':
        'No final order was sent to the stores.',
    'Pesanan ditolak & dibatalkan dengan aman.':
        'Order rejected & safely cancelled.',
    'Data lokal dikembalikan ke kondisi awal.':
        'Local data restored to its initial state.',
    'Alur agen direset ke kondisi awal.':
        'Agent flow reset to its initial state.',
    'Pemilik menerima selisih harga':
        'Owner accepted the price difference',
    'Daftar belanja diperbarui': 'Shopping list updated',
    'Pesanan dibatalkan oleh pemilik': 'Order cancelled by the owner',
    'Pesanan dibatalkan dengan aman.': 'Order safely cancelled.',
    'Ketik nama menu terlebih dahulu, misal "Nasi Goreng".':
        'Type a menu name first, e.g. "Fried Rice".',
    'Draf AI gagal — siap diisi manual': 'AI draft failed — ready for manual entry',
    'Perkiraan awal AI — sesuaikan takaran dengan racikan Anda sebelum disimpan.':
        'Initial AI estimate — adjust the quantities to your recipe before saving.',
    'Isi takaran per 1 porsi dalam gram.':
        'Enter the quantity per 1 portion in grams.',
    'Perubahan resep memerlukan konfirmasi Simpan (L2).':
        'Recipe changes require Save confirmation (L2).',
    'Minimal harus ada 1 menu tersimpan.':
        'There must be at least 1 saved menu.',
    'Gagal memuat harga publik. Periksa koneksi internet.':
        'Failed to load public prices. Check your internet connection.',
    'Manual': 'Manual',
    'Chat': 'Chat',
    'Tercepat': 'Fastest',
    'Buat Menu': 'Create Menu',
    'Buat Menu Baru': 'Create New Menu',
    'Ekstrak dari Teks (AI)': 'Extract from Text (AI)',
    'Input Manual': 'Manual Input',
    'biaya tetap / porsi': 'fixed cost / portion',
    'Kecamatan': 'District',
    'Kota / Kabupaten': 'City / Regency',
    'Alamat Lengkap Pengiriman': 'Full Delivery Address',
    'Alamat Pengiriman': 'Delivery Address',
    'Alamat belum diisi': 'Address not set',
    'Jl. Dipatiukur No. 48 (patokan warung)':
        'Jl. Dipatiukur No. 48 (shop landmark)',
    'Pilih toko yang akan dihubungi agen untuk menanyakan harga dan stok bahan:':
        'Choose stores the agent will contact to ask for ingredient prices and stock:',
    'Contoh: 50 porsi pecel lele, kirim jam 09.00':
        'Example: 50 portions fried catfish, deliver at 09:00',
    'Fleksibel (sesuai jadwal toko)': 'Flexible (per store schedule)',
    'Jadwal fleksibel': 'Flexible schedule',
    'Atur Jam Pengiriman': 'Set Delivery Time',
    'Pilih jam pengiriman yang sesuai kebutuhan usahamu, atau biarkan fleksibel mengikuti jadwal toko.':
        'Choose a delivery time that fits your business, or keep it flexible according to the store schedule.',
    'Pilih Jam Sendiri': 'Pick Custom Time',
    'Jam Buka Usaha': 'Business Opening Hour',
    'Atur plafon belanja, jam buka & batas aman margin':
        'Set spend cap, opening hour & margin safety limit',
    'Agen menyesuaikan estimasi jam kirim dengan jam buka usahamu.':
        'The agent aligns estimated delivery times with your opening hour.',
    'Atur': 'Set',
    'Setujui': 'Approve',
    'Setujui Solusi': 'Approve Solution',
    'Total Penawaran': 'Offer Total',
    'Pantau margin & bahan usahamu ›': 'Track your margin & ingredients ›',
    'Jaga margin,\nbisnis lebih mudah': 'Guard margins,\nrun business easier',
    'Harga pasar sedang naik, bandingkan penawaran toko sebelum beli.':
        'Market price is rising, compare store offers before buying.',
    'Harga pasar turun dari kemarin, waktu bagus untuk stok bahan.':
        'Market price dropped from yesterday, great time to restock.',
    'Harga naik hari ini, agen siap bantu cari toko termurah.':
        'Price rose today, agent can help find the cheapest store.',
    'Harga sedang turun dari kemarin, cocok untuk tambah stok.':
        'Price dropped from yesterday, ideal for restocking.',
    'Data harga pangan didukung secara real-time oleh':
        'Food price data is powered in real time by',
    'Badan Pangan Nasional (Bapanas) & Gemini AI':
        'National Food Agency (Bapanas) & Gemini AI',
    'Jinawi • Penjaga Margin UMKM • Tidak pernah bayar otomatis':
        'Jinawi • SME Margin Guard • Never auto-pays',
    'Masih pakai harga default — atur agar margin akurat':
        'Still using default price — set for accurate margin',
    'Atur Harga Jual Menu': 'Set Menu Selling Price',
    'Simpan Harga Jual': 'Save Selling Price',
    'Jam Pengiriman': 'Delivery Time',
    'Harga Jual': 'Selling Price',
    'Terjadwal': 'Scheduled',
    'Per Porsi': 'Per Portion',
    'Wajib diisi': 'Required',
    'Belum diatur': 'Not set yet',
    'Ubah Jadwal': 'Change Time',
    'Atur Jadwal': 'Set Time',
    'Ubah Harga': 'Change Price',
    'Atur Harga': 'Set Price',
    'Jadwal kirim fleksibel sesuai toko.':
        'Flexible delivery per store schedule.',
    'Pilih jam kirim atau fleksibel sebelum lanjut.':
        'Choose delivery time or flexible before continuing.',
    'Harga ini digunakan untuk hitung margin.':
        'This price is used to calculate margin.',
    'Wajib diisi untuk menu baru agar margin akurat.':
        'Required for new menus for accurate margin.',
    'Atur jam pengiriman dan harga jual menu dulu sebelum lanjut.':
        'Set delivery time and menu selling price first before continuing.',
    'Atur jam pengiriman dulu sebelum lanjut.':
        'Set delivery time first before continuing.',
    'Atur harga jual menu baru ini dulu sebelum lanjut.':
        'Set selling price for this new menu first before continuing.',
    'Simpan Alamat': 'Save Address',
    'Alamat pengiriman diperbarui.': 'Delivery address updated.',
    'Edit Profil Pemilik': 'Edit Owner Profile',
    '• Alur 2 gerbang: Gerbang 1 (L1) sebelum menghubungi toko & Gerbang 2 (L2) sebelum pesan final.\n'
            '• Saat Gerbang 1, agen hanya bertanya harga/stok (belum memesan).\n'
            '• Agen tidak pernah membayar pesanan otomatis.\n'
            '• Persetujuan G2 terikat hash SHA-256 isi keranjang.\n'
            '• confirm_order bersifat idempoten (anti pesanan ganda).\n'
            '• Balasan toko diperlakukan sebagai DATA pasif (anti prompt injection).':
        '• Two-gate flow: Gate 1 (L1) before contacting stores & Gate 2 (L2) before final orders.\n'
            '• At Gate 1, the agent only asks for prices/stock (no ordering yet).\n'
            '• The agent never pays for orders automatically.\n'
            '• G2 approval is bound to the SHA-256 hash of the basket.\n'
            '• confirm_order is idempotent (prevents duplicate orders).\n'
            '• Store replies are treated as passive DATA (anti prompt injection).',
    'Buka halaman Pantau Margin untuk mencoba Panel Skenario:\n'
            'A: Alur normal ujung ke ujung\n'
            'B: Stok kurang & pemecahan keranjang\n'
            'C: Konfirmasi toko berbeda (ditahan)\n'
            'D: Rujukan harga kosong\n'
            'E: Balasan berbahaya (diblokir)':
        'Open the Margin Monitor page to try the Scenario Panel:\n'
            'A: End-to-end normal flow\n'
            'B: Low stock & basket splitting\n'
            'C: Store confirms a different price (on hold)\n'
            'D: Empty reference price\n'
            'E: Malicious reply (blocked)',
    'parse_order': 'parse_order',
    'expand_to_ingredients': 'expand_to_ingredients',
    'fetch_reference_prices': 'fetch_reference_prices',
    'request_quotes': 'request_quotes',
    'recommend_stores (G1)': 'recommend_stores (G1)',
    'parse_quote_reply': 'parse_quote_reply',
    'compute_landed_cost + check_price_band':
        'compute_landed_cost + check_price_band',
    'negotiate_counter': 'negotiate_counter',
    'build_basket': 'build_basket',
    'compute_portion_cost': 'compute_portion_cost',
    'approval_gate (G2)': 'approval_gate (G2)',
  };

  static final List<_PatternRule> _patterns = [
    _PatternRule(
      RegExp(r'^Edit (Toko .+)$'),
      (m) => 'Edit ${_translateStores(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Batas Rasio Modal: (\d+)%$'),
      (m) => 'Cost Ratio Limit: ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Sebelum (\d{2})\.(\d{2})$'),
      (m) => 'Before ${m[1]}:${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(\+?\d[\d\s-]*) • (.+)$'),
      (m) => '${m[1]} • ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^([A-E])\. (.+)$'),
      (m) => '${m[1]}. ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^(L[012] • [^•]+) • (\d{2}:\d{2})$'),
      (m) => '${_translateSub(m[1]!)} • ${m[2]}',
    ),
    _PatternRule(
      RegExp(
        r'^Ongkir, jam antar \(batas (\d{2})\.(\d{2})\), dan keandalan toko dihitung secara deterministik\.$',
      ),
      (m) =>
          'Shipping, delivery time (deadline ${m[1]}:${m[2]}), and store reliability are calculated deterministically.',
    ),
    _PatternRule(
      RegExp(
        r'^Sumber live: Panel Harga Bapanas • Fallback sintetis untuk bahan tanpa data live\. (.+)$',
      ),
      (m) =>
          'Live source: Bapanas Price Panel • Synthetic fallback for ingredients without live data. ${_translateBandList(m[1]!)}',
    ),
    _PatternRule(
      RegExp(
        r'^Bapanas belum termuat — memakai fallback sintetis\. (.+)$',
      ),
      (m) =>
          'Bapanas not loaded yet — using synthetic fallback. ${_translateBandList(m[1]!)}',
    ),
    _PatternRule(
      RegExp(
        r'^.+? \d[\d.,]* kg(?: • .+? \d[\d.,]* kg)+$',
      ),
      (m) => _translateIngredientList(m[0]!),
    ),
    _PatternRule(
      RegExp(
        r'^(?:Toko Berkah|Toko Murah|Toko Maju Jaya|Toko D|Toko E|Pak Joko)'
        r'(?:\s*[+,]\s*(?:Toko Berkah|Toko Murah|Toko Maju Jaya|Toko D|Toko E|Pak Joko))*$',
      ),
      (m) => _translateStores(m[0]!),
    ),
    _PatternRule(
      RegExp(r'^Paket Terbaik \((.*)\)$'),
      (m) => 'Best Package (${_translateStores(m[1]!)})',
    ),
    _PatternRule(
      RegExp(r'^Pilihan terbaik: (.+) — sudah termasuk ongkir & tiba (.+)\.$'),
      (m) =>
          'Best choice: ${_translateSub(m[1]!)} — shipping included & arrives ${m[2]}.',
    ),
    _PatternRule(
      RegExp(r'^Bahan: (.+)$'),
      (m) => 'Ingredients: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Peringatan AI • (.+)$'),
      (m) => 'AI Alert • ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Konfirmasi pesanan • (.+)$'),
      (m) => 'Order confirmation • ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Informasi AI • (.+)$'),
      (m) => 'AI Information • ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^(Rp.+)  •  (.+)$'),
      (m) => '${m[1]}  •  ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^Mode: (.+)$'),
      (m) => 'Mode: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Konfirmasi (\d+) Bahan & ke Toko$'),
      (m) => 'Confirm ${m[1]} Ingredients & Go to Stores',
    ),
    _PatternRule(
      RegExp(r'^Agen sudah menghubungi (\d+) toko\.$'),
      (m) => 'Agent has contacted ${m[1]} stores.',
    ),
    _PatternRule(
      RegExp(r'^Agen Sedang Negosiasi \(Putaran (\d+)\)$'),
      (m) => 'Agent Is Negotiating (Round ${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Toko yang Dihubungi \((\d+)\)$'),
      (m) => 'Contacted Stores (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Chat \((\d+)\)$'),
      (m) => 'Chat (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Setujui & Hubungi (\d+) Toko \(G1\)$'),
      (m) => 'Approve & Contact ${m[1]} Stores (G1)',
    ),
    _PatternRule(
      RegExp(r'^Log Kerja Agen \((\d+) langkah\)$'),
      (m) => 'Agent Work Log (${m[1]} steps)',
    ),
    _PatternRule(
      RegExp(r'^(\d+) dipilih$'),
      (m) => '${m[1]} selected',
    ),
    _PatternRule(
      RegExp(r'^([\d.,]+%) • (Lewat|Aman)$'),
      (m) => '${m[1]} • ${m[2] == 'Lewat' ? 'Over' : 'Safe'}',
    ),
    _PatternRule(
      RegExp(r'^Jual (.+) • Batas (.+)$'),
      (m) => 'Sell ${m[1]} • Limit ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Aman di bawah (\d+)%$'),
      (m) => 'Safe under ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Lebih (.+)/porsi$'),
      (m) => 'Over by ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Hemat (.+)/porsi$'),
      (m) => 'Save ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Jual jadi (.+)/porsi$'),
      (m) => 'Sell at ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan • sebelum (.+) • ketuk rincian$'),
      (m) => '${m[1]} ingredients • before ${m[2]} • tap for details',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan dihitung dari resep$'),
      (m) => '${m[1]} ingredients calculated from the recipe',
    ),
    _PatternRule(
      RegExp(r'^(\d+) penawaran diterima \(non-binding inquiry — belum memesan\)\.$'),
      (m) => '${m[1]} offers received (non-binding inquiry — not ordered yet).',
    ),
    _PatternRule(
      RegExp(r'^Menghubungi (\d+) toko \((.+)\)$'),
      (m) => 'Contacting ${m[1]} stores (${m[2]})',
    ),
    _PatternRule(
      RegExp(r'^Rekomendasi (\d+) toko menunggu Gerbang 1$'),
      (m) => 'Recommendation for ${m[1]} stores awaits Gate 1',
    ),
    _PatternRule(
      RegExp(r'^(\d+) balasan mencurigakan diblokir$'),
      (m) => '${m[1]} suspicious replies blocked',
    ),
    _PatternRule(
      RegExp(r'^(\d+) penawaran di atas pita$'),
      (m) => '${m[1]} offers above the band',
    ),
    _PatternRule(
      RegExp(r'^Modal (.+)/porsi \((.+)\)$'),
      (m) => 'Cost ${m[1]}/portion (${m[2]})',
    ),
    _PatternRule(
      RegExp(r'^Modal (.+)/porsi melewati batas\. Buka Penjaga Margin untuk opsi hemat!$'),
      (m) =>
          'Cost ${m[1]}/portion exceeds the limit. Open Margin Guard for savings options!',
    ),
    _PatternRule(
      RegExp(r'^Margin bersih saat ini (\d+)% dari (\d+) transaksi tercatat\. Ketuk untuk analisis AI Gemini\.$'),
      (m) =>
          'Current net margin is ${m[1]}% from ${m[2]} recorded transactions. Tap for Gemini AI analysis.',
    ),
    _PatternRule(
      RegExp(r'^Menunggu Setujui G2 pemilik • Hash (.+)$'),
      (m) => 'Waiting for owner’s G2 approval • Hash ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Toko "(.+)" atau kontak (.+) sudah terdaftar\.$'),
      (m) => 'Store "${m[1]}" or contact ${m[2]} is already registered.',
    ),
    _PatternRule(
      RegExp(r'^Toko "(.+)" ditambahkan ke Toko Langganan & Gerbang 1\.$'),
      (m) => 'Store "${m[1]}" added to Subscribed Stores & Gate 1.',
    ),
    _PatternRule(
      RegExp(r'^Toko "(.+)" dihapus dari Toko Langganan\.$'),
      (m) => 'Store "${m[1]}" removed from Subscribed Stores.',
    ),
    _PatternRule(
      RegExp(r'^Toko "(.+)" diperbarui\.$'),
      (m) => 'Store "${m[1]}" updated.',
    ),
    _PatternRule(
      RegExp(r'^Resep tersimpan "(.+)" \((\d+) porsi\) dimuat otomatis\.$'),
      (m) =>
          'Saved recipe "${_translateSub(m[1]!)}" (${m[2]} portions) loaded automatically.',
    ),
    _PatternRule(
      RegExp(r'^Ditambahkan ke halaman Menu & Resep \((\d+) bahan\)\.$'),
      (m) => 'Added to the Menu & Recipes page (${m[1]} ingredients).',
    ),
    _PatternRule(
      RegExp(r'^Menu "(.+)" otomatis ditambahkan ke daftar Menu!$'),
      (m) => 'Menu "${_translateSub(m[1]!)}" was automatically added to the Menu list!',
    ),
    _PatternRule(
      RegExp(r'^Menu "(.+)" otomatis disimpan$'),
      (m) => 'Menu "${_translateSub(m[1]!)}" saved automatically',
    ),
    _PatternRule(
      RegExp(r'^Menu "(.+)" disusun & disimpan otomatis oleh Gemini \((.+)\)\.$'),
      (m) =>
          'Menu "${_translateSub(m[1]!)}" was drafted & saved automatically by Gemini (${m[2]}).',
    ),
    _PatternRule(
      RegExp(r'^Bahan Utama (.+)$'),
      (m) => 'Main Ingredient ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Gagal memuat resep AI \((.+)\)\. Silakan tambah bahan manual\.$'),
      (m) => 'Failed to load AI recipe (${m[1]}). Please add ingredients manually.',
    ),
    _PatternRule(
      RegExp(r'^AI gagal menyusun resep \((.+)\)\. Coba tekan lagi\.$'),
      (m) => 'AI failed to compose the recipe (${m[1]}). Try again.',
    ),
    _PatternRule(
      RegExp(r'^Batas antar (.+) dari teks: "(.+)"\.$'),
      (m) => 'Delivery deadline ${m[1]} from text: "${m[2]}".',
    ),
    _PatternRule(
      RegExp(r'^Pita harga rujukan live dimuat \((\d+) live • (\d+) fallback\)$'),
      (m) => 'Live reference price bands loaded (${m[1]} live • ${m[2]} fallback)',
    ),
    _PatternRule(
      RegExp(r'^(.+) • (.+) • Ongkir (.+)$'),
      (m) => '${_translateStores(m[1]!)} • ${m[2]} • Shipping ${m[3]}',
    ),
    _PatternRule(
      RegExp(r'^(.+) mengonfirmasi (.+) (Rp.+)/kg \(sebelumnya (Rp.+)/kg\)\. Selisih (Rp.+)\.$'),
      (m) =>
          '${_translateStores(m[1]!)} confirmed ${m[2]} ${m[3]}/kg (previously ${m[4]}/kg). Difference ${m[5]}.',
    ),
    _PatternRule(
      RegExp(r'^Balasan dari (.+) diproses \((\d+) harga, (\d+) kosong\)\.$'),
      (m) =>
          'Reply from ${_translateStores(m[1]!)} processed (${m[2]} prices, ${m[3]} out of stock).',
    ),
    _PatternRule(
      RegExp(r'^Balasan baru dari (.+) diterima\.$'),
      (m) => 'New reply from ${_translateStores(m[1]!)} received.',
    ),
    _PatternRule(
      RegExp(r'^Balasan teks diterima dari (.+)$'),
      (m) => 'Text reply received from ${_translateStores(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Harga real-time diperbarui dari (.+)$'),
      (m) => 'Real-time prices updated from ${_translateStores(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Harga sudah final dari (.+) \(tidak bisa kurang\)\. Silakan cek Margin untuk mengambil keputusan\.$'),
      (m) =>
          'Final prices from ${_translateStores(m[1]!)} (cannot go lower). Please check Margin to decide.',
    ),
    _PatternRule(
      RegExp(r'^Harga dari (.+) sudah final\. Menunggu balasan toko lain\.\.\.$'),
      (m) =>
          'Prices from ${_translateStores(m[1]!)} are final. Waiting for other store replies...',
    ),
    _PatternRule(
      RegExp(r'^Harga dari (.+) sudah fix\. Menunggu toko lain\.\.\.$'),
      (m) => 'Price from ${_translateStores(m[1]!)} is fixed. Waiting for other stores...',
    ),
    _PatternRule(
      RegExp(r'^Semua harga sudah final dari (.+)\. Silakan lanjut ke Margin untuk mengambil keputusan\.$'),
      (m) =>
          'All prices from ${_translateStores(m[1]!)} are final. Please continue to Margin to decide.',
    ),
    _PatternRule(
      RegExp(r'^Agen menawar ke (.+) \(Putaran (\d+)\)$'),
      (m) => 'Agent countering ${_translateStores(m[1]!)} (Round ${m[2]})',
    ),
    _PatternRule(
      RegExp(r'^Agen menawar (.+) putaran (\d+) \((\d+) bahan\)$'),
      (m) =>
          'Agent countering ${_translateStores(m[1]!)} round ${m[2]} (${m[3]} ingredients)',
    ),
    _PatternRule(
      RegExp(r'^Agen menawar (.+) putaran (\d+)$'),
      (m) => 'Agent countering ${_translateStores(m[1]!)} round ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Agen mengirim penawaran balik putaran (\d+)!$'),
      (m) => 'Agent sent a counter-offer in round ${m[1]}!',
    ),
    _PatternRule(
      RegExp(r'^Ajukan (.+)/kg • (.+)$'),
      (m) => 'Counter ${m[1]}/kg • ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^Tawar putaran (\d+)/(\d+) ke (.+)$'),
      (m) => 'Bargaining round ${m[1]}/${m[2]} with ${_translateStores(m[3]!)}',
    ),
    _PatternRule(
      RegExp(r'^Keranjang dipecah ke (.+) toko • (.+)$'),
      (m) => 'Basket split across ${m[1]} stores • ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Melewati batas (\d+)%\. Menyiapkan 3 opsi penyelamatan margin\.$'),
      (m) => 'Exceeds the ${m[1]}% limit. Preparing 3 margin rescue options.',
    ),
    _PatternRule(
      RegExp(r'^Aman di dalam batas rasio modal (\d+)%\.$'),
      (m) => 'Within the ${m[1]}% cost ratio limit.',
    ),
    _PatternRule(
      RegExp(r'^Chat ID Telegram (.+) tidak valid$'),
      (m) => 'Telegram Chat ID for ${_translateStores(m[1]!)} is invalid',
    ),
    _PatternRule(
      RegExp(r'^Kontak "(.+)" bukan Chat ID Telegram numerik — memakai simulasi\.$'),
      (m) =>
          'Contact "${m[1]}" is not a numeric Telegram Chat ID — using simulation.',
    ),
    _PatternRule(
      RegExp(r'^Telegram fallback ke simulasi \((.+)\)$'),
      (m) => 'Telegram fallback to simulation (${_translateStores(m[1]!)})',
    ),
    _PatternRule(
      RegExp(r'^Pertanyaan dikirim real-time ke (\d+) toko via Telegram$'),
      (m) => 'Inquiries sent in real time to ${m[1]} stores via Telegram',
    ),
    _PatternRule(
      RegExp(r'^Chat: (.+)\. Menunggu balasan asli toko\. Semua balasan dipindai dari prompt-injection & whitelist Toko Langganan\.$'),
      (m) =>
          'Chat: ${m[1]}. Waiting for real store replies. All replies are scanned for prompt injection & Subscribed Store whitelist.',
    ),
    _PatternRule(
      RegExp(r'^(.+) (\d+) toko lain memakai simulasi\.$'),
      (m) => '${m[1]} ${m[2]} other stores use simulation.',
    ),
    _PatternRule(
      RegExp(r'^Terkirim ke Telegram \((\d+) toko\)! Balas di chat bot untuk update harga real-time\.$'),
      (m) =>
          'Sent to Telegram (${m[1]} stores)! Reply in the bot chat for real-time price updates.',
    ),
    _PatternRule(
      RegExp(r'^Gerbang 1 disetujui • hubungi (\d+) toko \((.+)\)$'),
      (m) => 'Gate 1 approved • contacting ${m[1]} stores (${m[2]})',
    ),
    _PatternRule(
      RegExp(r'^Gerbang 1 disetujui! (\d+) toko dihubungi \(belum memesan\)\.$'),
      (m) => 'Gate 1 approved! ${m[1]} stores contacted (no order placed yet).',
    ),
    _PatternRule(
      RegExp(r'^Format bahan: (.+)$'),
      (m) => 'Ingredient format: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^(.+) Total, margin, dan hash keranjang dihitung ulang otomatis\.$'),
      (m) =>
          '${_translateSub(m[1]!)} Total, margin, and basket hash are recalculated automatically.',
    ),
    _PatternRule(
      RegExp(r'^(.+) Hash keranjang diperbarui\.$'),
      (m) => '${_translateSub(m[1]!)} Basket hash updated.',
    ),
    _PatternRule(
      RegExp(r'^Key (.+) sudah pernah dieksekusi\.$'),
      (m) => 'Key ${m[1]} has already been executed.',
    ),
    _PatternRule(
      RegExp(r'^Disusun(?: ulang)? 100% deterministik dari keranjang terkonfirmasi #(.+)\.$'),
      (m) => 'Composed 100% deterministically from confirmed basket #${m[1]}.',
    ),
    _PatternRule(
      RegExp(r'^Disusun ulang dari keranjang terkonfirmasi #(.+)\.$'),
      (m) => 'Recomposed from confirmed basket #${m[1]}.',
    ),
    _PatternRule(
      RegExp(r'^Chat (.+) \((.+)\) tidak terdaftar di Kelola Toko Langganan\.$'),
      (m) => 'Chat ${m[1]} (${m[2]}) is not registered in Manage Subscribed Stores.',
    ),
    _PatternRule(
      RegExp(r'^Balasan Telegram dari chat (.+) ditolak: tidak ada di Toko Langganan\.$'),
      (m) => 'Telegram reply from chat ${m[1]} rejected: not in Subscribed Stores.',
    ),
    _PatternRule(
      RegExp(r'^Chat ID Telegram untuk (.+) tidak valid/tidak terdaftar\.$'),
      (m) => 'Telegram Chat ID for ${_translateStores(m[1]!)} is invalid/not registered.',
    ),
    _PatternRule(
      RegExp(r'^Pesan terkirim ke Telegram \(chat (.+)\)\. Menunggu balasan\.\.\.$'),
      (m) => 'Message sent to Telegram (chat ${m[1]}). Waiting for a reply...',
    ),
    _PatternRule(
      RegExp(r'^Telegram Live \((.+)\)$'),
      (m) => 'Telegram Live (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Selisih (Rp.+) disetujui manual oleh pemilik\. Pesanan dilanjutkan\.$'),
      (m) => 'Difference ${m[1]} accepted manually by the owner. Order continues.',
    ),
    _PatternRule(
      RegExp(r'^Karena konfirmasi (.+) tidak cocok\.$'),
      (m) => 'Because the confirmation from ${_translateStores(m[1]!)} did not match.',
    ),
    _PatternRule(
      RegExp(r'^Draf resep "(.+)" disusun Gemini$'),
      (m) => 'Recipe draft "${_translateSub(m[1]!)}" composed by Gemini',
    ),
    _PatternRule(
      RegExp(r'^Model (.+) • (\d+) bahan perkiraan awal — menunggu koreksi pemilik sebelum disimpan\.$'),
      (m) =>
          'Model ${m[1]} • ${m[2]} initial estimated ingredients — awaiting owner review before saving.',
    ),
    _PatternRule(
      RegExp(r'^AI belum tersedia \((.+)\)\. Anda bisa mengedit templat manual di bawah\.$'),
      (m) =>
          'AI is not available yet (${m[1]}). You can edit the manual template below.',
    ),
    _PatternRule(
      RegExp(r'^Resep "(.+)" disimpan pemilik$'),
      (m) => 'Recipe "${_translateSub(m[1]!)}" saved by the owner',
    ),
    _PatternRule(
      RegExp(r'^Menu "(.+)" tersimpan & siap dipesan!$'),
      (m) => 'Menu "${_translateSub(m[1]!)}" saved & ready to order!',
    ),
    _PatternRule(
      RegExp(r'^Menu "(.+)" dihapus\.$'),
      (m) => 'Menu "${_translateSub(m[1]!)}" deleted.',
    ),
    _PatternRule(
      RegExp(r'^Resep "(.+)" \((\d+) porsi\) siap ditinjau bahannya\.$'),
      (m) =>
          'Recipe "${_translateSub(m[1]!)}" (${m[2]} portions) is ready for ingredient review.',
    ),
    _PatternRule(
      RegExp(r'^Harga pangan publik \(Bapanas\) diperbarui \((\d+) komoditas\)!$'),
      (m) => 'Public food prices (Bapanas) updated (${m[1]} commodities)!',
    ),
    _PatternRule(
      RegExp(r'^Cari Harga & Hitung Margin \((.+)\)$'),
      (m) => 'Find Prices & Calculate Margin (${m[1]!.replaceAll('Porsi', 'portions')})',
    ),
    _PatternRule(
      RegExp(r'^(.+) \((\d+) bahan\)$'),
      (m) => '${_translateSub(m[1]!)} (${m[2]} ingredients)',
    ),
    _PatternRule(
      RegExp(r'^Dibanding beli semua di (.+?) \((.+?)\)\. Setara ±(.+)/bulan\.$'),
      (m) =>
          'Compared with buying everything at ${_translateSub(m[1]!)} (${m[2]}). Saves ±${m[3]}/month.',
    ),
    _PatternRule(
      RegExp(r'^Hemat (Rp.+)$'),
      (m) => 'Save ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^\+?(Rp[\d.,]+) dari termurah$'),
      (m) => '+${m[1]} from cheapest',
    ),
    _PatternRule(
      RegExp(r'^([\d.:–-]+) • (\d+) toko$'),
      (m) => '${m[1]} • ${m[2]} stores',
    ),
    _PatternRule(
      RegExp(r'^(\d+) Toko: (.+)$'),
      (m) => '${m[1]} Store: ${_translateStores(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^Pecah (\d+) Toko$'),
      (m) => 'Split ${m[1]} Stores',
    ),
    _PatternRule(
      RegExp(r'^(.+) • (\d+) toko$'),
      (m) => '${_translateStores(m[1]!)} • ${m[2]} stores',
    ),
    _PatternRule(
      RegExp(r'^(\d+) jenis bahan$'),
      (m) => '${m[1]} ingredient types',
    ),
    _PatternRule(
      RegExp(r'^([\d.,]+) g / porsi$'),
      (m) => '${m[1]} g / portion',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan dibeli • Modal (.+)/porsi \((.+)\)$'),
      (m) => '${m[1]} ingredients purchased • Cost ${m[2]}/portion (${m[3]})',
    ),
    _PatternRule(
      RegExp(r'^(\d+)/(\d+) pita$'),
      (m) => '${m[1]}/${m[2]} bands',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pita$'),
      (m) => '${m[1]} bands',
    ),
    _PatternRule(
      RegExp(r'^Antar (.+) • Gratis ongkir$'),
      (m) => 'Delivery ${_translateLate(m[1]!)} • Free shipping',
    ),
    _PatternRule(
      RegExp(r'^Antar (.+) • Ongkir (.+)$'),
      (m) => 'Delivery ${_translateLate(m[1]!)} • Shipping ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Barang (Rp.+)$'),
      (m) => 'Goods ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Pilihan Strategi \((\d+)\)$'),
      (m) => 'Strategy Options (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Menu Tersimpan \((\d+)\)$'),
      (m) => 'Saved Menus (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Mulai (Rp.+)$'),
      (m) => 'From ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Ongkir (.+) \((\d+)x\)$'),
      (m) => 'Shipping ${m[1]} (${m[2]}x)',
    ),
    _PatternRule(
      RegExp(r'^Tetap (.+)/porsi$'),
      (m) => 'Fixed ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Untuk: (\d+) (.+)$'),
      (m) => 'For: ${m[1]} ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^Penawaran toko • (.+)$'),
      (m) => 'Store offer • ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Rata-rata hari ini (.+)$'),
      (m) => 'Today’s average ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Pemasok: (.+) • Estimasi antar (.+)$'),
      (m) =>
          'Supplier: ${_translateStores(m[1]!)} • Estimated delivery ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Urutkan \((.+)\)$'),
      (m) => 'Sort (${_translateSub(m[1]!)})',
    ),
    _PatternRule(
      RegExp(r'^Rincian \((\d+)\)$'),
      (m) => 'Details (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^(.+) item$'),
      (m) => '${m[1]} items',
    ),
    _PatternRule(
      RegExp(r'^(\d+) item$'),
      (m) => '${m[1]} items',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan$'),
      (m) => '${m[1]} ingredients',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan • (.+)$'),
      (m) => '${m[1]} ingredients • ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) porsi$'),
      (m) => '${m[1]} portions',
    ),
    _PatternRule(
      RegExp(r'^(\d+) porsi (.+)$'),
      (m) => '${m[1]} portions of ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) toko$'),
      (m) => '${m[1]} stores',
    ),
    _PatternRule(
      RegExp(r'^(\d+) toko terdaftar • whitelist agen$'),
      (m) => '${m[1]} registered stores • agent whitelist',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pesanan tersimpan & hash audit$'),
      (m) => '${m[1]} saved orders & audit hashes',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pesanan tersimpan • ketuk untuk halaman detail$'),
      (m) => '${m[1]} saved orders • tap for details',
    ),
    _PatternRule(
      RegExp(r'^(\d+) belum dibaca • ketuk untuk halaman penuh$'),
      (m) => '${m[1]} unread • tap for full page',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pesanan terkonfirmasi • Real-time$'),
      (m) => '${m[1]} confirmed orders • Real-time',
    ),
    _PatternRule(
      RegExp(r'^(\d+) dari (\d+) pesanan tercatat lebih hemat$'),
      (m) => '${m[1]} of ${m[2]} orders recorded savings',
    ),
    _PatternRule(
      RegExp(r'^Keuntungan (.+)$'),
      (m) => 'Profit ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Periode (.+)$'),
      (m) => 'Period ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Periode: (.+)$'),
      (m) => 'Period: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^(\d+)% / porsi$'),
      (m) => '${m[1]}% / portion',
    ),
    _PatternRule(
      RegExp(r'^Aman • Min (\d+)%$'),
      (m) => 'Safe • Min ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Waspada < (\d+)%$'),
      (m) => 'Caution < ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Plafon (.+) • Batas modal (\d+)%$'),
      (m) => 'Cap ${m[1]} • Cost limit ${m[2]}%',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan • batas tiba (.+)$'),
      (m) => '${m[1]} ingredients • arrival deadline ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(.+) \(Porsi (\d+)\)$'),
      (m) => '${m[1]} (${m[2]} portions)',
    ),
    _PatternRule(
      RegExp(r'^Harga final dari (.+)$'),
      (m) => 'Final prices from ${_translateStores(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Negosiasi Selesai — Harga final dari (.+)$'),
      (m) =>
          'Negotiation Complete — Final prices from ${_translateStores(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pesanan terkonfirmasi / (.+)$'),
      (m) => '${m[1]} confirmed orders / ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(.+) • Modal (.+)/porsi$'),
      (m) => '${m[1]} • Cost ${m[2]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Modal (.+) \((.+)\)$'),
      (m) => 'Cost ${m[1]} (${m[2]})',
    ),
    _PatternRule(
      RegExp(r'^Status: (.+)$'),
      (m) => 'Status: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^([+-]?\d+)% dari harga jual (.+)$'),
      (m) => '${m[1]}% of selling price ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan • biaya tetap (.+)/porsi\. Siap dipakai di pesanan 1 kalimat\.$'),
      (m) => '${m[1]} ingredients • fixed cost ${m[2]}/portion. Ready to use in a one-sentence order.',
    ),
    _PatternRule(
      RegExp(r'^(.+) porsi • (.+)$'),
      (m) => '${m[1]} portions • ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Biaya tetap (.+) • Lihat resep$'),
      (m) => 'Fixed cost ${m[1]} • View recipe',
    ),
    _PatternRule(
      RegExp(r'^Modal ([^ ]+) • Status: (.+)$'),
      (m) => 'Cost ${m[1]} • Status: ${_translateSub(m[2]!)}',
    ),
    _PatternRule(
      RegExp(r'^Naik \+?(-?\d+)%$'),
      (m) => 'Up ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Turun (-?\d+)%$'),
      (m) => 'Down ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^Terbaik: (.+)$'),
      (m) => 'Best: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan resep$'),
      (m) => '${m[1]} recipe ingredients',
    ),
    _PatternRule(
      RegExp(r'^(\d+) menu$'),
      (m) => '${m[1]} menus',
    ),
    _PatternRule(
      RegExp(r'^Pemilik Usaha • (.+)$', dotAll: true),
      (m) =>
          'Business Owner • ${_translateSub(m[1]!.replaceAll('Kec. ', 'Dist. '))}',
    ),
    _PatternRule(
      RegExp(r'^Simulasi aktif: (.+)$'),
      (m) => 'Simulation active: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Riwayat pesanan & preferensi$'),
      (m) => 'Order history & preferences',
    ),
    _PatternRule(
      RegExp(r'^(.+)\s+•\s+Pantauan Harga Pangan$'),
      (m) => '${m[1]}  •  Food Price Watch',
    ),
    _PatternRule(
      RegExp(r'^Info Harga Terupdate • (.+)$'),
      (m) => 'Latest Price Updates • ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Plafon (Rp.+)$'),
      (m) => 'Cap ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Batas (\d+)%$'),
      (m) => 'Limit ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^(.+) • Pemilik Usaha$'),
      (m) => '${m[1]} • Business Owner',
    ),
    _PatternRule(
      RegExp(r'^Kec\. (.+), (.+)$'),
      (m) => '${m[1]} Dist., ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Halo, (.+)!$'),
      (m) => 'Hello, ${m[1]}!',
    ),
    _PatternRule(
      RegExp(r'^(\d+) pemasok aktif • agen hanya hubungi daftar ini$'),
      (m) => '${m[1]} active suppliers • agent only contacts this list',
    ),
    _PatternRule(
      RegExp(r'^Baca Semua \((\d+)\)$'),
      (m) => 'Read All (${m[1]})',
    ),
    _PatternRule(
      RegExp(r'^Sebelum (\d{2}\.\d{2}) • Ongkir (Rp.+)$'),
      (m) => 'Before ${m[1]} • Shipping ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(\d{2}\.\d{2}) • Ongkir (Rp.+)$'),
      (m) => '${m[1]} • Shipping ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^(.+) × (Rp.+)/(.+) • (.+)$'),
      (m) => '${m[1]} × ${m[2]}/${m[3]} • ${_translateStores(m[4]!)}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan tersedia di dapur$'),
      (m) => '${m[1]} ingredients available in kitchen',
    ),
    _PatternRule(
      RegExp(r'^(\d+)% modal$'),
      (m) => '${m[1]}% cost',
    ),
    _PatternRule(
      RegExp(r'^Harga Jual: (Rp.+)/porsi$'),
      (m) => 'Sell Price: ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Target aman: (\d+)%$'),
      (m) => 'Safe target: ${m[1]}%',
    ),
    _PatternRule(
      RegExp(r'^(\d+) bahan • (Rp.+)/porsi$'),
      (m) => '${m[1]} items • ${m[2]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Pesanan aktif: (.+)$'),
      (m) => 'Active order: ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^(\d+) Bahan Dinegosiasikan$'),
      (m) => '${m[1]} Ingredients Being Negotiated',
    ),
    _PatternRule(
      RegExp(r'^Fleksibel \((hari ini|besok), sesuai toko\)$'),
      (m) => 'Flexible (${m[1] == 'besok' ? 'tomorrow' : 'today'}, per store)',
    ),
    _PatternRule(
      RegExp(r'^(Hari ini|Besok) sebelum (\d{2}\.\d{2})$'),
      (m) => '${m[1] == 'Besok' ? 'Tomorrow' : 'Today'} before ${m[2]}',
    ),
    _PatternRule(
      RegExp(r'^Pengiriman maksimal (\d{2}\.\d{2})\.$'),
      (m) => 'Delivery by ${m[1]} at latest.',
    ),
    _PatternRule(
      RegExp(r'^Harga Jual: (.+)/porsi$'),
      (m) => 'Selling Price: ${m[1]}/portion',
    ),
    _PatternRule(
      RegExp(r'^Tentukan harga jual per porsi untuk (.+) agar agen bisa menghitung untung/rugi dan solusi hemat dengan akurat\.$'),
      (m) => 'Set the selling price per portion for ${m[1]} so the agent can calculate profit/loss and savings accurately.',
    ),
    _PatternRule(
      RegExp(r'^Jam Pengiriman: (.+)$'),
      (m) => 'Delivery Time: ${_translateSub(m[1]!)}',
    ),
    _PatternRule(
      RegExp(r'^Sebelum (\d{2}\.\d{2})$'),
      (m) => 'Before ${m[1]}',
    ),
    _PatternRule(
      RegExp(r'^Antar sebelum (.+)$'),
      (m) => 'Deliver before ${m[1]}',
    ),
  ];

  static String _translateSub(String text) {
    final exact = _en[text];
    if (exact != null) return exact;
    for (final rule in _patterns) {
      final match = rule.pattern.firstMatch(text);
      if (match != null) return rule.replace(match);
    }
    return text;
  }

  static const Map<String, String> _storeNames = {
    'Toko Berkah': 'Berkah Store',
    'Toko Murah': 'Budget Store',
    'Toko Maju Jaya': 'Maju Jaya Store',
    'Toko D': 'Store D',
    'Toko E': 'Store E',
  };

  static String _translateStores(String text) {
    var out = text;
    _storeNames.forEach((key, value) {
      out = out.replaceAll(key, value);
    });
    return out;
  }

  static String _translateLate(String text) =>
      text.replaceAll('(Telat)', '(Late)');

  static String _translateIngredientList(String text) {
    return text.split(' • ').map((part) {
      final match =
          RegExp(r'^(.+?) (\d[\d.,]*) kg$').firstMatch(part);
      if (match != null) {
        return '${_translateSub(match[1]!)} ${match[2]} kg';
      }
      return _translateSub(part);
    }).join(' • ');
  }

  static String _translateBandList(String text) {
    return text.split(' • ').map((part) {
      final match = RegExp(r'^([^:]+): (Rp.+)$').firstMatch(part);
      if (match != null) {
        return '${_translateSub(match[1]!)}: ${match[2]}';
      }
      return _translateSub(part);
    }).join(' • ');
  }

  /// Filters out pure numbers, currency amounts, and identifiers so that
  /// diagnostics focus on user-facing prose.
  static bool _looksLikeProse(String text) {
    final trimmed = text.trim();
    if (trimmed.length < 3) return false;
    if (!RegExp(r'[A-Za-z]{3,}').hasMatch(trimmed)) return false;
    if (RegExp(r'^[Rp\d\s.,%+\-–—/:•()]+$').hasMatch(trimmed)) return false;
    if (trimmed.startsWith('Rp') && !trimmed.contains(' • ')) return false;
    if (RegExp(r'^[a-z0-9_]+$').hasMatch(trimmed)) return false;
    return true;
  }
}

class _PatternRule {
  final RegExp pattern;
  final String Function(RegExpMatch match) replace;
  const _PatternRule(this.pattern, this.replace);
}

/// Shorthand helper used by [Text], dialogs, and controller messages.
String tr(String text, [Map<String, String>? params]) =>
    AppI18n.t(text, params);
