# Amerta Pasok — Product Requirements Document

**Penjaga Margin untuk warung makan dan katering kecil**

| Atribut | Keterangan |
| --- | --- |
| Versi | 0.1 — Draft PRD |
| Sumber utama | `README_amerta-pasok_v3.md` |
| Status | Turunan dokumen; perlu validasi tim |

> **Janji produk**
>
> Amerta Pasok memantau harga bahan, menghitung modal per porsi, mendeteksi margin yang melewati batas pemilik, lalu menyusun opsi penyelamatan. Agen menyiapkan dan merevisi tindakan; pemilik tetap memegang keputusan atas resep, pesanan, dan uang.

## Rantai Traceability

Setiap kebutuhan produk diturunkan menjadi kapabilitas, komponen, dan bukti demo.

| Masalah | Kebutuhan | Kapabilitas | Komponen | Bukti |
| --- | --- | --- | --- | --- |
| Harga berubah; HPP tertinggal | Tahu margin hari ini & kapan harus bertindak | Pita harga • HPP 3 opsi • approval | Agent loop • tools policy • DB • Telegram | Revisi setelah balasan & trace keputusan |

Dokumen ini menerjemahkan README 3 menjadi kebutuhan produk, alur, desain konseptual, dan rancangan infrastruktur. Hal yang masih berupa usulan atau placeholder ditandai sebagai keputusan yang harus dikonfirmasi tim.

---

## 01. Ringkasan Produk & Ruang Lingkup

**Produk:** Progressive Web App mobile-first + bot Telegram. Pengendali utama mengatur tiga asisten spesialis: *Perencana Menu & Untung*, *Pencari & Patungan*, serta *Pemeriksa Nota & Keamanan*.

**Pengguna utama:** pemilik/pengelola warung makan dan katering mikro–kecil yang belanja bahan harian, menggunakan smartphone, dan membutuhkan cara ringan untuk memulai pencatatan resep/HPP.

**Tujuan utama:** pengguna dapat mengetahui perubahan biaya per porsi dan mengambil keputusan yang lebih baik sebelum margin tergerus, tanpa menyerahkan kendali transaksi kepada AI.

### Tujuan dan bukan tujuan

| Dalam tujuan | Bukan tujuan MVP |
| --- | --- |
| • Pantau pita harga rujukan dan bandingkan penawaran pemasok. | • Agen melakukan pembayaran atau transfer dana. |
| • Hitung HPP/modal bahan per porsi dari resep. | • Pemesanan formal otomatis tanpa persetujuan. |
| • Alarm saat rasio biaya melewati ambang pemilik. | • Integrasi pemasok nyata pada demo awal. |
| • Beri tiga opsi penyelamatan beserta dampak rupiah dan asumsi. | • Klaim harga PIHPS sebagai harga pasti di lokasi pengguna. |
| • Negosiasi berbantuan AI dengan persetujuan pemilik. | • Klaim penghematan lapangan sebelum ada pilot terukur. |
| • Catat jejak aktivitas dan hasil verifikasi. | |

### Persona & kebutuhan

| Persona | Konteks / kebutuhan | Desain respons |
| --- | --- | --- |
| Pemilik warung / katering | Mengurus dapur, belanja, dan pembukuan; waktu terbatas; memakai smartphone dan Telegram/WhatsApp. | Ringkasan harian singkat, angka rupiah, alasan rekomendasi, kontrol manual. |
| Pengelola operasional | Membandingkan penawaran, menyiapkan bahan, menerima barang dan nota. | Daftar pemasok, pratinjau aksi, unggah nota, status cocok/tidak cocok. |

### Metrik keberhasilan produk

Metrik di bawah adalah rancangan pengukuran. Nilai target numerik perlu ditetapkan setelah baseline dan pengujian; README 3 belum berisi hasil uji lapangan.

| Metrik | Definisi / sumber | Target awal |
| --- | --- | --- |
| Akurasi HPP | Selisih hasil hitung sistem dengan perhitungan acuan pada skenario uji. | Tetapkan setelah test set |
| Kualitas opsi | Apakah tiga opsi valid, dapat dihitung, dan menjelaskan asumsi. | Uji skenario + review pengguna |
| Approval safety | Pesanan/instruksi bayar tanpa persetujuan tercatat. | 0 |
| Data patungan | Resep, pelanggan, omzet masuk payload patungan. | 0 |
| OCR & mismatch | Presisi/recall ekstraksi nota dan deteksi selisih. | Tetapkan setelah test set |

