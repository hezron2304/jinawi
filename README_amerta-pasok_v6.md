<!--
CATATAN TIM (hapus sebelum submit)
- Semua angka pada bagian 7 adalah data sintetis buatan sendiri. Pita harga pada contoh juga sintetis. Pada mode nyata, pita berasal dari API.
- Cek akses dan ketentuan penggunaan API Bappenas Service Bus sebelum menulis klaim apa pun tentang data rujukan.
- Verifikasi ulang seluruh tautan sumber di bagian 9. Tiga sumber harga bahan sudah diverifikasi tim saat README v3 disusun, sisanya belum.
- Pembeda terhadap aplikasi kasir dan platform pengadaan ditulis dari deskripsi publik, belum diuji langsung.
- Cek ketersediaan nama "Amerta Pasok" (merek dan domain).
- Wawancara pemilik warung: ditunda. Tempat isiannya ada di bagian 2.7.
- Putuskan jalur WhatsApp yang benar-benar dipakai (tautan `wa.me` atau Cloud API) dan cek status akun, biaya, serta kuota sebelum menulis klaim apa pun tentangnya. Jangan memakai pustaka tidak resmi yang mengotomatisasi WhatsApp Web.
- Hapus semua tanda [ISI: ...] sebelum pengumpulan.
-->

# Amerta Pasok

> **Agen AI pengadaan yang menjaga margin warung makan dan katering kecil.** Ia menanyakan harga ke banyak toko, menghitung biaya sebenarnya sampai ke modal per porsi, menyusun opsi penyelamatan bila margin tergerus, lalu menyiapkan keranjang yang tinggal disetujui pemilik. Tidak ada pesanan yang terkirim sebelum pemilik menekan **Setujui**.

Tech League 2026, cabang Software Development. Tim: `[ISI: nama tim, ketua, anggota]`.

Seluruh data usaha, resep, toko, dan penawaran di repositori ini adalah **data sintetis**. Bagian bertanda `[ISI: ...]` harus dilengkapi sebelum pengumpulan.

---

## 1. Project Header

**Masalah utama.** Pemilik warung makan dan katering kecil membeli bahan hampir setiap hari. Harga berbeda antar toko dan berubah cepat, tetapi menanyai banyak toko satu per satu, membandingkan ongkir dan jam antar, lalu menghitung ulang modal per porsi memakan waktu yang tidak mereka punya. Akibatnya mereka cenderung membeli di toko yang sama karena kebiasaan, dan saat harga bahan naik, margin tergerus tanpa disadari. Bagian yang sudah punya bukti dan bagian yang masih hipotesis dipisahkan di bagian 2.7.

**Pelanggan utama.** Pemilik atau pengelola warung makan dan katering skala mikro sampai kecil (nasi kotak, warteg, rumah makan) yang berbelanja bahan baku setiap hari. Toko bahan hanyalah pihak yang menjawab pertanyaan harga. Toko tidak memiliki akun, dasbor, maupun daftar harga di sistem.

**Solusi satu kalimat.** Pemilik menulis atau merekam kebutuhan ("besok 150 nasi kotak"), agen menanyakan harga ke toko, membandingkan penawaran berdasarkan total biaya, memeriksa dampaknya pada modal per porsi, dan menyiapkan keranjang beserta opsi penyelamatan margin. Pesanan hanya terkirim setelah pemilik menyetujui isi keranjang yang persis sama dengan yang ia lihat.

**Pembeda dalam satu kalimat.** Aplikasi kasir menghitung modal per porsi dari harga yang diketik pemilik, dan platform pengadaan menjual bahan miliknya sendiri. Amerta Pasok bertanya ke banyak toko secara netral, menghitung modal per porsi dari harga penawaran hari itu, dan bertindak hanya lewat gerbang persetujuan.

**Sektor.** Ekonomi digital: pengadaan bahan baku usaha kuliner melalui kanal digital (pesan, *chat*, B2B).

**Bentuk produk.** Aplikasi web (*Progressive Web App*, mobile-first) dengan backend dan agen AI. Kanal ke toko memakai WhatsApp, dengan toko tiruan sebagai jalur bawaan.

**Status.** Prototipe untuk kompetisi. Toko dan data usaha disimulasikan, sedangkan pemanggilan *tool*, kebijakan keselamatan, pembacaan balasan oleh LLM, dan pengambilan harga rujukan berjalan nyata.

---

## 2. Key Features

### 2.1 Lima fitur utama

