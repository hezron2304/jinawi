# Jinawi — Asisten Pengadaan & Penjaga Margin UMKM Kuliner

Jinawi adalah aplikasi **Flutter (Android)** untuk pemilik warung, katering, dan UMKM kuliner. Aplikasi membantu merencanakan belanja bahan baku dari resep menu, membandingkan penawaran antar toko, menegosiasikan harga lewat **Telegram Bot API**, menjaga margin keuntungan per porsi, dan menyusun daftar belanja yang siap dibagikan.

Semua perhitungan uang, margin, pita harga, *landed cost*, dan hash keranjang dihitung oleh **mesin deterministik** di Dart. AI (Gemini) hanya membantu memahami teks dan menulis pesan; AI tidak diberi kewenangan menghitung total atau memesan otomatis.

---

## Fitur Utama

- **Beranda & pintasan cepat** — ringkasan aktivitas, menu tersimpan, dan pintasan ke alur pengadaan.
- **Menu & Resep** — draf resep dari AI (opsional) yang bisa diedit manual, termasuk takaran bahan, harga jual, dan biaya tetap per porsi.
- **Pengadaan & Banding Harga** — katalog bahan, pantauan harga pangan publik dari **Panel Harga Bapanas** (dengan fallback yang ditandai jelas), perbandingan paket belanja per toko, serta skenario uji A–E.
- **Alur Agen 2 Gerbang**
  - **Gerbang 1 (L1):** pemilik memilih toko yang boleh dihubungi. Agen hanya bertanya harga/stok (non-binding).
  - **Obrolan & Negosiasi:** balasan toko diperlakukan sebagai data pasif (anti *prompt injection*), harga diperbarui per toko, dan tawar-menawar dibatasi jumlah putaran.
  - **Gerbang 2 (L2):** pemilik menyetujui keranjang final yang terikat hash **SHA-256** dan *idempotency key* sebelum pesanan dikunci.
- **Telegram multi-toko** — pengiriman pertanyaan, pembacaan balasan (`getUpdates`), negosiasi per toko, dan finalisasi harga per toko. Bila token belum diatur atau koneksi gagal, aplikasi otomatis memakai mode simulasi dan memberi tahu pengguna.
- **Kelola Toko Langganan** — tambah, edit, hapus, dan reset daftar toko. Whitelist balasan masuk mengikuti chat toko yang terdaftar.
- **Penjaga Margin & Solusi Hemat** — opsi penghematan deterministik (misalnya sambal campur, penyesuaian porsi, format beli ayam utuh vs potong).
- **Daftar Belanja** — checklist deterministik yang bisa disalin atau dibagikan lewat share sheet.
- **Analitik** — tren keuntungan, komposisi biaya, indikator margin, rekomendasi AI, serta kartu **Penghematan Nyata** yang membandingkan total belanja aktual dengan estimasi harga awal sebelum negosiasi/optimasi keranjang.
- **Riwayat Transaksi** — detail bahan yang dibeli, modal per porsi, audit hash, dan ringkasan struk.
- **Pengaturan** — profil usaha, plafon belanja, batas rasio modal, tema terang/gelap, pilihan bahasa **Bahasa Indonesia / English**, notifikasi aplikasi, keamanan agen, dan **Reset Data Lokal**.

---

## Status Kanal & Batasan yang Jujur

| Bagian | Status | Catatan |
| :--- | :--- | :--- |
| Perhitungan harga, margin, hash, idempotensi | **Aktif** | 100% deterministik di `lib/domain/`. |
| Telegram Bot API | **Aktif opsional** | Butuh `TELEGRAM_BOT_TOKEN`; toko membalas lewat chat ke bot. Tanpa token otomatis memakai simulasi. |
| Gemini API | **Aktif opsional** | Butuh `GEMINI_API_KEY`; bila gagal, parser deterministik tetap berjalan. |
| Harga pangan Bapanas | **Aktif opsional** | Butuh internet; bila gagal memakai fallback sintetis yang ditandai. |
| WhatsApp (`wa.me`) | **Belum diimplementasikan** | Tautan WhatsApp hanya membuka chat manual; belum ada pembacaan balasan otomatis. |
| Notifikasi OS (background) | **Belum ada** | Notifikasi saat ini tampil di dalam aplikasi. Toggle notifikasi memengaruhi pencatatan notifikasi baru. |
| Bahasa Inggris | **Tersedia** | Pilih **English** di Pengaturan → Bahasa. Pilihan tersimpan dan antarmuka (termasuk dialog, bottom sheet, serta notifikasi) diterjemahkan otomatis. |
| API key di client | **Batasan demo** | Untuk produksi, panggilan Gemini sebaiknya dipindahkan ke backend proxy agar API key tidak terekspos di APK/traffic. |

---

## Arsitektur Proyek