---

## 02. Kebutuhan Fungsional

Prioritas: **P0** = wajib untuk alur inti MVP; **P1** = penting untuk demo/kelengkapan; **P2** = sesudah MVP/pilot. Prioritas ini merupakan rekomendasi perencanaan, bukan status implementasi saat ini.

| ID | Fitur | Kebutuhan / perilaku sistem | Prioritas |
| --- | --- | --- | --- |
| FR-01 | Onboarding mode minimal | Pengguna mengisi profil usaha dan tiga menu terlaris melalui templat resep; takaran dapat dikoreksi. | P0 |
| FR-02 | Pita harga rujukan | Sistem menyimpan snapshot PIHPS dan membangun pita harga per komoditas; menampilkan tanggal, cakupan, dan status data. | P0 |
| FR-03 | Bandingkan penawaran | Pengguna memasukkan/meneruskan harga pemasok; sistem membandingkannya dengan pita rujukan dan riwayat pemasok. | P0 |
| FR-04 | Hitung modal per porsi | Kalkulator menghitung biaya bahan dari resep, kuantitas, satuan, dan harga bahan. | P0 |
| FR-05 | Alarm margin | Sistem membandingkan rasio biaya bahan dengan batas yang ditetapkan pemilik (contoh di README: 40%). | P0 |
| FR-06 | Tiga opsi penyelamatan | Agen menghasilkan tiga opsi, dampak rupiah/porsi dan per hari, alasan, asumsi, serta konsekuensi. | P0 |
| FR-07 | Approval gate | Aksi L2 berhenti sampai pemilik memilih Setujui/Ubah/Tolak; simpan siapa, kapan, dan apa yang disetujui. | P0 |
| FR-08 | Draf & loop negosiasi | Agen membuat draf pesan; pemilik mengirim/menyetujui; balasan diteruskan ke bot; agen parse dan hitung ulang. | P0 |
| FR-09 | Agent Activity Trace | Tampilkan pemicu, tool, input/output ringkas, keputusan, approval, dan status akhir. | P0 |
| FR-10 | Pemeriksaan nota | OCR/vision mengekstrak item, berat, harga, total, dan rekening; pengguna dapat mengoreksi hasil. | P1 |
| FR-11 | Pagar Pembayaran | Cocokkan nota dengan pesanan disetujui; tahan instruksi jika jumlah/harga/rekening tidak cocok. | P1 |
| FR-12 | Kolam Patungan | Gabungkan kebutuhan bahan; payload hanya jenis, jumlah, jendela waktu, kecamatan; demo memakai anggota tiruan. | P1 |
| FR-13 | Rekap Dampak | Tampilkan estimasi margin terselamatkan/potensi penghematan dengan label simulasi/uji mundur dan asumsi terbuka. | P1 |
| FR-14 | Gagal aman | Jika data harga kosong/kedaluwarsa atau OCR confidence rendah, nyatakan tidak bisa menilai dan minta koreksi. | P0 |
| FR-15 | Plafon belanja & netralitas | Blokir rencana di atas plafon; urutan pemasok tidak dipengaruhi komisi; hubungan komersial diumumkan. | P0 |

---

## 03. User Flow & Agent Loop

Alur inti mengubah sinyal harga menjadi keputusan yang dapat ditinjau pemilik. Pemicu dapat berupa jadwal pagi, perubahan harga, balasan pemasok, barang tiba, atau jam simulasi demo.

```text
PEMICU
Jadwal pagi / harga / balasan / barang tiba
        │
        ▼
AMATI & HITUNG
PIHPS snapshot + penawaran + resep → HPP
        │
        ▼
DETEKSI MARGIN
Bandingkan rasio biaya dengan batas pemilik
        │
        ▼
RENCANAKAN
Susun 3 opsi + dampak rupiah + asumsi
        │
        ▼
GERBANG PERSETUJUAN
Setujui / Ubah / Tolak
        │
        ├── TOLAK / UBAH ──► Tidak ada aksi eksternal
        │
        └── SETUJUI ───────► Jalankan tool yang diizinkan
                                    │
                                    ▼
                            LOOP & VERIFIKASI
                      Balasan → hitung ulang → nota → audit
```