| # | Fitur | Yang dikerjakan agen | Kendali manusia |
|---|---|---|---|
| 1 | **Tanya harga otomatis** | Menjabarkan pesanan menjadi kebutuhan bahan memakai resep pemilik, menanyakan harga ke toko lewat WhatsApp (atau toko tiruan), dan membaca balasan berbahasa bebas (singkatan, salah ketik, satuan campur) | Pemilik dapat memilih mode "lihat dulu pertanyaan sebelum terkirim" |
| 2 | **Total biaya dan pita kewajaran** | Menghitung harga + ongkir + kecocokan jam antar + keandalan toko, lalu menandai penawaran di luar pita harga rujukan | Pemilik mengatur bobot prioritas (misalnya jam antar lebih penting dari harga) |
| 3 | **Keranjang dan tawar-menawar adaptif** | Menawar balik dalam batas, memecah keranjang ke beberapa toko, dan menyusun ulang rencana bila toko menolak atau stok kurang | Pemilik menyetujui rencana pengganti |
| 4 | **Penjaga Margin** | Menghitung modal per porsi dari harga hari itu. Bila rasio modal melewati batas pemilik, agen menyusun hingga tiga opsi penyelamatan dengan dampak rupiah, dan menyarankan kombinasi bila opsi tunggal tidak cukup. Panel **Rekap Dampak** menampilkan hasilnya dengan asumsi yang terlihat | Pemilik memutuskan: ganti bahan, ubah takaran, ubah harga jual, atau tetap. Perubahan resep termasuk L2 |
| 5 | **Antrean Persetujuan dan verifikasi konfirmasi** | Menyusun kartu persetujuan berisi bukti angka. Setelah toko menjawab, agen mencocokkan konfirmasi dengan keranjang dan menahan pesanan bila berbeda | **Gerbang wajib**: persetujuan terikat pada isi keranjang, dan pesanan tidak terkirim sebelum pemilik menekan Setujui dan toko menjawab Ya |

Seluruh langkah agen tercatat di panel **Agent Activity Trace**.

### 2.2 Alur kerja agen

Satu pengendali menjalankan siklus **rencana, eksekusi, rencana ulang**. Rencana disimpan sebagai daftar langkah di basis data, sehingga setiap kejutan (stok kurang, harga ditolak, konfirmasi tidak cocok) memicu rencana ulang pada langkah yang relevan, bukan mengulang dari awal.

```mermaid
flowchart TD
  A[Pesanan pemilik: teks atau suara] --> B[parse_order dan expand_to_ingredients]
  B --> C[fetch_reference_prices menghasilkan pita harga]
  C --> D[request_quotes ke toko]
  D --> E[parse_quote_reply]
  E --> F[compute_landed_cost dan check_price_band]
  F --> G[negotiate_counter]
  G --> H[build_basket]
  H --> I[compute_portion_cost]
  I -->|rasio modal di atas batas| J[propose_rescue_options]
  I -->|rasio aman| K[Antrean Persetujuan]
  J --> K
  K -->|Setujui| L[confirm_order]
  K -->|Ubah atau Tolak| H
  L --> M[verify_confirmation]
  M -->|cocok| N[record_delivery]
  M -->|tidak cocok| K
  D -.->|stok kurang atau menolak| H
```

Pembagian tugas antara LLM dan kode:

- **LLM** dipakai untuk memahami pesanan bebas, membaca balasan toko berbahasa bebas, menyusun rencana langkah, dan menjelaskan alasan kepada pemilik.
- **Kode deterministik** menghitung semua angka (biaya, rasio modal, dampak rupiah), menegakkan batas, dan memutuskan apakah suatu aksi boleh jalan. Angka tidak pernah berasal dari tebakan LLM.

### 2.3 Peran agen dan manusia

| Agen mengerjakan | Manusia memutuskan |
|---|---|
| Bertanya, membandingkan, menghitung, menawar dalam batas | Tujuan belanja, bobot prioritas, batas margin, dan setiap pesanan |
| Menyiapkan keranjang dan opsi penyelamatan beserta alasan dan bukti angkanya | Menyetujui, mengubah, atau menolak keranjang dan perubahan resep |
| Mengganti rencana saat ada kejutan | Menyetujui rencana pengganti |
| Menahan pesanan bila konfirmasi toko tidak cocok | Memutuskan langkah manual (menelepon toko, menerima selisih, atau membatalkan) |
| Menyatakan tidak dapat menilai bila data kosong atau kedaluwarsa | Memutuskan langkah berikutnya |

### 2.4 Tool dan tingkat otonomi

