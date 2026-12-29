# Model Bisnis & Metrik Dampak Jinawi

Dokumen ini merangkum asumsi bisnis, rencana pilot, dan cara mengukur dampak Jinawi. Angka di bagian unit economics adalah **hipotesis awal** yang wajib divalidasi lewat pilot, bukan klaim final.

---

## 1. Masalah yang Diselesaikan

Pemilik warung, katering rumahan, dan UMKM kuliner biasanya:

- Menghubungi 2–5 pemasok satu per satu lewat chat untuk menanyakan harga, stok, dan jadwal antar.
- Menghitung modal per porsi secara manual atau kira-kira, sehingga margin tergerus saat harga bahan naik.
- Tidak punya catatan negosiasi dan harga akhir yang rapi untuk dibandingkan minggu berikutnya.

Jinawi memangkas waktu negosiasi, menjaga margin lewat batas rasio modal, dan menghasilkan jejak audit harga yang bisa dipakai pemilik.

## 2. Segmen Target

| Prioritas | Segmen | Karakteristik |
| :--- | :--- | :--- |
| 1 | Katering rumahan & warung nasi | 50–300 porsi/hari, 2–5 pemasok tetap, pemilik sekaligus operator |
| 2 | Kafe/resto kecil | 1–3 outlet, bahan baku harian, mulai butuh kontrol margin |
| 3 | Dapur bersama / reseller katering | Volume lebih besar, banyak menu, sensitif terhadap selisih harga bahan |

**Profil pelanggan ideal untuk pilot:** pemilik yang sudah rutin memesan bahan 3–6 kali seminggu, memakai WhatsApp/Telegram dengan pemasok, dan memiliki harga jual menu yang relatif tetap.

## 3. Nilai Jual & Diferensiasi

- **Deterministik dan aman:** AI hanya membaca/menulis pesan; keputusan harga, margin, plafon, dan hash keranjang dijaga kode.
- **Negosiasi multi-toko:** agen menghubungi beberapa toko, membandingkan *landed cost* (harga + ongkir + jam antar + keandalan), dan menawar dalam batas yang bisa diaudit.
- **Bukti penghematan:** dashboard **Penghematan Nyata** membandingkan total belanja aktual dengan estimasi harga awal sebelum negosiasi dan optimasi keranjang.
- **Kanal ringan:** Telegram Bot API gratis dan mudah diakses; tidak perlu memasang aplikasi khusus di sisi pemasok.

## 4. Model Pendapatan (Rencana)

| Aliran | Deskripsi | Status |
| :--- | :--- | :--- |
| Freemium per outlet | 1 outlet gratis dengan fitur inti dan batas jumlah pesanan/negosiasi per bulan | Rencana |
| Langganan Pro per outlet | Analitik penghematan, riwayat tanpa batas, ekspor laporan, negosiasi multi-toko lanjutan | Hipotesis utama |
| Paket multi-outlet | Harga bertingkat untuk 3–10 outlet/dapur pusat | Rencana |
| Layanan mitra pemasok | Dashboard/verifikasi pemasok berbayar atau biaya per transaksi yang terverifikasi (opsional, harus menjaga netralitas rekomendasi) | Eksplorasi |
| Analitik harga anonim | Laporan tren harga bahan tingkat wilayah untuk pemasok/distributor | Eksplorasi jangka panjang |

**Prinsip netralitas:** urutan rekomendasi toko harus tetap berbasis *landed cost* dan preferensi pemilik, bukan iklan berbayar yang menyesatkan.

## 5. Asumsi Unit Economics (Hipotesis Awal)

Asumsi per outlet aktif per bulan:

- Harga langganan Pro: **Rp99.000/bulan** (uji harga Rp79.000–Rp149.000 saat pilot).
- Biaya variabel: API AI, hosting/proxy, dan biaya kanal pesan. Telegram Bot API gratis; biaya utama ada di Gemini/penyimpanan.
- Target biaya layanan per outlet: **≤ Rp20.000/bulan** setelah pindah ke backend proxy dan caching.
- Margin kontribusi kotor target: **≥ 70%**.

Ilustrasi skala:

| Outlet aktif | Pendapatan langganan/bulan | Biaya layanan/bulan (estimasi) | Margin kotor |
| ---: | ---: | ---: | ---: |
| 20 | Rp1.980.000 | Rp400.000 | Rp1.580.000 |
| 100 | Rp9.900.000 | Rp1.800.000 | Rp8.100.000 |
| 500 | Rp49.500.000 | Rp9.000.000 | Rp40.500.000 |

Biaya akuisisi pelanggan (CAC) awal diuji lewat komunitas UMKM, koperasi, dan pendampingan katering. Target payback CAC **≤ 2 bulan**.

## 6. Metrik Dampak yang Harus Diukur