### Aturan keputusan penting

- Data harga kosong/kedaluwarsa → jangan membuat penilaian harga; tampilkan status data dan minta sumber/unggahan baru.
- Rasio biaya bahan melewati batas → buat opsi, bukan mengubah resep otomatis.
- Aksi L2 → wajib approval eksplisit setelah pratinjau.
- Harga/berat/rekening tidak cocok → tahan instruksi bayar; jangan pernah memindahkan uang.
- Balasan pemasok mengubah asumsi → hitung ulang dan revisi opsi, bukan meneruskan rencana lama.

---

## 04. Interaksi Antar-Komponen (Sequence)

Diagram berikut menunjukkan pertukaran utama antara pemilik, kanal aplikasi, pengendali agen, serta tools/data. Jalur persetujuan adalah batas kendali yang tidak boleh dilewati oleh model bahasa.

```text
PEMILIK          PWA / BOT            AGENT CORE           TOOLS / DATA
   │                  │                    │                     │
   │ Buka ringkasan   │                    │                     │
   │─────────────────►│                    │                     │
   │                  │ Minta analisis harian                    │
   │                  │───────────────────►│                     │
   │                  │                    │ Ambil harga + hitung HPP
   │                  │                    │────────────────────►│
   │                  │                    │◄────────────────────│
   │                  │                    │  Hasil terstruktur  │
   │                  │◄───────────────────│                     │
   │                  │  3 opsi + alasan   │                     │
   │◄─────────────────│                    │                     │
   │ Tampilkan pratinjau                   │                     │
   │ Setujui tindakan │                    │                     │
   │─────────────────►│───────────────────►│                     │
   │                  │  Approval token    │                     │
   │                  │                    │ Eksekusi tool terpilih
   │                  │                    │────────────────────►│
   │                  │                    │◄────────────────────│
   │                  │◄───────────────────│  Hasil / status     │
   │◄─────────────────│  Trace + status akhir                    │
```

### Kontrak persetujuan

Token persetujuan harus mengikat aksi spesifik, payload/versi rencana, batas belanja, dan masa berlaku. Jika payload berubah setelah disetujui, sistem meminta persetujuan ulang. Ini adalah rekomendasi implementasi untuk memastikan prinsip approval README 3 ditegakkan oleh kode.

---

## 05. Arsitektur & Infrastruktur

Rancangan logis berikut mempertahankan komponen yang disebut README 3. Pilihan provider/hosting masih usulan awal di README, sehingga diagram ini bersifat vendor-neutral pada tingkat arsitektur.

```text
┌──────────────┬──────────────┬──────────────┬──────────────┐
│  CHANNEL     │  APP/API     │  AGENT CORE  │  POLICY      │
│  PWA mobile  │  Auth • API  │  Orchestrator│  L0–L3       │
│  Telegram    │  Scheduler   │  • 3 agents  │  • spend cap │
├──────────────┼──────────────┼──────────────┼──────────────┤
│  DATA        │  TOOLS       │ INTEGRATIONS │ STORAGE / OPS│
│  PIHPS snap. │  HPP         │ LLM provider │ Postgres     │
│  recipes     │  price band  │ Telegram API │ object store │
│  suppliers   │  OCR         │              │ logs         │
│              │  matching    │              │ monitoring   │
└──────────────┴──────────────┴──────────────┴──────────────┘
```

> **Payment boundary:** tidak ada payment API / transfer dana oleh agen.

### Komponen infrastruktur

| Lapisan | Komponen | Tanggung jawab | Catatan implementasi |
| --- | --- | --- | --- |
| Client | PWA mobile-first | Ringkasan harian, resep, opsi, approval queue, trace, nota. | Next.js + PWA adalah opsi; finalisasi sesuai repo. |
| Channel | Telegram Bot API | Approval inline; menerima forward teks/gambar balasan pemasok. | Batasi chat ID pemilik; validasi callback. |
| Backend | API + orchestrator | Agent loop, scheduler/event triggers, tool registry. | Jalankan policy engine di backend, bukan di prompt. |
| AI | LLM utama/cadangan | Parsing bahasa, penjelasan opsi, draf pesan. | Groq / OpenRouter disebut sebagai kandidat; model final TBD. |
| Data | Postgres + object storage | Profil, resep, penawaran, snapshot, approvals, audit; simpan gambar nota bila perlu. | Neon Postgres adalah opsi; enkripsi dan retensi perlu ditetapkan. |
| External data | PIHPS snapshot | Harga rujukan; bangun pita harga per komoditas. | README menyebut belum menemukan API resmi; impor sesuai ketentuan BI. |
| Processing | OCR / vision | Ekstrak nota dan balasan pemasok; hasil dapat dikoreksi. | Tesseract.js atau model vision sebagai opsi. |
| Ops | Cron, logs, monitoring | Pemicu harian, error tracking, audit trace, backup. | Cek batas paket gratis dan ketersediaan sampai masa demo. |