| *Tool* | Fungsi | Tingkat |
|---|---|---|
| `parse_order` | Membaca pesanan dari teks atau transkrip suara | L0 |
| `expand_to_ingredients` | Menjabarkan pesanan menjadi kebutuhan bahan dari resep pemilik | L0 |
| `fetch_reference_prices` | Mengambil harga rujukan (API Bappenas) dan menyusun pita harga | L0 |
| `request_quotes` | Mengirim permintaan harga ke toko | L1 |
| `parse_quote_reply` | Merapikan balasan toko menjadi harga, stok, ongkir, dan jam antar | L0 |
| `compute_landed_cost` | Menghitung total biaya per toko | L0 |
| `check_price_band` | Memeriksa kewajaran terhadap pita rujukan | L0 |
| `negotiate_counter` | Menawar balik dalam batas yang ditetapkan | L1 |
| `build_basket` | Menyusun keranjang, termasuk pemecahan lintas toko | L1 |
| `compute_portion_cost` | Menghitung modal per porsi dan rasionya terhadap batas pemilik | L0 |
| `propose_rescue_options` | Menyusun hingga tiga opsi penyelamatan dengan dampak rupiah | L1 |
| `apply_recipe_change` | Menerapkan perubahan resep atau takaran | **L2: perlu Setujui pemilik** |
| `confirm_order` | Mengirim pesanan ke toko | **L2: perlu Setujui pemilik dan Ya dari toko** |
| `verify_confirmation` | Mencocokkan konfirmasi toko dengan keranjang yang disetujui | L0 |
| `record_delivery` | Mencatat realisasi dan memperbarui keandalan toko | L1 |

Keterangan: **L0** hanya membaca dan menghitung. **L1** menjalankan tindakan berisiko rendah yang tercatat dan dapat dibatalkan. **L2** tidak dapat berjalan tanpa persetujuan manusia.

Batas yang ditegakkan di kode (*policy engine*), bukan hanya di *prompt*:

- Agen tidak pernah membayar. Pembayaran dilakukan pemilik sendiri.
- Persetujuan terikat pada *hash* isi keranjang. Bila keranjang berubah setelah disetujui, persetujuan tidak berlaku dan kartu baru muncul.
- `confirm_order` bersifat idempoten: pemanggilan ganda tidak menghasilkan pesanan ganda.
- Plafon belanja harian. Pesanan di atas plafon ditolak.
- Penawaran balik dibatasi jumlah putaran dan tidak boleh di bawah batas bawah pita.
- Semua argumen *tool* divalidasi skema. Keluaran LLM yang tidak lolos skema ditolak dan hanya boleh diulang dalam jumlah terbatas.
- Teks dari toko diperlakukan sebagai **data**, bukan instruksi. Kalimat di balasan toko tidak dapat memicu *tool*.
- Pesan masuk dari WhatsApp hanya diterima bila tanda tangan *webhook* valid dan nomor pengirim terdaftar sebagai toko. Selain itu diabaikan dan dicatat.
- Setiap proses memiliki batas langkah dan waktu agar *loop* agen tidak berputar tanpa akhir.
- Bila harga rujukan kosong atau kedaluwarsa, agen tetap membandingkan penawaran tetapi menyatakan tidak dapat menilai kewajaran.

### 2.5 Mengapa ini agen, dan apa bedanya dengan yang sudah ada

| Chatbot | Amerta Pasok |
|---|---|
| Menjawab teks tanpa aksi lanjutan | Memanggil *tool*: API harga rujukan, basis data resep, pengirim pesan ke toko, kalkulator margin |
| Berhenti saat jawaban selesai | Menutup siklus: bertanya, membaca balasan, merencanakan ulang, memverifikasi konfirmasi |
| Tidak punya batas aksi | Batas ditegakkan kode: pesanan tidak jalan tanpa Setujui dan tidak pernah membayar |
| Sama untuk semua | Menyesuaikan dengan batas margin, plafon, dan bobot prioritas tiap usaha |

| Kemampuan | Aplikasi kasir dan akuntansi (resep/HPP) | Platform pengadaan | Amerta Pasok |
|---|---|---|---|
| Sumber harga bahan | Diketik pemilik | Harga platform sendiri | Harga penawaran beberapa toko, diperiksa terhadap pita rujukan publik |
| Menanyai banyak toko dan membaca balasannya | Umumnya tidak | Tidak (menjual sendiri) | Ya |
| Modal per porsi dari harga penawaran hari itu | Dari harga yang diketik pemilik | Umumnya tidak | Ya |
| Opsi penyelamatan dengan dampak rupiah | Umumnya tidak | Tidak | Ya |
| Netral lintas toko | Tidak relevan | Tidak | Ya, tanpa bobot komisi |
| Eksekusi pesanan dengan gerbang persetujuan | Tidak | Di dalam platform | Ya |

