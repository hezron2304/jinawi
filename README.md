# Jinawi — Asisten Pengadaan & Penjaga Margin UMKM Kuliner

**Jinawi** adalah aplikasi Android untuk pemilik warung, katering, dan UMKM kuliner yang membantu merencanakan belanja bahan baku dari daftar menu, membandingkan harga antar toko, menjaga margin keuntungan per porsi, serta menyusun daftar belanja siap kirim ke WhatsApp.

> **Catatan Platform:** Versi ini dibangun sebagai **Android Native (Kotlin + Jetpack Compose + Material 3)** dengan integrasi **Firebase AI Logic (Gemini)** dan penyimpanan lokal **Room + DataStore**. Dokumen ini juga dilengkapi **panduan porting ke Flutter untuk Antigravity** agar desain, warna, font, dan gambar tetap utuh saat dipindahkan ke Dart/Flutter.

---

## Daftar Isi

1. [Fitur Utama](#fitur-utama)
2. [Pembaruan Aplikasi (Changelog)](#pembaruan-aplikasi-changelog)
3. [Cara Menggunakan Aplikasi](#cara-menggunakan-aplikasi)
4. [Navigasi & Daftar Layar](#navigasi--daftar-layar)
5. [Arsitektur & Keamanan Logika](#arsitektur--keamanan-logika)
6. [Panduan Porting ke Flutter (Untuk Antigravity)](#panduan-porting-ke-flutter-untuk-antigravity)
7. [Cara Build & Menjalankan Proyek](#cara-build--menjalankan-proyek)

---

## Fitur Utama

- **Beranda Cerdas (`Home`)**: Salam personal, kotak perintah cepat berbasis bahasa natural (*"150 nasi kotak besok"*), pintasan aksi utama termasuk **Menu & Resep**, kartu horizontal **Menu Anda** berfoto makanan besar, banner **Penjaga Margin**, dan aktivitas terbaru.
- **Menu & Resep Berbasis AI (Human-in-the-Loop)**: Ketik nama makanan (contoh: *"Nasi Goreng Kampung"*), Gemini menyarankan draf takaran bahan (`draft_recipe`), pengguna bebas menambah/mengubah/menghapus bahan, harga jual, atau biaya tetap, lalu menyimpannya ke Room (`save_recipe`).
- **Detail Resep Ala Aplikasi Food**: Tampilan foto makanan *full-bleed* besar, tombol edit/hapus melayang, pengatur porsi interaktif (`-25` / `+25`), konversi kebutuhan bahan otomatis (dalam gram/kg/satuan), penanda **Pita rujukan** vs **Tanpa rujukan**, dan tombol langsung untuk mencari harga & menghitung margin.
- **Pengadaan & Banding Harga (`Procurement` & `Quote Compare`)**: Panel skenario pengujian A–E (harga normal, lonjakan harga cabai, stok habis, indikasi *prompt injection* dari balasan toko, dan opsi penyelamatan margin), perhitungan *landed cost*, negosiasi, dan pemecahan keranjang belanja.
- **Alur Agen & Persetujuan SHA-256 (`Agent Workflow`)**: Transparansi langkah kerja agen dengan gerbang konfirmasi manusia (Level 2) berbasis hash keranjang SHA-256 & idempotency key agar nominal tidak berubah diam-diam saat pengguna menekan **Setujui**.
- **Daftar Belanja Otomatis (`generate_shopping_list`)**: Setelah pesanan disetujui, sistem menghasilkan daftar centang belanja deterministik yang bisa disalin, dibagikan lewat Android Share Sheet, atau dikirim langsung ke WhatsApp (`wa.me`).
- **Analitik Keuangan (`Analytics`)**: Filter periode, kartu ringkasan keuntungan, tren keuntungan, komposisi pengeluaran, indikator Penjaga Margin, serta rekomendasi AI berbasis data.
- **Riwayat Transaksi (`History`)**: Tab khusus di bar navigasi bawah untuk memantau seluruh pembelian yang tersimpan di Room beserta status dan detailnya.
- **Pengaturan (`Settings`)**: Pengaturan data usaha, tema Terang/Gelap (*Dark Mode*), bahasa, notifikasi, keamanan, dan pintasan menuju alur agen maupun riwayat.

---

## Pembaruan Aplikasi (Changelog)

### Pembaruan Terbaru — Bahan yang Dibeli, Format Pembelian (Utuh vs Potong), Halaman Detail Penuh & Polish UI
- **Riwayat Pembelian berbasis Bahan Baku (`Room v3`)**:
  - Setiap kartu di **Riwayat Transaksi** kini menampilkan **bahan dan jumlah yang benar-benar dibeli** sebagai judul utama (contoh: *15 ekor Ayam Utuh, 15 kg Beras Medium, 2 kg Cabai Rawit*), sedangkan nama menu tetap ditampilkan di bawahnya sebagai konteks (*Untuk: 150 Nasi Kotak Ayam Goreng*).
  - Menambahkan kolom `purchasedItemsJson` pada `OrderEntity` (**Room Database versi 3**) untuk menyimpan daftar `PurchasedIngredient` (nama bahan, kuantitas + satuan, toko, subtotal, dan catatan format pembelian).
- **Pemilihan Format Pembelian oleh Agen & Pemilik (Gerbang 2)**:
  - `DeterministicEngine.applyPurchaseFormatOptions` kini menilai opsi pembelian yang lebih hemat berdasarkan jumlah porsi — contoh untuk 150 porsi ayam goreng: **Ayam Utuh (`15 ekor` • hemat, perlu dipotong sendiri di dapur)** sebagai rekomendasi awal vs **Ayam Potong (`12 kg` • praktis siap masak)**.
  - Di **Gerbang 2 (`Setujui & Pesan`)**, pemilik bisa mengetuk chip pilihan bentuk beli sesuai kenyamanan dapur; satuan, kuantitas, subtotal, modal/porsi, rasio margin, dan **hash SHA-256** otomatis dihitung ulang (`select_purchase_format`).
  - Pesan konfirmasi final, *checklist* daftar belanja, dan **Salin Struk** kini mengikuti satuan asli yang dipilih (`ekor` vs `kg`).
- **Halaman Penuh Detail Notifikasi & Riwayat Transaksi**:
  - Mengganti *bottom sheet* setengah layar menjadi 2 halaman penuh dengan animasi geser (`NotificationDetailScreen.kt` dan `HistoryDetailScreen.kt`).
  - **Detail Notifikasi adaptif** menyesuaikan jenis informasi AI: **`Harga`** (foto bahan, tren naik/turun, info pemasok & estimasi antar), **`Margin`** (peringatan lonjakan, dampak modal harian, pratinjau 3 solusi hemat AI), **`Pesanan`** (bukti terverifikasi, timeline 2 gerbang, ringkasan SHA-256), dan info umum.
  - **Detail Riwayat Transaksi** kini memuat kartu **Bahan yang Dibeli** lengkap dengan badge satuan, catatan format beli, ringkasan 2×2 metrik, audit keamanan, serta tombol **Salin Struk** dan **Pesan Lagi / Tinjau di Agen**.
- **Perapihan Visual & Keterbacaan**:
  - Memberikan *border* tipis lembut (`onSurfaceVariant` transparan `0.22–0.24`) dan spasi lega pada kartu **Riwayat Transaksi** dan **Notifikasi** agar tiap item terpisah jelas tanpa terlihat mencolok.
  - Menghapus strip 5 pil progres di bagian atas `AgentWorkflowScreen.kt` agar layar **Penjaga Margin & Agen** lebih ringkas.
  - Mengganti chip menu horizontal di `QuoteCompareScreen.kt` menjadi **dropdown bar penuh (`Pilih Menu`)** serta merapikan kartu paket belanja (**Total belanja** ringkas, rincian dikelompokkan per toko dan *collapsed* secara default).
  - Menyeragamkan warna teks pencarian, ikon penutup, label kategori, dan ikon titik `Lainnya` (`...`) di `ProcurementScreen.kt` / `CategoryArtwork.kt` ke hijau zamrud tua (`primary`).

### Pembaruan Sebelumnya — Alur 2 Gerbang (L1 & L2), Kanal Telegram Bot API & Navigasi 5 Tab
- Mengubah alur **Penjaga Margin & Agen** menjadi **2 gerbang persetujuan eksplisit**:
  1. **Pesanan** — pemilik menulis kebutuhan (*"Besok 150 nasi kotak"*), agen menjabarkan bahan dari resep dan merekomendasikan toko.
  2. **Gerbang 1 (`G1: Toko`, Level L1)** — pemilik mengonfirmasi toko mana yang boleh dihubungi (1 ketuk `Setujui & Hubungi X Toko`, rekomendasi awal otomatis tercentang).
  3. **Obrolan & Penawaran (`Chat`)** — agen mengirim pertanyaan **non-binding** (*tanya harga, stok, jam antar — belum memesan*), membaca balasan sebagai **DATA pasif** (anti *prompt injection*), dan menawar maksimal 2 putaran dengan batas kode.
  4. **Modal & Solusi Hemat** — perhitungan modal per porsi, rasio margin, dan opsi penyelamatan deterministik.
  5. **Gerbang 2 (`G2: Pesan`, Level L2)** — pemilik mengonfirmasi keranjang akhir, margin, dan hash **SHA-256** sebelum agen mengirim konfirmasi **pesanan final** & menyusun daftar belanja.
- Menambahkan dukungan kanal **`telegram`** (`TelegramChannelAdapter.kt` via Telegram Bot API resmi gratis, token dibaca dari `BuildConfig.TELEGRAM_BOT_TOKEN` melalui **Secrets panel AI Studio** / `.env`) dengan *fallback* otomatis ke mode **`sim`** bila token belum diatur, koneksi terputus, atau toko uji belum menekan **Start** pada bot. Mode WhatsApp (`link` / `cloud`) dicatat jujur sebagai **roadmap**.
- Memisahkan peran **Belanja Cerdas** dan **Bandingkan Paket Belanja** agar tidak tumpang tindih:
  - **Belanja Cerdas (`IngredientStoresScreen`)** menjadi satu-satunya tempat lengkap cek & filter toko **per 1 bahan** (foto hero, tren naik/turun vs kemarin, urutkan `Termurah`/`Tercepat`/`Harga Turun`, filter `Gratis Ongkir`, `Sebelum Jam Batas`, `Stok Ready`, serta `Batas Rupiah` opsional untuk harga/ongkir maksimal).
  - **Bandingkan Paket Belanja (`QuoteCompareScreen`)** kini membandingkan **strategi beli 1 keranjang menu penuh** (**Pecah ke 2+ Toko** vs **Beli Semua di 1 Toko** seperti Pak Joko / Toko Berkah), lengkap dengan dropdown pemilih menu, pengatur porsi (`-25`/`+25`), kartu estimasi **Hemat per Pesanan & per Bulan**, rincian barang + ongkir + `1x`/`2x` antar, daftar isi bahan per toko, deteksi stok kurang, dan tombol **Lanjut ke Alur Agen**.
- Menyeragamkan warna halaman **Pengadaan** ke **hijau zamrud tua** yang sama dengan **Beranda** dan **Analitik** (panel banner **Cabai Merah** dan kartu **Bandingkan Harga Sekarang** bergradien hijau tua dengan teks putih tegas, serta batas kartu **Kategori** yang lebih jelas).
- Mendesain ulang halaman **Analitik** agar jauh lebih hidup dan modern: filter periode dalam satu *track* terpadu, kartu **Keuntungan** bergradien hijau zamrud tua lengkap dengan grafik batang mini animasi serta ringkasan **Estimasi Omzet & Target Margin**, grafik **Tren Keuntungan** interaktif (ketuk label hari/periode untuk melihat nominal lengkap dengan garis bantu putus-putus & sumbu Y), kartu **Komposisi** & **Margin** setinggi sama (memperbaiki proporsi busur setengah lingkaran agar tidak menumpuk teks serta menambah titik target minimum 30%), dan kartu **Rekomendasi Jinawi AI** yang lebih menonjol.
- Menambahkan alur baru dari **Kategori** di **Pengadaan** (`Sayur`, `Daging`, `Telur`, `Beras`, `Minyak`, `Lainnya`, serta **Lihat Semua**):
  - **Halaman Bahan per Kategori (`IngredientCategoryScreen`)** tampil dengan **grid foto 2 kolom** seragam seperti **Menu & Resep**, lengkap dengan 10 foto bahan asli, chip filter kategori, harga termurah, jumlah toko, dan badge tren pasar (`Naik` / `Turun` / `Stabil`).
  - **Halaman Daftar Toko per Bahan (`IngredientStoresScreen`)** menampilkan foto *hero* bahan *full-bleed*, ringkasan **Termurah / Toko Ready / Tren Pasar**, filter urut (**Termurah**, **Tercepat**, **Harga Turun**), daftar toko lengkap dengan harga satuan, badge **Termurah**, **status harga naik/turun dibanding kemarin**, ongkir, jam antar, stok, dan tombol chat **WhatsApp** langsung.
- Meng-upgrade daftar **Pantauan Harga Hari Ini** di **Pengadaan** dengan thumbnail foto bahan asli yang langsung membuka halaman daftar toko bahan tersebut.
- Merapikan halaman **Penjaga Margin & Agen** dengan batas input yang tegas, tombol **Bandingkan Paket** berikon, grafik garis batas aman 40%, kartu paket hemat setinggi sama, opsi hemat berbentuk kartu centang interaktif, serta melipat **Panel Simulasi A–E**, **Cek Balasan WA**, dan **Log Kerja Agen** secara default agar layar bersih.
- Mengubah halaman **Menu & Resep** menjadi **grid 2 kolom** yang lebih rapi dan ringkas dengan tinggi kartu seragam, badge jumlah bahan, serta indikator pita rujukan.
- Memindahkan **Draf AI** sekaligus **editor manual / Koreksi Draf Resep (L2)** ke dalam satu *ModalBottomSheet* yang dipicu dari tombol kecil **Draf AI** di pojok kanan bawah sehingga grid 2 kolom selalu tetap rapi di atas.
- Mengubah navigasi bawah menjadi **5 menu berurutan**:
  1. **Beranda** (`home`)
  2. **Analitik** (`analytics`) — dipindahkan di sebelah Beranda
  3. **Pengadaan** (`procurement`) — **tombol bulat hijau menonjol di tengah** (*raised circular FAB* dengan offset `-24.dp`, cincin putih/surface `4.dp`, gradien emerald, dan animasi *spring bounce* ala tombol Scan DANA)
  4. **Riwayat** (`history`) — diangkat menjadi tab utama di sebelah Pengaturan
  5. **Pengaturan** (`settings`)
- Menambahkan 3 aset foto makanan berkualitas tinggi di `app/src/main/res/drawable/`:
  - `img_menu_ayam_goreng.jpg`
  - `img_menu_rendang.jpg`
  - `img_menu_geprek.jpg`
- Meng-upgrade kartu menu di **Beranda** (**Menu Anda** `LazyRow`) dan **Menu & Resep** menjadi kartu foto makanan besar dengan *gradient scrim*, badge informasi, dan indikator **Lihat Resep →**.
- Menambahkan layar baru **`RecipeDetailScreen`** lengkap dengan foto *full-bleed*, stepper porsi dinamis, rincian kebutuhan bahan otomatis, dan tombol CTA sticky di bagian bawah.
- Menyesuaikan *bottom scroll padding* (`+ 44.dp`) pada seluruh tab utama (`Home`, `Analytics`, `Procurement`, `History`, `Settings`) agar kartu terbawah tetap nyaman digulir dan tidak tertutup tombol tengah **Pengadaan**.

### Pembaruan Sebelumnya — Menu & Resep + Daftar Belanja
- Menambahkan fitur **Menu & Resep** dengan draf resep otomatis dari Gemini (`draft_recipe` Level 0) → tabel edit *human-in-the-loop* dengan validasi & penanda pita harga → simpan ke Room (`save_recipe` Level 2).
- Menukar pintasan cepat ke-4 di Beranda menjadi **Menu & Resep** dan menambahkan strip **Menu Anda**.
- Menambahkan fitur daftar belanja (`generate_shopping_list` Level 0) setelah order disetujui (WhatsApp `wa.me`, Share Sheet, Copy).
- Mengupgrade skema database **Room** ke versi 2 (tabel `orders` dan `recipes`).

### Rilis Awal — Fondasi Jinawi & Agen Pengadaan
- Membangun arsitektur UI Material 3 bertema *botanical green* (Mode Terang & Mode Gelap) dengan font lokal **Plus Jakarta Sans** dan **Inter**.
- Mengimplementasikan mesin deterministik (`DeterministicEngine.kt`) untuk seluruh perhitungan Rupiah, pita harga, *landed cost*, *basket splitting*, deteksi *prompt injection*, *rescue options*, dan hash SHA-256.
- Memasang **Firebase AI Logic** (`gemini-4-hydrogen` dengan *failover* `gemini-3.5-flash-lite`) serta **Firebase App Check** sebelum UI/ViewModel dijalankan.
- Membuat *adaptive launcher icon* Jinawi (`#0B663B`) dan ilustrasi statis (hero warung, banner penjaga margin, alert cabai, maskot AI).

---

## Cara Menggunakan Aplikasi

1. **Kelola Menu & Resep (Setup Awal)**
   - Dari **Beranda**, ketuk pintasan **Menu & Resep** (atau kartu **Tambah Menu AI** pada strip **Menu Anda**).
   - Ketik nama menu yang ingin dibuat (misal: *"Nasi Goreng Kampung"*), lalu minta AI menyusun draf bahan.
   - Koreksi takaran bahan, tambah bahan racikan sendiri, isi harga jual & biaya tetap per porsi, lalu **Simpan**.
2. **Lihat Resep & Hitung Kebutuhan Bahan**
   - Ketuk salah satu kartu foto makanan di **Beranda** atau **Menu & Resep** untuk membuka **Detail Resep**.
   - Atur jumlah porsi menggunakan tombol **`-`** dan **`+`**. Total kebutuhan bahan otomatis dikalikan porsi.
   - Ketuk tombol **`Cari Harga & Hitung Margin (X Porsi)`** di bagian bawah untuk langsung memulai pengadaan.
3. **Jalankan Pengadaan & Bandingkan Harga**
   - Ketuk tombol bulat tengah **Pengadaan** untuk mencari bahan, melihat alert harga (misal cabai naik), atau mencoba **Skenario A–E**.
   - Buka **Bandingkan Harga** untuk meninjau harga tiap toko dan opsi penyelamatan margin bila harga bahan sedang melonjak.
4. **Konfirmasi 2 Gerbang di Alur Agen (L1 & L2)**
   - **Gerbang 1 (L1):** Pilih toko yang boleh dihubungi (default sudah tercentang) lalu ketuk **Setujui & Hubungi Toko (G1)**. Pada tahap ini agen hanya bertanya harga/stok dan belum memesan.
   - **Tinjau Obrolan & Modal:** Baca kutipan obrolan penawaran (maksimal 2 putaran tawar), cek modal per porsi, dan terapkan **Solusi Hemat** bila perlu.
   - **Gerbang 2 (L2):** Pilih bentuk pembelian bila tersedia (misalnya **Ayam Utuh • ekor** yang lebih hemat vs **Ayam Potong • kg** yang lebih praktis), periksa keranjang akhir dan hash **SHA-256**, lalu tekan **Setujui G2 & Pesan Final** untuk mengunci pesanan dan menyimpan daftar bahan yang dibeli ke **Riwayat**.
5. **Kirim Daftar Belanja ke WhatsApp**
   - Setelah disetujui, gunakan fitur **Daftar Belanja** untuk mencentang barang, menyalin teks, atau mengirim langsung ke WhatsApp pemasok.
6. **Pantau Performa, Riwayat & Notifikasi**
   - Buka tab **Analitik** untuk memantau tren keuntungan dan komposisi pengeluaran.
   - Buka tab **Riwayat** lalu ketuk kartu transaksi untuk membuka halaman penuh berisi daftar **Bahan yang Dibeli**, tujuan menu, modal/porsi, dan audit hash.
   - Ketuk ikon lonceng **Notifikasi** untuk melihat halaman penuh yang tampilannya menyesuaikan jenis info AI (**Harga**, **Margin**, **Pesanan**).
   - Buka tab **Pengaturan** untuk beralih antara **Tema Terang / Gelap**, memilih kanal pesan, dan mengelola profil usaha.

---

## Navigasi & Daftar Layar

| Rute | Layar | File Sumber | Status Bar Bawah |
| :--- | :--- | :--- | :--- |
| `home` | Beranda | `HomeScreen.kt` | Tampil (Tab 1) |
| `analytics` | Analitik | `AnalyticsScreen.kt` | Tampil (Tab 2) |
| `procurement` | Pengadaan | `ProcurementScreen.kt` | Tampil (Tab 3 — Bulat Tengah) |
| `history` | Riwayat Pembelian (Berbasis Bahan) | `HistoryScreen.kt` | Tampil (Tab 4) |
| `settings` | Pengaturan | `SettingsScreen.kt` | Tampil (Tab 5) |
| `history_detail/{orderId}` | Detail Riwayat & Bahan yang Dibeli | `HistoryDetailScreen.kt` | Disembunyikan |
| `menu_recipes` | Menu & Resep (Editor AI) | `MenuRecipesScreen.kt` | Disembunyikan |
| `recipe_detail/{recipeId}` | Detail Resep (Food App Style) | `RecipeDetailScreen.kt` | Disembunyikan |
| `ingredient_category/{categoryId}` | Katalog Bahan per Kategori (Grid 2 Kolom) | `IngredientCategoryScreen.kt` | Disembunyikan |
| `ingredient_stores/{ingredientKey}` | Daftar Toko & Tren Harga per Bahan | `IngredientStoresScreen.kt` | Disembunyikan |
| `agent_workflow` | Alur Kerja Agen & Persetujuan | `AgentWorkflowScreen.kt` | Disembunyikan |
| `quote_compare` | Perbandingan Paket Belanja | `QuoteCompareScreen.kt` | Disembunyikan |
| `notifications` | Daftar Notifikasi | `NotificationsScreen.kt` | Disembunyikan |
| `notification_detail/{notifId}` | Detail Notifikasi Adaptif AI | `NotificationDetailScreen.kt` | Disembunyikan |

---

## Arsitektur & Keamanan Logika

```text
app/src/main/java/com/example/
├── MainActivity.kt                  # Entry point, App Check init, NavHost & Scaffold
├── firebase/
│   └── AppCheckInit.kt              # Inisialisasi Firebase App Check
├── domain/
│   ├── Models.kt                    # Model data menu, bahan, quote, order, skenario
│   └── DeterministicEngine.kt       # SELURUH logika hitung Rupiah, margin, SHA-256,
│                                    # pita harga, prompt-injection guard, shopping list
├── data/
│   ├── AiProcurementService.kt      # Pemanggilan Gemini via Firebase AI Logic
│   ├── TelegramChannelAdapter.kt    # Adapter Telegram Bot API gratis (+ fallback sim)
│   ├── JinawiDatabase.kt            # Room Database v3 (orders + purchasedItemsJson & recipes)
│   ├── JinawiPreferences.kt         # DataStore Preferences (tema, bahasa, kanal)
│   └── MockStoreSimulator.kt        # Simulator 5 toko & Skenario A–E
└── ui/
    ├── JinawiViewModel.kt           # State management (StateFlow)
    ├── theme/                       # Color.kt, Type.kt, Theme.kt
    ├── components/                  # JinawiBottomNav, JinawiHeader, Formatters,
    │                                # CategoryArtwork, RecipeImageMapper
    └── screens/                     # 14 layar utama & sub-layar penuh
```

**Prinsip Utama (Wajib Dipertahankan Saat Migrasi):**
1. **AI tidak boleh menghitung uang sendiri:** Semua perhitungan total harga, *landed cost*, margin, batas modal, perbandingan pita harga, dan teks *checklist* belanja harus tetap berasal dari **mesin deterministik** (`DeterministicEngine`), bukan output mentah LLM.
2. **Keamanan 2 Gerbang & Persetujuan Manusia:** Menghubungi toko melewati **Gerbang 1 (L1, non-binding)**, sedangkan perubahan resep & pemesanan final melewati **Gerbang 2 (L2)** dengan validasi hash keranjang **SHA-256** (`cartHash`) dan *idempotency key*. Balasan toko selalu diperlakukan sebagai **DATA pasif** (anti *prompt injection*).
3. **Mode Terang & Gelap:** Semua komponen UI wajib memakai token warna dari tema terpusat (tidak *hardcode* warna teks/surface di dalam widget).

### Kanal Pesan Toko & Tingkat Izin

| Kanal | Status | Keterangan & Batasan |
| :--- | :--- | :--- |
| `sim` | **Aktif (Bawaan & Fallback)** | Toko tiruan untuk demo & pengujian juri yang selalu aktif tanpa kuota/jaringan eksternal. |
| `telegram` | **Aktif (Live Demo Gratis)** | Telegram Bot API resmi via BotFather (tanpa biaya per pesan). Token disimpan di Secrets panel (`TELEGRAM_BOT_TOKEN`). **Batasan:** toko harus membuka bot & menekan **Start** terlebih dahulu; jika belum terhubung/token kosong, aplikasi otomatis fallback ke `sim`. |
| `link` (WhatsApp `wa.me`) | **Roadmap** | Membuka draf pesan WhatsApp manual; belum mendukung baca balasan otomatis. |
| `cloud` (WA Business Cloud API) | **Roadmap Lanjutan** | Ditunda karena memerlukan akun bisnis & biaya per template pesan untuk toko yang hanya memakai WhatsApp. |

| Tool / Aksi | Tingkat Izin | Keterangan |
| :--- | :--- | :--- |
| `parse_order`, `expand_to_ingredients`, `recommend_stores`, `compute_portion_cost`, `generate_shopping_list` | **L0 (Baca/Hitung)** | Berjalan otomatis & deterministik tanpa mengubah dunia luar. |
| `gate1_contact_stores`, `request_quotes`, `negotiate_counter` | **L1 (Gerbang 1)** | Wajib konfirmasi pemilik untuk memilih toko. Hanya bertanya harga/stok & tawar maks 2 putaran (non-binding). |
| `confirm_order`, `save_recipe`, `select_purchase_format` | **L2 (Gerbang 2)** | Wajib tombol/pilihan pemilik, terikat hash SHA-256 & idempoten (termasuk ganti format **Ayam Utuh ekor ↔ Ayam Potong kg**). Tidak pernah membayar otomatis. |

---

## Panduan Porting ke Flutter (Untuk Antigravity)

Jika proyek ini akan ditulis ulang ke **Flutter / Dart** menggunakan Antigravity, ikuti checklist berikut agar **desain, proporsi, warna, font, dan gambar tidak rusak**:

### 1. Salin Aset Asli (Jangan Di-resize / Di-generate Ulang)
Salin langsung file berikut ke `assets/images/` dan `assets/fonts/` di proyek Flutter lalu daftarkan di `pubspec.yaml`:

**Gambar (`app/src/main/res/drawable/`):**
- `img_hero_warung.jpg` — Banner hero ilustrasi warung di Beranda
- `img_margin_guard.jpg` — Banner Penjaga Margin di Beranda
- `img_chili_alert.jpg` — Banner peringatan kenaikan harga cabai di Pengadaan
- `img_ai_mascot.jpg` — Maskot AI rekomendasi di Analitik
- `img_menu_ayam_goreng.jpg` — Foto menu Nasi Kotak Ayam Goreng
- `img_menu_rendang.jpg` — Foto menu Rendang Sapi / varian rendang
- `img_menu_geprek.jpg` — Foto menu Ayam Geprek / varian pedas
- `img_ing_cabai_rawit.jpg` — Foto Cabai Merah Rawit
- `img_ing_cabai_keriting.jpg` — Foto Cabai Keriting
- `img_ing_sawi_hijau.jpg` — Foto Sawi Hijau Segar
- `img_ing_ayam_potong.jpg` — Foto Ayam Ras Potong
- `img_ing_daging_sapi.jpg` — Foto Daging Sapi Lokal
- `img_ing_telur_ayam.jpg` — Foto Telur Ayam Negeri
- `img_ing_beras_medium.jpg` — Foto Beras Medium IR64
- `img_ing_minyak_goreng.jpg` — Foto Minyak Goreng
- `img_ing_bawang_merah.jpg` — Foto Bawang Merah Brebes
- `img_ing_kemasan_box.jpg` — Foto Kotak Makan Kraft
- `ic_jinawi_art.jpg` — Artwork ikon aplikasi (warna latar adaptif: `#0B663B`)

**Font (`app/src/main/res/font/`):**
- `plus_jakarta_sans.ttf` — Heading, judul kartu, tombol utama
- `inter.ttf` — Body text, label, angka tabel

> **Tip agar gambar tidak pecah/gepeng di Flutter:** selalu gunakan `fit: BoxFit.cover` di dalam `ClipRRect` / `RoundedRectangleBorder` dengan rasio yang mendekati versi Compose (kartu horizontal Beranda `204x152`, kartu list Menu & Resep tinggi `176`, hero Detail Resep *full-bleed*).

### 2. Palet Warna Persis (`Color.kt`)

| Token | Light Mode Hex | Dark Mode Hex |
| :--- | :--- | :--- |
| Primary (Emerald) | `#136B3B` | `#4CC37A` |
| Primary Dark / Pressed | `#0B4F2B` | — |
| Primary Soft | `#1E844A` | — |
| Primary Container (Mint) | `#E1F2DA` | `#17462B` |
| Secondary (Leaf) | `#76B83F` | `#93D45F` |
| Lime Pastel / Sage Surface | `#EAF6D6` / `#F0F6E6` | `#1D3227` |
| Background | `#F7F8F1` | `#0D1913` |
| Surface / Card | `#FFFFFF` | `#15251D` |
| Card Stroke / Border (Theme / Subtle) | `#E7ECDE` / `onSurfaceVariant` 22–24% alpha | `#284235` / `onSurfaceVariant` 22–24% alpha |
| Tertiary (Gold) | `#F3B731` (container `#FFF4D1`) | `#F6C655` |
| Error (Coral) | `#E54842` (container `#FCE6E4`) | `#F46B65` (container `#4A1F1D`) |
| Ink Primary | `#162C22` | `#EAF3EC` |
| Ink Secondary / Muted | `#5A6B62` / `#84948B` | `#A0B6A8` |

### 3. Spesifikasi Bottom Bar 5 Tab (Ala DANA)
Replikasi persis dari `JinawiBottomNav.kt`:
- Urutan tab kiri → kanan: **Beranda** · **Analitik** · **Pengadaan (tengah)** · **Riwayat** · **Pengaturan**.
- Bar dasar: `surface` color, `BorderRadius.vertical(top: Radius.circular(28))`, bayangan halus, tinggi isi `~58`, ditambah *bottom safe area* (`SafeArea` / `viewPadding.bottom`).
- Tombol tengah **Pengadaan**:
  - Lingkaran ukuran `64 x 64`, diangkat ke atas `offsetY = -24` (menonjol keluar bar).
  - Gradien linear: normal `[#136B3B, #0B4F2B]`, aktif `[#76B83F, #136B3B, #0B4F2B]`.
  - Border cincin luar `4.0` menggunakan warna `surface` (putih di Light Mode, `#15251D` di Dark Mode).
  - Animasi skala `1.08` (*bouncy/spring curve*) saat aktif.
- Tab biasa yang aktif menampilkan indikator garis pill kecil di bawah label (lebar `34`, tinggi `3`, `borderRadius: 999`).
- Beri *bottom padding* minimal `44` (di atas tinggi bottom bar) pada semua `ListView` tab utama agar konten terakhir tidak tertutup lingkaran tengah.

### 4. Rekomendasi Paket Flutter Pengganti
| Android Native Saat Ini | Padanan Flutter |
| :--- | :--- |
| Navigation Compose | `go_router` |
| ViewModel + StateFlow | `flutter_riverpod` atau `Provider` / `Bloc` |
| Room Database | `drift` atau `sqflite` |
| DataStore Preferences | `shared_preferences` |
| Firebase AI Logic | `firebase_ai` / backend proxy Gemini (jangan *hardcode* API key di client) |
| SHA-256 (`MessageDigest`) | `crypto` (`sha256`) |
| Share Sheet / WhatsApp `wa.me` | `share_plus` + `url_launcher` |
| Material 3 Dynamic / Custom Theme | `ThemeData(useMaterial3: true, colorScheme: ...)` |

---

## Cara Build & Menjalankan Proyek (Android Native)

### Informasi Aplikasi
- **Nama Aplikasi:** Jinawi
- **Application ID:** `com.aistudio.jinawipasok.kxrqmt`
- **Namespace:** `com.example`
- **Min SDK:** `24` · **Compile/Target SDK:** `37` · **Java:** `11`

### Menjalankan Secara Lokal
1. Clone repositori ini lalu buka di **Android Studio** (versi terbaru yang mendukung AGP bawaan proyek).
2. Pastikan konfigurasi Firebase (`app/google-services.json` dan `app/src/main/res/values/firebase_applet_config.xml`) tersedia bila ingin mengaktifkan panggilan live Gemini melalui Firebase AI Logic.
   - *Catatan:* Jangan pernah menaruh API key rahasia langsung di source code atau `local.properties`.
3. Sinkronkan Gradle, lalu jalankan di emulator atau perangkat Android fisik.
4. Untuk membangun APK debug lewat terminal:
   ```bash
   ./gradlew :app:assembleDebug
   ```

---

## Catatan Keamanan Repositori & Kuota AI

- **Gemini (LLM):** Diakses lewat **Firebase AI Logic** + **App Check** sehingga **tidak ada API key Gemini** yang disimpan di repositori publik. Saat kuota habis atau offline, parsing dan perhitungan deterministik tetap berjalan dengan fallback aman.
- **Telegram Bot Token:** Deklarasi placeholder `TELEGRAM_BOT_TOKEN=TELEGRAM_BOT_TOKEN_DEFAULT_VALUE` tersedia di `.env.example` dan dibaca lewat `BuildConfig.TELEGRAM_BOT_TOKEN`. Isi token asli hanya di **panel Secrets AI Studio** (jangan pernah menaruh token di source code, GitHub, atau `local.properties`).
- **Keystore & Build Files:** Jangan mengunggah keystore produksi atau rahasia pribadi ke GitHub. File `.gitignore` proyek sudah mengecualikan berkas lokal hasil build dan cache Gradle.