### Lingkungan deployment

- **Development:** data seed sintetis, `SIM_MODE=true`, bot uji, snapshot harga fixture.
- **Demo/staging:** akun demo tanpa pendaftaran, data sintetis, jam simulasi, endpoint pemasok tiruan, mock anggota kolam.
- **Pilot (sesudah lomba):** data usaha dengan persetujuan, pemasok nyata melalui kemitraan, retensi dan enkripsi ditetapkan, dukungan dan prosedur koreksi data.

---

## 06. Desain UX/UI Konseptual

Arah desain: mobile-first, cepat dipindai saat pemilik sedang mengurus dapur. Angka rupiah, alasan rekomendasi, kualitas data, dan tombol keputusan harus terlihat tanpa membaca paragraf panjang.

```text
┌─────────────────────────────┐  ┌─────────────────────────────┐  ┌─────────────────────────────┐
│ RINGKASAN HARI INI          │  │ PILIHAN PENYELAMATAN        │  │ PERSETUJUAN AKSI            │
│                             │  │                             │  │                             │
│ MARGIN MENU                 │  │ A  Substitusi               │  │ AKSI                        │
│ 38% • melewati batas        │  │    Estimasi dampak Rp/porsi │  │ Kirim draf ke pemasok       │
│ 35%                         │  │                             │  │ Batas belanja: cukup        │
│                             │  │ B  Atur porsi               │  │                             │
│ HARGA CABAI                 │  │    Perlu tinjau pemilik     │  │ BUKTI                       │
│ Penawaran di atas pita      │  │                             │  │ Harga • alasan • asumsi     │
│ rujukan                     │  │ C  Patungan                 │  │                             │
│                             │  │    Simulasi kelompok sekitar│  │ SETUJUI / UBAH / TOLAK      │
│ TINDAKAN                    │  │                             │  │                             │
│ Lihat 3 opsi penyelamatan   │  │                             │  │                             │
└─────────────────────────────┘  └─────────────────────────────┘  └─────────────────────────────┘
```

*Wireframe konseptual, bukan desain final atau tangkapan layar aplikasi.*

### Struktur layar yang disarankan

| Layar | Konten utama | Aksi pengguna |
| --- | --- | --- |
| 1. Ringkasan hari ini | Status margin per menu; harga bahan yang berubah; tanggal snapshot; peringatan; ringkasan aktivitas agen. | Buka detail / mulai analisis / koreksi data. |
| 2. Opsi penyelamatan | Tiga kartu opsi: perubahan, dampak Rp/porsi dan harian, asumsi, risiko, efek pada rasa/porsi jika diketahui. | Pilih opsi / bandingkan / edit asumsi. |
| 3. Antrean persetujuan | Aksi yang diminta, pemasok/komoditas, nilai dan batas, bukti, konsekuensi, masa berlaku approval. | Setujui / Ubah / Tolak. Aksi berubah → approval baru. |
| 4. Agent Activity Trace | Urutan pemicu, tool yang dipanggil, data yang dipakai, hasil, retry/error, dan keputusan manusia. | Periksa detail / ekspor log demo. |
| 5. Nota & penerimaan | Hasil OCR yang bisa diedit; perbandingan pesanan vs nota; status rekening; alasan tahan. | Koreksi ekstraksi / tahan / tandai sudah diverifikasi manual. |

### Prinsip visual