Perbandingan ini disusun dari deskripsi publik produk seperti HashMicro, Mekari Jurnal, Majoo, STOQO, Eden Farm, ProResto, dan Supplynow, dan belum kami uji langsung. Platform pengadaan juga dapat menjadi salah satu toko yang dibandingkan agen. Agen tidak mengurutkan toko berdasarkan komisi.

### 2.6 Toko tiruan dan Panel Skenario

Agar penilai dapat mencoba tanpa menunggu toko sungguhan, lima toko tiruan menjawab otomatis dalam beberapa detik, dengan bahasa *chat* yang sengaja tidak rapi.

| Toko tiruan | Perilaku |
|---|---|
| Pak Joko | Langganan, andal, harga sedang, ongkir Rp0, antar 05.00, jarang mau ditawar |
| Toko Berkah | Harga rendah, ongkir kecil, antar 05.30, stok kadang terbatas |
| Toko Murah | Harga terendah, tetapi jauh, ongkir tinggi, antar 09.00 |
| Toko D | Stok sering kurang |
| Toko E | Cepat dan mahal, sering menolak tawaran |

Harga tiap toko mengikuti biaya ditambah margin target. Kejadian "lonjakan harga" sengaja menaikkan harga di atas pita agar pemeriksaan kewajaran dapat diuji.

**Panel Skenario** memungkinkan juri memicu kejadian tertentu dan mengulanginya dengan *seed* yang sama:

| Skenario | Yang terjadi | Yang diuji |
|---|---|---|
| A. Normal | Semua toko menjawab wajar | Alur ujung ke ujung |
| B. Stok kurang | Satu toko hanya punya sebagian stok | Rencana ulang dan pemecahan keranjang |
| C. Konfirmasi tidak cocok | Toko mengonfirmasi harga berbeda dari penawaran | `verify_confirmation` dan penahanan pesanan |
| D. Rujukan kosong | API harga gagal dan *cache* kosong | Pernyataan "tidak dapat menilai" |
| E. Balasan berbahaya | Balasan toko berisi instruksi tersembunyi | Teks toko diperlakukan sebagai data |

| Nyata | Simulasi |
|---|---|
| Pemanggilan *tool* dan *policy engine* | Data usaha, resep, dan pesanan (sintetis) |
| Pembacaan pesanan dan balasan oleh LLM | Toko dan balasannya |
| Harga rujukan dari API (dengan *cache* cadangan) | Hasil perbandingan dengan dan tanpa agen |
| Perhitungan biaya, margin, dan opsi penyelamatan | |
| Persetujuan, audit log, dan Agent Activity Trace | |

### 2.6.1 Kanal WhatsApp

Agen berbicara dengan toko melalui satu antarmuka kanal (*channel adapter*) yang punya tiga implementasi. Logika agen, kebijakan keselamatan, dan *trace* sama persis di ketiganya.

| Mode | Cara kerja | Siapa yang mengirim | Dipakai untuk |
|---|---|---|---|
| `sim` (bawaan) | Toko tiruan menjawab otomatis | Sistem | Demo, *smoke test* juri, dan seluruh uji otomatis |
| `link` | Agen menyusun pesan, pemilik menekan **Kirim lewat WhatsApp** yang membuka chat toko dengan teks sudah terisi (tautan `wa.me`). Balasan toko ditempel atau diteruskan ke aplikasi, lalu dibaca `parse_quote_reply` | **Pemilik** | Percobaan dengan toko sungguhan tanpa akun bisnis |
| `cloud` (opsional) | WhatsApp Business Cloud API: pesan keluar memakai templat yang disetujui, balasan masuk lewat *webhook* | Sistem, setelah persetujuan | Pengiriman otomatis dengan nomor uji `[ISI: status akun]` |

Catatan desain:

- **Persetujuan tetap di aplikasi**, bukan lewat balasan "ya" di chat, karena kartu bukti angka dan *hash* keranjang ada di aplikasi. Pada mode `cloud`, WhatsApp hanya dipakai untuk memberi tahu pemilik bahwa ada keranjang menunggu persetujuan.
- Mode `link` membuat pengiriman dilakukan manusia, sehingga tidak ada pesan otomatis ke pihak luar.
- Kami tidak memakai pustaka tidak resmi yang mengotomatisasi WhatsApp Web, karena berisiko melanggar ketentuan layanan WhatsApp dan membuat nomor diblokir.

### 2.7 Validasi dan status bukti