```text
lib/
├── main.dart                         # Entry point, routing GoRouter, tema, Provider
├── data/
│   ├── ai_procurement_service.dart   # Parsing & penulisan pesan via Gemini (fallback deterministik)
│   ├── jinawi_storage.dart           # SharedPreferences: prefs, riwayat, resep, toko langganan
│   ├── local_secrets.dart            # Membaca .dart_defines.json / asset lokal secara aman
│   ├── mock_store_simulator.dart     # Toko contoh, skenario, harga rujukan, data awal
│   ├── public_market_price_service.dart # Ambil & parse harga publik Bapanas
│   └── telegram_channel_adapter.dart # Kirim pesan & polling update Telegram
├── domain/
│   ├── deterministic_engine.dart     # Harga, landed cost, margin, hash SHA-256, daftar belanja
│   ├── models.dart                   # Model data & snapshot analitik
│   └── policy_engine.dart            # Batas kewenangan L1/L2, whitelist, plafon, anti-injection
└── ui/
    ├── jinawi_controller.dart        # State management (ChangeNotifier) seluruh alur
    ├── components/                   # Header, bottom nav, formatter, aset gambar
    ├── screens/                      # Beranda, Analitik, Pengadaan, Riwayat, Pengaturan, Agen, dll.
    └── theme/                        # Token warna & tipografi Material 3
assets/
├── fonts/                            # Plus Jakarta Sans & Inter
├── images/                           # Ilustrasi & foto bahan/menu
└── config/                           # Konfigurasi opsional (tidak di-commit)
test/                                 # Unit test, skenario, dan widget test
docs/BUSINESS_MODEL.md                # Ringkasan model bisnis, metrik pilot, & monetisasi
android/                              # Konfigurasi Android (termasuk signing rilis opsional)
```

### Prinsip Keamanan

1. **AI tidak menghitung uang** — semua nominal dan hash berasal dari `DeterministicEngine`.
2. **Dua gerbang persetujuan** — L1 untuk menghubungi toko, L2 untuk pesanan final.
3. **Hash keranjang SHA-256 + idempotency key** — mencegah perubahan diam-diam dan pesanan ganda.
4. **Balasan toko = data pasif** — instruksi tersembunyi ditandai/diblokir.
5. **Whitelist toko** — hanya kontak toko langganan yang diterima sebagai balasan sah.
6. **Pembayaran tidak otomatis** — pembayaran selalu dilakukan langsung oleh pemilik.

---

## Menjalankan Proyek

### Prasyarat

- Flutter stable yang mendukung Dart `^3.11.0` (proyek ini diuji dengan Flutter 3.41.x / Dart 3.11.x)
- Android SDK/emulator atau perangkat Android dengan USB debugging

### 1. Ambil dependensi

```powershell
flutter pub get
```

### 2. Siapkan kunci opsional (lokal saja)

Buat file `.dart_defines.json` di root proyek (format JSON) lalu isi nilainya:

```json
{
  "GEMINI_API_KEY": "isi_api_key_gemini",
  "TELEGRAM_BOT_TOKEN": "isi_token_bot_telegram",
  "TELEGRAM_CHAT_ID": ""
}
```

> `.dart_defines.json` sudah masuk `.gitignore`. Jangan pernah commit token atau API key asli. Alternatifnya, salin format JSON yang sama ke `assets/config/local_secrets.json` (juga di-ignore) agar bisa dijalankan tanpa `--dart-define-from-file`.

Tanpa file ini aplikasi tetap bisa dijalankan dalam mode simulasi penuh.

### 3. Jalankan di perangkat

```powershell
flutter devices
flutter run -d <device-id> --dart-define-from-file=.dart_defines.json
```

Atau tanpa kunci:

```powershell
flutter run -d <device-id>
```

### 4. Build APK

```powershell
flutter build apk --release --dart-define-from-file=.dart_defines.json
```

Hasil: `build\app\outputs\flutter-apk\app-release.apk`.

### 5. Signing rilis Android (opsional)

Karena `android/key.properties` tidak ada, build release memakai debug signing agar tetap bisa dites. Untuk rilis sungguhan:

1. Salin `android/key.properties.example` menjadi `android/key.properties`.
2. Buat keystore dan isi `storePassword`, `keyPassword`, `keyAlias`, `storeFile`.
3. Build ulang dengan `flutter build apk --release` atau `flutter build appbundle --release`.

File `key.properties`, `*.jks`, dan `*.keystore` sudah di-ignore.

---

## Pengujian & CI

```powershell
flutter analyze
flutter test
```

Workflow GitHub Actions ada di `.github/workflows/flutter-ci.yml` dan menjalankan `flutter analyze` serta `flutter test` setiap push/PR.

---

## Alur Demo Singkat

1. Buka **Pengaturan → Data Usaha** untuk mengatur harga jual, plafon belanja, dan batas rasio modal.
2. Atur kanal ke **Telegram** (jika token tersedia) atau gunakan **Simulasi**.
3. Dari **Beranda** atau **Pengadaan**, jalankan pengadaan untuk menu contoh.
4. Setujui **Gerbang 1** untuk menghubungi toko. Balas dari chat toko bila memakai Telegram; bila simulasi, agen memakai balasan contoh.
5. Periksa penawaran, negosiasi, dan opsi hemat di halaman agen.
6. Setujui **Gerbang 2** untuk mengunci pesanan dan membuat daftar belanja.
7. Buka **Riwayat** untuk melihat detail transaksi, lalu **Analitik** untuk melihat kartu **Penghematan Nyata**.

---

## Privasi & Data

- Data usaha, resep, riwayat, preferensi, dan toko langganan disimpan **lokal** di perangkat melalui `shared_preferences`.
- Tidak ada akun/login dan tidak ada server Jinawi sendiri; permintaan keluar hanya ke Gemini, Telegram Bot API, dan sumber harga publik Bapanas bila diaktifkan.
- Tombol **Reset Data Lokal** di Pengaturan menghapus data lokal dan mengembalikan data contoh awal.
- Data toko dan riwayat awal pada mode simulasi bersifat sintetis dan ditandai sebagai contoh.

---

## Dokumen Terkait

- [Model Bisnis & Metrik Dampak](docs/BUSINESS_MODEL.md)