### Metrik utama (untuk pitch & laporan dampak)

1. **Penghematan belanja bahan**
   - `Hemat = Total harga awal sebelum negosiasi/optimasi - Total belanja aktual`
   - `Persentase hemat = Hemat / Total harga awal × 100%`
   - Sumber data: `baselineSpend` vs `totalSpend` pada pesanan terkonfirmasi (sudah ditampilkan di kartu **Penghematan Nyata**).
2. **Perubahan margin per porsi**
   - Bandingkan rasio modal sebelum dan sesudah memakai Jinawi.
   - Catat berapa pesanan yang melewati batas rasio modal sebelum diselamatkan opsi hemat.
3. **Waktu pengadaan**
   - Waktu dari pemilik menulis kebutuhan sampai pesanan final dikonfirmasi.
4. **Jumlah toko yang dibandingkan per pengadaan**
   - Rata-rata toko dihubungi dan jumlah penawaran yang masuk.

### Metrik operasional

- Tingkat balasan toko dalam 1 jam pertama.
- Tingkat penawaran yang berhasil diturunkan setelah negosiasi.
- Tingkat kesalahan parsing balasan toko (target < 5%).
- Tingkat pesanan yang ditahan karena konfirmasi tidak cocok (seharusnya kecil, bukan nol jika pemasok berubah harga).
- Retensi mingguan/bulanan outlet aktif.
- Waktu dari order final ke barang diterima (jika dicatat manual saat pilot).

## 7. Rencana Pilot 30 Hari

**Sampel:** 5–10 outlet, masing-masing 2–5 pemasok nyata.

**Metode sebelum–sesudah:**

1. **Minggu 0 (baseline):** kumpulkan 1–2 minggu riwayat belanja manual (harga, jumlah, toko, ongkir) atau minta pemilik mencatat harga awal di aplikasi.
2. **Minggu 1–2 (pendampingan):** daftarkan pemasok ke Kelola Toko Langganan, latih alur 2 gerbang, catat kendala.
3. **Minggu 3–4 (pemakaian mandiri):** pemilik memakai Jinawi untuk minimal 6 pengadaan; tim hanya memantau.
4. **Evaluasi:** bandingkan rata-rata belanja per porsi, waktu pengadaan, dan jumlah toko yang dibandingkan sebelum vs sesudah.

**Form yang dicatat per transaksi:**

| Field | Keterangan |
| :--- | :--- |
| Outlet & tanggal | Identitas anonim outlet, tanggal pesanan |
| Menu & porsi | Menu yang diproduksi |
| Harga awal | Estimasi belanja sebelum negosiasi/optimasi (`baselineSpend`) |
| Belanja aktual | Total setelah negosiasi & pilihan toko (`totalSpend`) |
| Hemat | Selisih dan persentase |
| Waktu proses | Menit dari order dibuat sampai G2 |
| Jumlah toko | Toko dihubungi vs toko dipilih |
| Harga aktual diterima | Harga barang saat diterima (verifikasi) |

## 8. Roadmap Monetisasi

1. **Fase 0 — Validasi (0–3 bulan):** pilot gratis, kumpulkan bukti penghematan dan testimoni. Ukur willingness-to-pay dengan pertanyaan harga dan uji berbayar kecil.
2. **Fase 1 — Pro per outlet (3–9 bulan):** aktifkan langganan Pro sederhana (manual/invoice dulu), fokus retensi dan laporan penghematan bulanan.
3. **Fase 2 — Multi-outlet & ekspor laporan (6–12 bulan):** paket dapur pusat, ekspor CSV/PDF, integrasi pembukuan sederhana.
4. **Fase 3 — Ekosistem pemasok (12+ bulan):** kemitraan pemasok terverifikasi dengan aturan netralitas dan transparansi label.

## 9. Risiko & Mitigasi

| Risiko | Mitigasi |
| :--- | :--- |
| Pemasok lebih nyaman di WhatsApp | Telegram tetap dipertahankan untuk demo/otomasi; WhatsApp `wa.me` manual disediakan untuk kirim daftar belanja; pelajari integrasi WA Business bila validasi pasar cukup kuat. |
| API key AI terekspos di client | Untuk produksi, pindahkan panggilan Gemini ke backend proxy dengan rate limit dan autentikasi. |
| Pemasok tidak Membalas atau mengubah harga | Alur ditahan (mismatch held), pemilik memutuskan; tidak ada pemesanan otomatis. |
| Data usaha sensitif | Penyimpanan lokal, kebijakan privasi jelas, reset data lokal, dan minimalkan data yang dikirim ke pihak ketiga. |
| Hasil penghematan terlalu optimistis | Baseline dihitung dari katalog sebelum negosiasi dan diberi label estimasi; validasi dengan harga aktual saat barang diterima. |