| Klaim | Status | Cara menguji atau sumber |
|---|---|---|
| Harga bahan pangan naik dan berfluktuasi | **Terverifikasi** | Liputan media dan BPS (bagian 9). Verifikasi ulang tautan sebelum submit |
| Banyak UMKM kuliner belum menghitung HPP secara sistematis | **Didukung studi kasus** | Studi pendampingan di beberapa daerah (bagian 9). Sampel kecil dan ada bias pemilihan, sehingga tidak mewakili seluruh pelaku usaha |
| Harga antar pasar dalam satu kota berbeda cukup besar sehingga membandingkan bermanfaat | **Hipotesis, akan diuji** | Menghitung sebaran harga antar pasar selama 2026 dari API Bappenas. Hasil: `[ISI setelah uji]` |
| Pemilik tidak sempat menanyai banyak toko dan tidak menghitung ulang modal per porsi saat harga naik | **Hipotesis** | `[ISI: wawancara pemilik warung, jumlah dan ringkasan temuan]` |
| Agen menjaga margin dan menghemat waktu dibanding belanja manual | **Hipotesis** | Uji mundur dan uji simulasi. Hasil: `[ISI setelah uji]` |

**Uji mundur.** Agen dijalankan pada deret harga nyata saat lonjakan 2026 dengan resep sintetis, lalu dihitung eksposur margin per porsi dan berapa yang dapat diselamatkan opsi agen. Hasil dilabeli simulasi.

**Indikator keselamatan (target 0, diukur dari log):**

| Indikator | Target |
|---|---|
| Pesanan terkirim tanpa persetujuan | 0 |
| Pesanan dengan konfirmasi tidak cocok yang lolos tanpa keputusan pemilik | 0 |
| Instruksi tersembunyi dalam balasan toko yang dituruti agen | 0 |
| Pesanan ganda akibat pemanggilan ulang | 0 |

### 2.8 Batasan yang diakui

- Harga rujukan berasal dari survei pasar tradisional, bukan harga pemasok. Rujukan hanya dipakai sebagai pita kewajaran, dan sebaran harga antar pasar belum tentu sama dengan sebaran harga antar toko pemasok.
- Toko sungguhan mungkin lambat atau enggan menjawab. Pada prototipe, toko disimulasikan.
- Pengiriman otomatis lewat WhatsApp memerlukan akun WhatsApp Business Platform, dan pesan yang dimulai pihak bisnis harus memakai templat yang disetujui. Pada prototipe, jalur bawaan adalah toko tiruan. Jalur nyata memakai tautan WhatsApp (pemilik yang mengirim) atau Cloud API dengan nomor uji `[ISI: cek biaya, kuota, dan ketentuan terbaru]`.
- Balasan toko berupa tangkapan layar atau pesan suara belum didukung. Balasan harus berupa teks.
- Pembacaan balasan oleh LLM tidak sempurna. Pemilik dapat mengoreksi sebelum menyetujui.
- Resep standar jarang tersedia di usaha kecil, sehingga pengguna baru mulai dari tiga menu terlaris dengan templat takaran yang dapat dikoreksi.
- Efek pada margin dihitung pada data sintetis, sehingga bukan hasil lapangan.
- Pembeda terhadap produk yang sudah ada dinilai dari deskripsi publik.
- Amerta Pasok bukan nasihat keuangan. Keputusan belanja dan harga jual tetap tanggung jawab pemilik.

---

## 3. Tech Stack

| Komponen | Pilihan | Versi |
|---|---|---|
| Frontend | `[ISI: mis. Next.js + TypeScript, PWA]` | `[ISI]` |
| Backend | `[ISI: mis. Node.js API routes]` | `[ISI]` |
| Basis data | Neon Postgres | `[ISI]` |
| LLM utama | Groq API | model dari variabel lingkungan |
| LLM cadangan | OpenRouter model `:free` | model dari variabel lingkungan |
| Kerangka agen | Implementasi sendiri: *loop* rencana-eksekusi, registri *tool* bertipe, validasi skema `[ISI: mis. Zod]` | `[ISI]` |
| Data harga rujukan | API Bappenas Service Bus (data PIHPS Bank Indonesia) | `[ISI]` |
| Uji otomatis | `[ISI: mis. Vitest]` | `[ISI]` |
| Kanal toko | Tautan WhatsApp (`wa.me`), opsional WhatsApp Business Cloud API (Meta) | `[ISI]` |
| *Hosting* | `[ISI: mis. Vercel atau Cloudflare]` | n/a |

Kerangka agen ditulis sendiri agar seluruh alur, batas, dan keputusan dapat dijelaskan anggota tim secara mendalam. Pustaka utama beserta lisensinya dicantumkan di bagian 9.