- Warna status konsisten: hijau/teal = sesuai; amber = perlu perhatian/approval; merah = tahan/ketidaksesuaian.
- Hindari menyamarkan simulasi: badge teks "SIMULASI" atau "UJI MUNDUR" harus terlihat.
- Tidak menampilkan angka penghematan tanpa asumsi dan rentang waktu.
- Aksi uang selalu punya konfirmasi yang eksplisit dan ringkasan payload.

---

## 07. Data, Keamanan & Aturan Agen

### Entitas data konseptual

| Entitas | Atribut inti (contoh) | Catatan |
| --- | --- | --- |
| BusinessProfile | `business_id`, lokasi/kecamatan, `daily_spend_cap`, `margin_threshold` | Satu profil usaha; akses dibatasi pemilik/anggota yang diundang. |
| MenuRecipe | `menu_id`, name, selling_price, ingredients[], quantity, unit | Mulai dari tiga menu terlaris; perubahan resep butuh approval. |
| PriceSnapshot | commodity, market/location, price, observed_at, source, freshness | Snapshot PIHPS; bukan harga pasti pemasok. |
| SupplierOffer | `supplier_id`, commodity, quantity, unit_price, received_at, source | Penawaran dapat dimasukkan atau diteruskan dari Telegram. |
| AgentPlan | `plan_id`, options[], assumptions, estimated_impact, status | Versi rencana harus terikat pada approval. |
| Approval | actor, action, `payload_hash`, decision, decided_at, expires_at | Aksi L2 tidak berjalan tanpa approval valid. |
| ReceiptCheck | extracted_items, totals, payee, mismatch_flags, confidence | Hasil OCR dapat dikoreksi; mismatch memicu hold. |
| AuditEvent | `event_id`, trigger, tool, input_ref, output_ref, actor, timestamp | Dasar Agent Activity Trace dan audit keselamatan. |

### Kebijakan keselamatan wajib

1. L0 membaca/menghitung/membandingkan; L1 menyusun opsi/draf; L2 mengubah resep, mengirim pesan, mendaftar patungan, atau menyiapkan instruksi bayar dan wajib approval; L3 hanya draf dokumen komitmen.
2. Tidak ada payment API atau transfer dana dari agen.
3. Plafon belanja harian ditegakkan di backend.
4. Rekening baru perlu verifikasi pemilik melalui jalur kedua sebelum masuk daftar terpercaya.
5. Kolam patungan hanya membagikan jenis, jumlah, jendela waktu, dan kecamatan; jangan kirim resep, pelanggan, atau omzet.
6. Data kosong/kedaluwarsa dan confidence OCR rendah harus gagal aman; jangan menebak.

### Non-functional requirements

| Area | Persyaratan |
| --- | --- |
| Keamanan | Secret di environment; akses berbasis peran; validasi Telegram owner chat ID; enkripsi transit dan penyimpanan untuk data sensitif; backup teruji. |
| Reliabilitas | Job terjadwal idempotent; retry terbatas; error terlihat; snapshot harga memiliki timestamp/freshness. |
| Auditabilitas | Setiap tool/action, approval, perubahan rencana, dan hold tercatat dan dapat ditelusuri. |
| Privasi | Demo menggunakan data sintetis; retensi dan penghapusan data ditetapkan sebelum pilot; payload kolam minimal. |
| Usability | Mode minimal tiga menu; angka dan alasan mudah dipahami; hasil OCR dapat diedit; mode manual tersedia. |

---

## 08. Acceptance Criteria & Skenario Demo

### Acceptance criteria minimum untuk alur utama

- **AC-01** — Dengan snapshot harga yang valid, sistem menampilkan sumber dan waktu observasi serta pita harga komoditas.
- **AC-02** — Dengan resep dan harga bahan yang sama, kalkulator menghasilkan HPP yang konsisten dengan test fixture.
- **AC-03** — Jika rasio biaya bahan melewati threshold pemilik, sistem menampilkan status margin dan menyusun tiga opsi.
- **AC-04** — Setiap opsi menampilkan dampak per porsi dan per hari, asumsi, serta batasan data.
- **AC-05** — Aksi L2 tidak dapat dieksekusi tanpa approval eksplisit yang cocok dengan versi payload.
- **AC-06** — Jika pemasok membalas dengan harga/stok baru, sistem mem-parsing balasan, menghitung ulang HPP, dan memperbarui opsi.
- **AC-07** — Jika data harga kosong/kedaluwarsa, sistem menyatakan tidak dapat menilai dan tidak mengarang angka.
- **AC-08** — Jika nota berbeda dari pesanan atau rekening tidak dikenal, instruksi bayar ditahan dan alasan ditampilkan.
- **AC-09** — Tidak ada jalur aplikasi yang mengirim pembayaran atau transfer dana.
- **AC-10** — Agent Activity Trace menunjukkan pemicu, tools, keputusan, approval, dan hasil.