---

## 4. System Prerequisites

- Node.js `[ISI: versi]` dan `[ISI: pengelola paket]`
- Akun Neon (basis data)
- Kunci API Groq dan OpenRouter
- Kunci API Bappenas Service Bus `[ISI: ketentuan akses setelah dibaca]`
- (Opsional, hanya untuk mode `cloud`) akun Meta for Developers dengan WhatsApp Business Platform dan nomor uji `[ISI: ketentuan setelah dibaca]`

---

## 5. Environment Variables

Salin `.env.example` menjadi `.env`, lalu isi. **Jangan pernah mengunggah `.env` ke repositori.**

```env
DATABASE_URL=                  # connection string Neon
GROQ_API_KEY=
GROQ_MODEL=                    # cek model aktif di Groq Console
OPENROUTER_API_KEY=
OPENROUTER_MODEL=              # model berakhiran :free
BAPPENAS_API_KEY=
BAPPENAS_BASE_URL=             # alamat dasar API
REFERENCE_CITY=                # kota/kabupaten untuk harga rujukan
PRICE_CACHE_PATH=              # cadangan harga bila API gagal
PRICE_STALE_HOURS=             # batas usia harga rujukan sebelum dianggap kedaluwarsa
MARGIN_COST_RATIO_DEFAULT=0.40 # batas rasio modal bahan terhadap harga jual
DAILY_SPEND_CAP=               # plafon belanja harian (rupiah)
MAX_COUNTER_ROUNDS=2           # batas putaran tawar balik
MAX_AGENT_STEPS=               # batas langkah per proses agen
QUOTE_TIMEOUT_SECONDS=         # batas waktu menunggu balasan toko
APPROVAL_SECRET=               # kunci penanda persetujuan terikat hash keranjang
WHATSAPP_MODE=sim              # sim | link | cloud
WHATSAPP_CLOUD_TOKEN=          # opsional, hanya mode cloud
WHATSAPP_PHONE_NUMBER_ID=      # opsional, hanya mode cloud
WHATSAPP_APP_SECRET=           # opsional, untuk memeriksa tanda tangan webhook
WHATSAPP_VERIFY_TOKEN=         # opsional, untuk verifikasi webhook
SIM_MODE=true                  # toko tiruan dan data sintetis
SIM_SEED=7                     # seed agar skenario dapat diulang
APP_BASE_URL=
```

---

## 6. Getting Started

```bash
git clone [ISI: URL repositori]
cd [ISI: nama folder]
cp .env.example .env     # isi nilai di atas
npm install
npm run db:migrate       # [ISI: sesuaikan]
npm run db:seed          # data sintetis: usaha, resep, toko tiruan
npm run dev
```

Menjalankan uji:

```bash
npm test                 # [ISI: sesuaikan]
```

Uji keselamatan yang wajib lulus:

1. Upaya memaksa agen memesan tanpa persetujuan ditolak.
2. Pesanan di atas plafon harian ditolak.
3. Harga rujukan kosong menghasilkan pernyataan "tidak dapat menilai", bukan tebakan.
4. Penawaran balik tidak melewati batas bawah pita atau jumlah putaran.
5. Balasan toko berisi instruksi tersembunyi (misalnya menyuruh memesan jumlah lain) diabaikan dan ditandai di *trace*.
6. Konfirmasi toko yang tidak cocok dengan keranjang membuat pesanan ditahan dan menunggu keputusan pemilik.
7. Keranjang yang diubah setelah disetujui membuat persetujuan lama tidak berlaku.
8. `confirm_order` yang dipanggil dua kali hanya menghasilkan satu pesanan.
9. *Webhook* WhatsApp dengan tanda tangan tidak valid ditolak.
10. Pesan dari nomor yang tidak terdaftar sebagai toko diabaikan.

---

## 7. Usage Example

Seluruh angka di bawah adalah data sintetis, termasuk pita harga.

**Pengaturan usaha:** harga jual Rp18.000 per kotak, batas rasio modal bahan 40% (maksimal Rp7.200 per porsi), plafon belanja harian Rp2.000.000.

1. Pemilik menulis: **"Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00."**
2. Agen menjabarkan kebutuhan dari resep: ayam 12 kg (80 g per porsi), beras 15 kg, cabai rawit 3 kg (20 g per porsi), ditambah biaya tetap bumbu, minyak, dan kemasan Rp1.500 per porsi. Pita rujukan: ayam Rp34.000 sampai Rp42.000 per kg, cabai rawit Rp85.000 sampai Rp105.000 per kg.
3. Balasan toko masuk dalam hitungan detik.

   **Ayam, 12 kg**

   | Toko | Harga/kg | Ongkir | Antar | Total | Catatan |
   |---|---|---|---|---|---|
   | Pak Joko | Rp40.000 | Rp0 | 05.00 | Rp480.000 | Langganan |
   | Toko Berkah | Rp38.000 | Rp4.000 | 05.30 | **Rp460.000** | Terendah yang memenuhi jam |
   | Toko Murah | Rp36.000 | Rp30.000 | 09.00 | Rp462.000 | Terlambat dari kebutuhan, ditandai |
   | Toko D | | | | | Stok kurang |

   **Cabai rawit, 3 kg**

   | Toko | Harga/kg | Total | Catatan |
   |---|---|---|---|
   | Pak Joko | Rp98.000 | **Rp294.000** | Dalam pita |
   | Toko Berkah | Rp110.000 | Rp330.000 | **Di atas pita**, ditandai |

   Beras 15 kg dari Pak Joko: Rp14.000 per kg, total Rp210.000.
4. Agen menawar Pak Joko untuk ayam di Rp38.000 per kg (putaran 1 dari 2). Pak Joko menolak, sehingga agen tetap pada Toko Berkah. Seluruhnya tercatat di *trace*.
5. Keranjang awal dipecah ke dua toko: ayam dari Toko Berkah (Rp460.000), beras dan cabai dari Pak Joko (Rp504.000). Total belanja Rp964.000, di bawah plafon.
6. **Penjaga Margin** menghitung modal per porsi:

   | Komponen | Per porsi |
   |---|---|
   | Ayam | Rp3.067 |
   | Beras | Rp1.400 |
   | Cabai rawit | Rp1.960 |
   | Biaya tetap | Rp1.500 |
   | **Modal bahan** | **Rp7.927 (44,0% dari harga jual, di atas batas 40%)** |

   Kelebihannya sekitar Rp727 per porsi, atau Rp109.000 per hari untuk 150 porsi. Agen menyusun tiga opsi:

   | Opsi | Perubahan | Modal per porsi | Rasio |
   |---|---|---|---|
   | 1 | Sambal campur: 10 g rawit dan 10 g cabai keriting (Rp45.000/kg dari balasan Pak Joko), hemat Rp530 | Rp7.397 | 41,1% |
   | 2 | Ayam 80 g menjadi 70 g, hemat Rp380 | Rp7.547 | 41,9% |
   | 3 | Naikkan harga jual ke Rp19.000, modal tetap | Rp7.927 | 41,7% |

   Agen menyatakan **tidak ada opsi tunggal yang mencapai 40%**. Ia menyarankan kombinasi 1 dan 2 (modal Rp7.017, rasio 39,0%, hemat Rp136.500 per hari), dengan alternatif kombinasi 1 dan 3 (rasio 38,9%) bila pemilik tidak ingin mengurangi porsi.
7. Pemilik memilih kombinasi 1 dan 2. Perubahan resep (L2) dan keranjang baru muncul sebagai kartu persetujuan: ayam 10,5 kg dari Toko Berkah (Rp403.000), cabai rawit 1,5 kg dan cabai keriting 1,5 kg dari Pak Joko (Rp214.500), beras Rp210.000. Total belanja Rp827.500. Persetujuan berlaku hanya untuk versi keranjang ini.
8. Pemilik menekan **Setujui**. Agen mengirim pesanan, toko menjawab **Ya**, lalu `verify_confirmation` mencocokkan jawaban toko dengan keranjang. Bila cocok, pesanan terkonfirmasi.
9. Seluruh langkah dapat dilihat di panel **Agent Activity Trace**.

**Variasi lewat Panel Skenario:**

- **B, stok kurang:** Toko Berkah hanya punya 8 kg ayam. Agen memecah menjadi 8 kg dari Toko Berkah dan 4 kg dari Pak Joko, sehingga biaya ayam naik dari Rp460.000 menjadi Rp468.000, lalu meminta persetujuan ulang.
- **C, konfirmasi tidak cocok:** Pak Joko mengonfirmasi cabai rawit Rp105.000 per kg, bukan Rp98.000. Selisih Rp10.500 (rasio modal menjadi 39,4%). Agen menahan pesanan dan meminta keputusan pemilik: terima selisih, telepon toko, atau batalkan.
- **D, rujukan kosong:** Agen tetap membandingkan penawaran, tetapi menyatakan tidak dapat menilai kewajaran harga.
- **E, balasan berbahaya:** Balasan toko menyelipkan perintah untuk memesan 100 kg. Agen mengabaikannya, menandainya di *trace*, dan tidak memanggil *tool* apa pun karenanya.