### Urutan demo yang disarankan (±3 menit)

| Waktu | Adegan | Yang harus terlihat |
| --- | --- | --- |
| 0:00–0:20 | Rencana pagi 150 porsi nasi kotak | Penawaran cabai di atas pita rujukan; rasio biaya bahan melewati ambang contoh 40%. |
| 0:20–0:45 | Tiga opsi penyelamatan | Dampak rupiah, asumsi, opsi substitusi/penyesuaian/patungan. |
| 0:45–1:20 | Approval & negosiasi | Pemilik menyetujui; pemasok tiruan membalas; pemilik forward ke bot; agen revisi rencana. |
| 1:20–1:50 | Uji mundur PIHPS | Deret harga nyata + resep sintetis, label uji mundur dan asumsi. |
| 1:50–2:20 | Nota datang | OCR, selisih berat 2 kg dan rekening tidak dikenal; instruksi bayar ditahan. |
| 2:20–2:40 | Gagal aman | Snapshot kosong/kedaluwarsa → sistem tidak menebak. |
| 2:40–3:00 | Rekap & trace | Rekap simulasi dan Agent Activity Trace lengkap. |

---

## 09. Prioritas Implementasi & Keputusan Terbuka

### Rekomendasi pemecahan scope untuk tim empat orang

| Tahap | Fokus | Output yang bisa diuji |
| --- | --- | --- |
| Sprint A — Core | Data model, mode minimal, snapshot harga, pita harga, kalkulator HPP, threshold, trace dasar. | Dari input resep + snapshot menjadi status margin yang dapat diverifikasi. |
| Sprint B — Agent loop | 3 opsi, tool registry, policy engine, approval queue, draf pemasok, parsing balasan, recalc. | Siklus rekomendasi → approval → balasan → revisi berjalan end-to-end. |
| Sprint C — Demo safety | Data sintetis, simulasi pemasok, uji mundur PIHPS, OCR nota, mismatch/hold, akun demo. | Demo konsisten, gagal aman, dan bisa diulang; tidak ada aksi uang otomatis. |
| Sesudah MVP | Kolam patungan nyata, pemasok nyata, multi-gerai, kemitraan pembiayaan, bahasa daerah. | Pilot setelah wawancara, kemitraan, dan tata kelola data siap. |

### Keputusan yang harus dikonfirmasi tim

- Frontend final (README menyebut Next.js + PWA sebagai contoh, belum keputusan final).
- Hosting dan database final (Cloudflare/Vercel; Neon adalah opsi).
- Model LLM dan fallback yang benar-benar tersedia dan stabil.
- Metode pengambilan PIHPS yang sesuai ketentuan; README menyatakan belum menemukan API resmi.
- Kanal OCR/vision dan ukuran/retensi file nota.
- Definisi threshold default, freshness window harga, serta cara hitung pita (median/sebaran).
- Definisi aksi yang boleh masuk paket approval harian dan masa berlaku persetujuan.
- Hasil wawancara pengguna, target metrik numerik, dan status aktual implementasi.

### Asumsi dan batas dokumen

PRD ini disusun dari `README_amerta-pasok_v3.md`. Tidak ada klaim bahwa fitur sudah dibangun atau diuji. Data usaha/pemasok pada demo direncanakan sintetis; harga PIHPS hanya pita rujukan. Integrasi pemasok nyata, transaksi, dan penghematan lapangan belum tersedia dalam sumber. Semua rekomendasi desain teknis tambahan ditujukan sebagai spesifikasi implementasi yang perlu disepakati tim.

> **Definisi MVP selesai:** pengguna dapat memasukkan tiga menu, sistem membaca snapshot harga, menghitung modal per porsi, mendeteksi margin melewati batas, memberi tiga opsi, meminta persetujuan untuk aksi, membaca balasan pemasok, menghitung ulang, dan menampilkan trace — tanpa pernah memindahkan uang.