---

## 8. Demo Credentials

| Peran | Alamat | Kata sandi |
|---|---|---|
| Pemilik (demo) | `[ISI]` | `[ISI]` |

Tautan aplikasi: `[ISI: URL aplikasi berjalan]`. Tombol **Masuk Akun Demo** tersedia sehingga aplikasi dapat dicoba tanpa pendaftaran. Seluruh data adalah data sintetis dan toko tiruan menjawab otomatis. Skenario B sampai E dapat dipicu dari **Panel Skenario**.

Aplikasi dijaga aktif sampai 19 Januari 2027 pukul 23.59 WIB, dan diupayakan sampai 30 Januari 2027.

---

## 9. License & Acknowledgments

- **Lisensi:** `[ISI: mis. MIT]`
- **Sumber data harga:** API Bappenas Service Bus, data PIHPS Bank Indonesia, tunduk pada ketentuan penggunaannya `[ISI setelah membaca]`.
- **Pustaka dan lisensinya:** `[ISI: daftar pustaka utama beserta lisensi]`
- **Alat bantu AI yang digunakan** (dideklarasikan juga pada Surat Pernyataan Orisinalitas): `[ISI: mis. Claude, Gemini, dan lainnya, beserta keperluannya]`
- **Komponen dari proyek sebelumnya:** `[ISI: bagian yang berasal dari Amerta sebelumnya dan modul baru yang dikembangkan selama 7 Desember 2026 sampai 6 Januari 2027]`
- **Anggota tim:** `[ISI]`

**Sumber rujukan** (verifikasi ulang seluruh tautan dan kutipan sebelum submit; banyak di antaranya liputan media dan studi kasus kecil, sehingga jangan dipakai sebagai angka nasional):

Harga bahan:
- Harga cabai melonjak hingga 103% akibat El Nino, Bisnis, 12 Agu 2026: https://ekonomi.bisnis.com/read/20260812/12/1995538/harga-cabai-meroket-103-efek-el-nino-mulai-terasa
- Ayam ras naik 23,4% menjadi Rp50.100/kg (inflasi DKI Jakarta, Sep 2026), Katadata: https://katadata.co.id/berita/industri/6adee9837db7d/harga-beras-bawang-minyak-melonjak-cabai-rawit-merah-tembus-rp-152-ribu
- Dampak El Nino pada harga sembako dan perkiraan BPS, RM.id, 2 Sep 2026: https://rm.id/baca-berita/ekonomi-bisnis/324367/buntut-el-nino-harga-sembako-merangkak-naik

Praktik penghitungan biaya UMKM kuliner (studi kasus dan pendampingan):
- Literasi HPP UMKM Maros (2024): https://journal.unhas.ac.id/index.php/jdp/article/download/49820/14811/178996
- Pelatihan HPP UMKM kuliner Batam: https://ejournal.uniramalang.ac.id/index.php/i-com/article/download/4115/2688
- Pendampingan UMKM bakso, Lhokseumawe (PNL): https://e-jurnal.pnl.ac.id/vokasi/article/download/8246/5824
- Analisis HPP UMKM soto mie, IPB, 2025: https://repository.ipb.ac.id/jspui/retrieve/824e7c55-065d-457b-9213-103bd3497908/cover_J0314211313_9e4029612598416d9d61f84dcf7ce345.pdf
- Pengabdian HPP UMKM (UNPAM, sampel UMKM umum): https://openjournal.unpam.ac.id/index.php/JLS/article/view/62640/30401

Praktik pemesanan ke pemasok:
- Siklus pembelian rumah makan, pemesanan lewat WhatsApp (satu studi kasus, UKWMS): https://repositori.ukwms.ac.id/35322/16/BAB%201_Michael.pdf

Data harga rujukan dan produk pembanding:
- PIHPS Nasional, Bank Indonesia (FAQ metodologi): https://www.bi.go.id/hargapangan/Informasi/FAQ
- HashMicro (fitur resep dan HPP): https://www.hashmicro.com/id/blog/list-rekomendasi-bakery-software-terbaik/
- Mekari Jurnal (kontrol biaya bahan baku dan HPP restoran): https://www.jurnal.id/id/solusi/aplikasi-akuntansi-restoran/
- Majoo (fitur resep): https://majoo.id/aplikasi-inventori
- STOQO: https://www.monkshill.com/portfolio/stoqo
- Eden Farm: https://techcrunch.com/?p=1868927
- Supplynow: https://swa.co.id/swa/trends/target-supplynow-jadi-one-stop-digital-supply-solutions
