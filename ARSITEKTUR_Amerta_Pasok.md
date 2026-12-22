# Arsitektur Teknis — Amerta Pasok

**Aplikasi native iOS & Android (Flutter) + backend agen + bot Telegram**

| Atribut | Nilai |
| --- | --- |
| Versi | 1.0 — Arsitektur awal |
| Turunan dari | `PRD_Amerta_Pasok_README3.md` |
| Keputusan klien | **Native mobile (iOS + Android), Flutter** |
| Status | Desain default; siap dijadikan acuan implementasi |

> **Delta terhadap PRD.** PRD memilih *PWA mobile-first*. Keputusan tim sekarang **native Flutter**. Konsekuensinya: distribusi lewat App Store/Play Store (atau TestFlight/internal track saat demo), push notification wajib FCM/APNs, dan handoff dari Telegram memakai deep link. Backend, data model, policy, dan alur agen **tidak berubah** — hanya lapisan client yang diganti.

> **Soal "tanpa bug".** Tidak ada arsitektur yang bisa menjamin nol bug. Yang bisa dijamin secara struktural adalah **kelas bug tertentu tidak mungkin terjadi**: uang tidak pernah dihitung dengan float, approval tidak bisa dipakai dua kali, plafon belanja tidak bisa ditembus, LLM tidak pernah memegang aritmetika, dan tidak ada jalur kode pembayaran. Itulah tujuan desain di bawah.

---

## 1. Ringkasan Keputusan

| Lapisan | Pilihan default | Alasan singkat |
| --- | --- | --- |
| Mobile | **Flutter (Dart 3)** — iOS + Android | Satu basis kode, performa native, ekosistem matang |
| State & navigasi | **Riverpod + go_router** | Testable, tanpa `BuildContext` di logic, deep link native |
| Networking | **dio + retrofit + freezed** | Interceptor, retry, tipe aman |
| Local cache | **Drift (SQLite)** | Relasional, cocok untuk resep/snapshot, query offline |
| Secure storage | **flutter_secure_storage** | Token di Keychain/Keystore |
| Push | **Firebase Cloud Messaging (FCM/APNs)** | Satu API untuk dua OS |
| Backend | **Python 3.12 + FastAPI** | Pydantic untuk structured output LLM, ekosistem AI/OCR terbaik |
| Database | **PostgreSQL 16 (Supabase, region Singapore)** | Relasional, transaksi, JSONB untuk payload rencana |
| Auth | **Supabase Auth (JWT)** | OTP email/telepon, refresh rotation, hemat waktu |
| Object storage | **Supabase Storage (private bucket)** | Foto nota, signed URL |
| Queue & cron | **Redis (Upstash) + ARQ worker** | Job harian, OCR async, retry terkontrol |
| LLM | **LiteLLM router**: Groq (teks) + Gemini Flash (vision) + OpenRouter fallback | Murah, cepat, bisa ganti model tanpa ubah kode |
| OCR nota | **Gemini vision structured output** + koreksi manual | Nota Indonesia sulit untuk Tesseract murni |
| Telegram | **python-telegram-bot v21, webhook** | Approval inline, forward balasan pemasok |
| Observability | **Sentry + structured logs + uptime monitor** | Error tracking dua sisi, trace per `plan_id` |
| CI/CD | **GitHub Actions + Fastlane** | Build iOS butuh runner macOS |
| Hosting API | **Fly.io region `sin`** | Latency rendah ke Indonesia, Docker, murah |

---

## 2. Diagram Arsitektur

```text
┌──────────────────────────────┐        ┌──────────────────────────────┐
│  iOS App (Flutter)           │        │  Android App (Flutter)       │
│  Riverpod · go_router        │        │  Riverpod · go_router        │
│  Drift cache · Secure store  │        │  Drift cache · Secure store  │
└──────────────┬───────────────┘        └──────────────┬───────────────┘
               │  HTTPS / REST + JWT                   │
               └───────────────────┬───────────────────┘
                                   ▼
                    ┌──────────────────────────────┐
                    │  Cloudflare (DNS/WAF, opsional)
                    └──────────────┬───────────────┘
                                   ▼
        ┌──────────────────────────────────────────────────────┐
        │  FastAPI  (Fly.io · Singapore)                       │
        │  ┌────────────────┐  ┌────────────────────────────┐  │
        │  │ REST API       │  │ Agent Orchestrator         │  │
        │  │ Auth guard     │  │ tool registry · planner    │  │
        │  │ Rate limit     │  │ LiteLLM router             │  │
        │  └────────────────┘  └────────────────────────────┘  │
        │  ┌────────────────┐  ┌────────────────────────────┐  │
        │  │ Policy Engine  │  │ HPP Calculator (pure)      │  │
        │  │ L0–L3 · cap    │  │ unit conversion · rounding │  │
        │  └────────────────┘  └────────────────────────────┘  │
        │  ┌────────────────┐  ┌────────────────────────────┐  │
        │  │ Telegram       │  │ OCR / Receipt Service      │  │
        │  │ webhook        │  │ extract · match · hold     │  │
        │  └────────────────┘  └────────────────────────────┘  │
        └───────┬───────────────┬───────────────┬──────────────┘
                │               │               │
                ▼               ▼               ▼
        ┌──────────────┐ ┌──────────────┐ ┌──────────────────┐
        │ PostgreSQL   │ │ Redis/Upstash│ │ Object Storage   │
        │ (Supabase)   │ │ queue + cron │ │ (nota, export)   │
        └──────────────┘ └──────────────┘ └──────────────────┘
                │
                ▼
        ┌──────────────────────────────────────────────────────┐
        │  Integrasi eksternal                                 │
        │  Groq · Gemini · OpenRouter · Telegram Bot API ·     │
        │  PIHPS snapshot ingestion · FCM/APNs                 │
        └──────────────────────────────────────────────────────┘
```

**Batas keras:** tidak ada payment API, tidak ada SDK transfer dana, dan tidak ada endpoint yang memindahkan uang. Semua aksi bernilai uang berhenti di *approval gate*.

---

## 3. Struktur Repository (monorepo)

```text
amerta-pasok/
├─ apps/
│  ├─ mobile/                  # Flutter (iOS + Android)
│  │  ├─ lib/
│  │  │  ├─ core/              # config, router, theme, error, result
│  │  │  ├─ data/              # api client, dto, repository, drift
│  │  │  ├─ features/
│  │  │  │  ├─ onboarding/
│  │  │  │  ├─ home/           # ringkasan hari ini
│  │  │  │  ├─ menus/          # resep + HPP
│  │  │  │  ├─ options/        # 3 opsi penyelamatan
│  │  │  │  ├─ approvals/      # antrean persetujuan
│  │  │  │  ├─ trace/          # agent activity trace
│  │  │  │  ├─ receipts/       # nota & penerimaan
│  │  │  │  └─ settings/
│  │  │  └─ main.dart
│  │  ├─ test/                 # unit + widget + golden
│  │  └─ integration_test/
│  └─ api/                     # FastAPI
│     ├─ app/
│     │  ├─ api/v1/            # routers
│     │  ├─ core/              # config, security, logging
│     │  ├─ domain/            # entities, value objects
│     │  ├─ services/          # hpp, policy, approval, ocr, agent
│     │  ├─ integrations/      # llm, telegram, pihps, fcm
│     │  ├─ models/            # SQLAlchemy
│     │  └─ workers/           # ARQ jobs
│     ├─ alembic/
│     └─ tests/
├─ packages/
│  ├─ openapi/                 # spec + generated Dart client
│  └─ fixtures/                # test set HPP, nota, skenario demo
├─ infra/
│  ├─ docker/
│  ├─ fly/
│  └─ supabase/
└─ docs/
```

Prinsip: **kontrak dulu**. `packages/openapi/openapi.yaml` adalah sumber kebenaran; client Dart di-generate, sehingga perubahan API yang merusak akan gagal di CI, bukan di tangan pengguna.

---

## 4. Stack Mobile (Flutter)

### 4.1 Dependensi inti

| Kebutuhan | Package | Catatan |
| --- | --- | --- |
| State management | `flutter_riverpod`, `riverpod_annotation` | Provider per-fitur, mudah di-mock |
| Routing & deep link | `go_router` | `amertapasok://` + universal link |
| HTTP | `dio`, `retrofit` | Auth interceptor, timeout, retry terbatas |
| Model | `freezed`, `json_serializable` | Immutable, union state |
| Local DB | `drift`, `sqlite3_flutter_libs` | Cache read-only + antrean mutasi |
| Secure storage | `flutter_secure_storage` | Refresh token |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | Deep link dari notifikasi |
| Chart | `fl_chart` | Pita harga & tren |
| Kamera/nota | `image_picker`, `flutter_image_compress` | Kompres sebelum upload |
| Format uang | `intl` (`NumberFormat.currency(locale: 'id_ID')`) | Tampilan saja, bukan perhitungan |
| Error | `sentry_flutter` | Release health |
| Biometrik (opsional) | `local_auth` | Kunci aplikasi |
| Testing | `flutter_test`, `integration_test`, `golden_toolkit`, `mocktail` | Unit, widget, golden, E2E |

### 4.2 Aturan arsitektur mobile

1. **Feature-first**, bukan layer-first. Setiap fitur punya `data/`, `domain/`, `presentation/`.
2. **Repository pattern**: UI tidak pernah memanggil `dio` langsung.
3. **Result type** (`Result<T, AppError>`), bukan `try/catch` bertebaran.
4. **Tidak ada perhitungan uang di Flutter.** HPP, dampak opsi, dan total selalu dari backend. Flutter hanya memformat.
5. **Offline read-only untuk data uang.** Approval dan eksekusi wajib online.
6. **Idempotency key** dibuat di client (UUID v7) untuk setiap mutasi yang diantrekan.

### 4.3 Desain UI default

- **Material 3**, `ColorScheme.fromSeed(seedColor: #0F766E)` (teal).
- Status konsisten: `#16A34A` sesuai, `#D97706` perlu perhatian/approval, `#DC2626` tahan/mismatch.
- Tipografi: `Inter`/`Plus Jakarta Sans`, skala 12/14/16/20/28.
- Spacing 4/8/12/16/24; radius 12; elevation minimal.
- Komponen wajib:
  - `MoneyText` — format Rupiah, tabular figures, tanpa desimal.
  - `StatusChip` — sesuai / perhatian / tahan.
  - `ConfidenceBadge` — untuk OCR.
  - `SimulationBadge` — "SIMULASI" / "UJI MUNDUR" selalu terlihat.
  - `ApprovalSheet` — ringkasan payload + tombol Setujui/Ubah/Tolak.
  - `StaleDataBanner` — saat snapshot kedaluwarsa.
- Lima layar mengikuti PRD: Ringkasan, Opsi, Antrean Persetujuan, Trace, Nota.

---

## 5. Model Data (PostgreSQL)

Semua nominal uang: `BIGINT` **rupiah bulat**. Kuantitas: `NUMERIC(12,3)`. Waktu: `TIMESTAMPTZ` (UTC), ditampilkan `Asia/Jakarta`.

```sql
-- Identitas & usaha
users(id UUID PK, supabase_uid TEXT UNIQUE, name, phone, created_at)
businesses(id UUID PK, name, district, city,
           daily_spend_cap_idr BIGINT NOT NULL,
           margin_threshold_bp INT NOT NULL DEFAULT 4000,  -- 4000 = 40%
           timezone TEXT NOT NULL DEFAULT 'Asia/Jakarta')
business_members(business_id, user_id, role TEXT CHECK (role IN ('owner','operator')),
                 PRIMARY KEY (business_id, user_id))

-- Bahan & resep
commodities(id UUID PK, slug UNIQUE, name, base_unit TEXT CHECK (base_unit IN ('g','ml','pcs')), category)
unit_conversions(commodity_id, from_unit, to_base_factor NUMERIC(18,6),
                 PRIMARY KEY (commodity_id, from_unit))
menus(id UUID PK, business_id, name, selling_price_idr BIGINT, is_active BOOL)
menu_ingredients(id UUID PK, menu_id, commodity_id,
                 qty NUMERIC(12,3), unit TEXT,
                 UNIQUE (menu_id, commodity_id, unit))

-- Harga & pemasok
price_snapshots(id UUID PK, commodity_id, region_code,
                price_idr BIGINT, observed_at TIMESTAMPTZ,
                source TEXT, freshness_hours INT, raw_ref TEXT)
suppliers(id UUID PK, business_id, name, phone,
          payee_account_ref TEXT, is_verified BOOL DEFAULT FALSE)
supplier_offers(id UUID PK, business_id, supplier_id, commodity_id,
                qty NUMERIC(12,3), unit, unit_price_idr BIGINT,
                received_at TIMESTAMPTZ,
                source TEXT CHECK (source IN ('app','telegram')), raw_ref TEXT)

-- Rencana & approval
agent_plans(id UUID PK, business_id, trigger TEXT,
            status TEXT CHECK (status IN ('draft','awaiting_approval','approved',
              'executing','done','rejected','superseded','expired')),
            payload JSONB NOT NULL, payload_hash CHAR(64) NOT NULL,
            estimated_impact JSONB, created_at, updated_at)
plan_options(id UUID PK, plan_id, code TEXT CHECK (code IN ('A','B','C')),
             title, impact_per_portion_idr BIGINT, impact_per_day_idr BIGINT,
             assumptions JSONB, risks JSONB)
approvals(id UUID PK, plan_id, option_id, actor_user_id,
          payload_hash CHAR(64) NOT NULL,
          decision TEXT CHECK (decision IN ('approve','change','reject')),
          token_hash CHAR(64) NOT NULL,
          expires_at TIMESTAMPTZ NOT NULL, consumed_at TIMESTAMPTZ NULL,
          idempotency_key TEXT NOT NULL,
          UNIQUE (idempotency_key))

-- Nota & audit
receipts(id UUID PK, business_id, order_ref,
         object_key TEXT, ocr_status TEXT, confidence NUMERIC(4,3),
         extracted JSONB, mismatch_flags JSONB,
         state TEXT CHECK (state IN ('uploaded','extracted','needs_review','verified','held')))
receipt_items(id UUID PK, receipt_id, name_raw, commodity_id NULL,
              qty NUMERIC(12,3), unit, unit_price_idr BIGINT, total_idr BIGINT)
audit_events(id UUID PK, business_id, actor_user_id NULL,
             event_type, entity, entity_id, input_ref, output_ref,
             meta JSONB, created_at)

-- Integrasi
telegram_bindings(id UUID PK, business_id, user_id, chat_id BIGINT UNIQUE,
                  verified_at TIMESTAMPTZ)
device_tokens(id UUID PK, user_id, platform TEXT, token TEXT UNIQUE, updated_at)
jobs(id UUID PK, name, idempotency_key TEXT UNIQUE, status,
     locked_until TIMESTAMPTZ, attempts INT, last_error TEXT)
```

**Indeks wajib:** `price_snapshots(commodity_id, region_code, observed_at DESC)`, `agent_plans(business_id, status)`, `audit_events(business_id, created_at DESC)`, `receipts(business_id, state)`.

### 5.1 Aturan uang (anti-bug aritmetika)

1. Uang **selalu** `BIGINT` rupiah. Tidak ada `float`, tidak ada `DOUBLE`.
2. Kuantitas desimal memakai `NUMERIC`/`Decimal`; konversi ke **base unit** (`g`/`ml`/`pcs`) sebelum dikalikan harga.
3. Pembulatan hanya **satu kali**, di akhir, ke rupiah terdekat. Nilai antara disimpan penuh.
4. Rumus HPP adalah fungsi murni:
   `hpp = Σ (qty_base × price_per_base)` lalu `hpp_per_porsi = hpp / portions`.
5. LLM **tidak pernah** menghitung angka. LLM hanya memilih opsi dan menulis alasan; angka berasal dari kalkulator.
6. Setiap angka yang tampil membawa `assumptions` dan `computed_at`.

---

## 6. Kontrak API (v1)

REST + OpenAPI 3.1. Semua endpoint butuh `Authorization: Bearer <JWT>` kecuali webhook internal.

| Method | Path | Fungsi |
| --- | --- | --- |
| `GET` | `/v1/me` | Profil + peran + `business_id` |
| `PUT` | `/v1/business` | Profil usaha, plafon, threshold |
| `GET/POST/PATCH` | `/v1/menus` | Resep & harga jual |
| `GET` | `/v1/prices/band?commodity=&region=` | Pita harga + freshness |
| `POST` | `/v1/offers` | Input/forward penawaran pemasok |
| `POST` | `/v1/analysis/daily` | Jalankan loop → status margin + rencana 3 opsi |
| `GET` | `/v1/plans/{id}` | Detail rencana + opsi + asumsi |
| `POST` | `/v1/plans/{id}/approve` | Setujui/Ubah/Tolak (mengikat `payload_hash`) |
| `POST` | `/v1/approvals/{id}/execute` | Eksekusi tool L2 (single-use) |
| `POST` | `/v1/receipts/upload-url` | Presigned URL upload nota |
| `POST` | `/v1/receipts` | Daftarkan nota → OCR async |
| `PATCH` | `/v1/receipts/{id}/items` | Koreksi hasil OCR |
| `POST` | `/v1/receipts/{id}/verify` | Verifikasi / tahan |
| `GET` | `/v1/trace?plan_id=` | Agent Activity Trace |
| `POST` | `/v1/telegram/bind` | Kode binding ke bot |
| `POST` | `/v1/devices` | Daftarkan token FCM |
| `POST` | `/internal/jobs/{name}` | Cron (HMAC signature) |
| `POST` | `/internal/telegram/webhook` | Telegram (secret header) |

**Aturan kontrak:**
- Semua error memakai format `{code, message, details, request_id}` dengan `code` stabil (`DATA_STALE`, `APPROVAL_EXPIRED`, `PAYLOAD_CHANGED`, `SPEND_CAP_EXCEEDED`, `OCR_LOW_CONFIDENCE`, `RECEIPT_MISMATCH`).
- Semua mutasi menerima `Idempotency-Key`; server menyimpan hasilnya minimal 24 jam.
- Versi pecah via path (`/v1`), bukan header.

---

## 7. Agent Loop & Policy Engine

### 7.1 Tool registry

Setiap tool mendeklarasikan level, skema input (Pydantic), dan efek samping.

| Tool | Level | Efek samping |
| --- | --- | --- |
| `get_price_band` | L0 | tidak ada |
| `calculate_hpp` | L0 | tidak ada |
| `get_supplier_history` | L0 | tidak ada |
| `draft_options` | L1 | tidak ada (draf) |
| `draft_supplier_message` | L1 | tidak ada (draf) |
| `send_supplier_message` | L2 | keluar ke Telegram (butuh approval) |
| `change_recipe` | L2 | ubah resep (butuh approval) |
| `join_pool` | L2 | daftar patungan (butuh approval) |
| `prepare_payment_instruction` | L2 | dokumen instruksi, **bukan** pembayaran |
| `extract_receipt` | L0 | baca gambar |
| `match_receipt` | L0 | hitung selisih |
| `sign_commitment_doc` | L3 | draf komitmen (butuh approval) |

### 7.2 Alur eksekusi (wajib transaksional)

```text
POST /plans/{id}/approve
  BEGIN
    SELECT plan FOR UPDATE
    assert plan.status == 'awaiting_approval'
    assert sha256(canonical(plan.payload)) == plan.payload_hash
    assert option belongs to plan
    INSERT approval (decision, payload_hash, expires_at = now + 24h)
    UPDATE plan SET status = 'approved'
  COMMIT
  return { approval_id, approval_token }   # token = HMAC(...)

POST /approvals/{id}/execute
  BEGIN
    SELECT approval FOR UPDATE
    assert approval.consumed_at IS NULL and now < expires_at
    assert HMAC_verify(token, approval) == true
    assert sha256(canonical(current_plan.payload)) == approval.payload_hash
    assert policy.authorize(tool, context) == true
    execute tool (idempotency_key unik)
    UPDATE approval SET consumed_at = now()
    INSERT audit_event
  COMMIT
```

**Payload berubah setelah approval → `PAYLOAD_CHANGED`, approval lama `superseded`, wajib approval baru.** Ini menutup celah "setujui murah, eksekusi mahal".

### 7.3 Policy engine (di backend, bukan di prompt)

```python
def authorize(action: Action, ctx: Context) -> Decision:
    if action.level == L3 and not ctx.owner:            deny("OWNER_ONLY")
    if action.level == L2 and not ctx.valid_approval:   deny("APPROVAL_REQUIRED")
    if action.spend_idr:
        with advisory_lock(f"cap:{ctx.business_id}"):
            spent = sum_approved_and_executed_today(ctx.business_id)  # Asia/Jakarta
            if spent + action.spend_idr > ctx.daily_spend_cap_idr:
                deny("SPEND_CAP_EXCEEDED")
    if action.payee and not ctx.payee_verified:          deny("PAYEE_UNVERIFIED")
    if action.requires_fresh_price and ctx.price_stale:  deny("DATA_STALE")
    return allow()
```

Plafon dihitung dari aksi **approved + executed** pada hari kalender Jakarta, di dalam transaksi dengan *advisory lock* per usaha.

### 7.4 LLM

- Router **LiteLLM**: Groq untuk parsing/teks cepat, Gemini Flash untuk vision, OpenRouter sebagai fallback.
- Semua output LLM **wajib** lolos JSON Schema (Pydantic). Gagal parse → retry 1× → fallback model → jika tetap gagal, jawaban deterministik "tidak bisa menilai" + minta koreksi.
- Prompt tidak pernah berisi instruksi otorisasi. Model tidak punya akses DB langsung.
- Timeout 15 detik; biaya per request dicatat.

---

## 8. HPP & Pita Harga

```python
def hpp_per_portion(menu, portions, price_lookup):
    total = Decimal(0)
    for ing in menu.ingredients:
        qty_base = ing.qty * unit_to_base(ing.commodity_id, ing.unit)
        price_base = price_lookup(ing.commodity_id)          # rupiah per base unit
        total += qty_base * price_base
    return (total / portions).quantize(Decimal("1"), ROUND_HALF_UP)
```

- `price_lookup` hanya memakai snapshot dengan `freshness_hours <= threshold` (default 48 jam). Jika tidak ada → `DATA_STALE`, bukan menebak.
- Pita harga: ambil snapshot 30 hari terakhir untuk `commodity + region`; butuh minimal 5 sampel; hitung `p25`, `median`, `p75`; status `di bawah` / `dalam` / `di atas` pita.
- Rasio biaya = `hpp_per_portion / selling_price`. Bandingkan dengan `margin_threshold_bp`.
- Uji properti (Hypothesis): biaya tidak negatif, scaling linear terhadap kuantitas, konversi unit bolak-balik konsisten, pembulatan idempoten.

---

## 9. OCR Nota & Pagar Pembayaran

```text
Upload (presigned) → queue → Gemini vision (JSON schema)
   → confidence per field
   → jika confidence < 0.85  → NEEDS_REVIEW (UI koreksi)
   → match ke order:
        selisih qty > toleransi        → HOLD
        harga satuan ≠ approved        → HOLD
        rekening ≠ payee terverifikasi → HOLD
   → VERIFIED / HELD + alasan
```

- Skema ekstraksi: `items[{name_raw, commodity_guess, qty, unit, unit_price_idr, total_idr}]`, `totals`, `payee`, `confidence`.
- Gambar di-re-encode server-side, EXIF di-strip, ukuran maks 10 MB, retensi 90 hari.
- **Tidak ada** tombol "bayar". Status `VERIFIED` hanya berarti "nota cocok"; instruksi bayar tetap dokumen, bukan transaksi.

---

## 10. Telegram Integration

- Webhook dengan header `X-Telegram-Bot-Api-Secret-Token`; tolak jika tidak cocok.
- Binding: `/start <kode>` → kode 6 digit TTL 10 menit, sekali pakai → simpan `chat_id` + `business_id`.
- `callback_data` = opaque `approval_id` + nonce, ditandatangani HMAC; validasi chat_id pemilik, expiry, dan single-use.
- Forward teks/gambar pemasok → simpan mentah → parse → hitung ulang → kirim push ke app → tampilkan di Trace.
- Balasan approval di Telegram memanggil endpoint yang sama dengan app; **satu jalur otorisasi**, bukan dua implementasi.
- Deep link `amertapasok://plan/{id}` untuk buka detail di app.

---

## 11. Ingestion PIHPS

- Job harian (ARQ cron) menarik snapshot → simpan `raw_ref` + baris ternormalisasi.
- Mapping nama komoditas → `commodities.slug` (tabel + review manual).
- Hitung `freshness_hours`; jika gagal, snapshot lama ditandai `stale`, UI menampilkan banner.
- Demo memakai fixture CSV/JSON sintetis; integrasi nyata menunggu kepastian ketentuan BI (PRD: belum ada API resmi).
- Sistem **tidak pernah** mengklaim harga PIHPS sebagai harga pasti di lokasi pengguna.

---

## 12. Offline, Sync, dan Push

**Offline (read-only untuk data uang):**
- Drift menyimpan: menu, snapshot terbaru, rencana, trace, profil.
- Setiap data punya `cached_at`; jika melewati ambang, tampil `StaleDataBanner`.
- Mutasi non-uang (penawaran, koreksi nota) masuk antrean dengan UUID idempotency; dikirim saat online.
- Approval/eksekusi **dinonaktifkan** saat offline — keputusan uang tidak boleh diantrekan.

**Push (FCM + APNs):**
| Event | Aksi |
| --- | --- |
| `margin_alert` | buka layar Opsi |
| `approval_requested` | buka ApprovalSheet |
| `supplier_reply` | buka Trace/rencana |
| `receipt_hold` | buka Nota |
| `plan_ready` | buka Ringkasan |

Token didaftarkan ke `device_tokens`; kirim per-user, bukan topic global.

---

## 13. Keamanan & Privasi

| Area | Kontrol |
| --- | --- |
| Auth | JWT 15 menit + refresh rotation; refresh token di Keychain/Keystore |
| Otorisasi | Cek `business_members.role` di setiap request; RLS Postgres sebagai lapisan kedua |
| Transport | TLS 1.2+; certificate pinning opsional |
| Secrets | Fly secrets/Doppler; **tidak ada** secret di bundle Flutter |
| Input | Pydantic + batas ukuran body; validasi MIME gambar |
| Rate limit | Per user & per IP; approval endpoint lebih ketat |
| Audit | `audit_events` append-only untuk semua aksi L2/L3 |
| Privasi | Payload patungan hanya jenis/jumlah/waktu/kecamatan; retensi nota 90 hari; endpoint hapus data |
| Pembayaran | Tidak ada SDK payment di dependency graph; CI gagal jika muncul |
| PII | Redaksi nomor telepon di log; akses gambar via signed URL |

---

## 14. Observability

- **Sentry** mobile + backend; `plan_id` dipakai sebagai trace tag.
- Log JSON terstruktur: `request_id`, `business_id`, `plan_id`, `tool`, `level`.
- Metrik: success rate job, latency LLM, distribusi confidence OCR, funnel approval, jumlah `HOLD`.
- Alert: 5xx > 1%, job gagal 2× berturut, snapshot stale > 48 jam, approval execute gagal.
- Dashboard demo: jumlah trace, opsi dibuat, approval, hold.

---

## 15. Strategi "Anti-Bug"

| Kelas bug | Pencegahan struktural | Uji |
| --- | --- | --- |
| Salah hitung uang | BIGINT + Decimal, satu titik pembulatan, kalkulator murni | Unit + property (Hypothesis) |
| Approval dipakai 2× | `consumed_at`, transaksi `FOR UPDATE`, idempotency unik | Integration test konkurensi |
| Plafon ditembus | Advisory lock + cek dalam transaksi | Test batas (cap−1, cap, cap+1) |
| Payload ditukar setelah approve | `payload_hash` + re-hash saat execute | Test `PAYLOAD_CHANGED` |
| Data basi dipakai | `freshness_hours` + `DATA_STALE` | Test snapshot kedaluwarsa |
| OCR menebak | Confidence threshold + `NEEDS_REVIEW` | Test set nota |
| Nota mismatch lolos | Aturan hold eksplisit | Test selisih qty/harga/rekening |
| API berubah merusak app | OpenAPI contract + generated client | CI breaking-change check |
| Race condition job | Idempotency key + unique constraint | Test job ganda |
| Regresi UI | Golden test per layar | CI golden diff |
| Kebocoran rahasia | Secret scan + review | CI |

**Uji wajib sebelum demo:**
1. `pytest` (unit + property + integration dengan Postgres testcontainer).
2. `schemathesis` terhadap OpenAPI.
3. `flutter analyze` + `flutter test` + golden.
4. `integration_test` + Maestro pada 1 device iOS dan 1 Android.
5. Skenario demo PRD (7 adegan) sebagai E2E otomatis.

---

## 16. CI/CD & Deployment

```text
PR  → lint (ruff/mypy) → pytest → schemathesis
    → flutter analyze/test/golden → build debug
    → openapi diff (fail on breaking)
main → deploy API staging (Fly) → E2E emulator → Fastlane beta
tag  → deploy API production → TestFlight / Play internal
```

| Komponen | Target |
| --- | --- |
| API | Fly.io `sin`, Docker, 2 machine, health check `/healthz` |
| DB | Supabase `ap-southeast-1`, migration via Alembic |
| Redis | Upstash `ap-southeast-1` |
| Storage | Supabase Storage private bucket |
| Mobile iOS | GitHub Actions macOS runner + Fastlane → TestFlight |
| Mobile Android | Fastlane → Play internal track; APK untuk demo offline |
| Domain | Cloudflare DNS + WAF |

Estimasi biaya saat demo: Supabase free/$25, Fly $10–20, Upstash free, LLM $10–30, Sentry free, Apple $99/tahun, Google $25 sekali.

---

## 17. Pemetaan ke Sprint PRD

| Sprint | Backend | Mobile |
| --- | --- | --- |
| **A — Core** | Auth, profil, resep, snapshot, pita harga, kalkulator HPP, threshold, audit dasar | Onboarding, daftar menu, detail HPP, ringkasan |
| **B — Agent loop** | Tool registry, policy, approval, Telegram draft, parsing balasan, recalc | Opsi, ApprovalSheet, Trace, notifikasi |
| **C — Demo safety** | Data sintetis, pemasok tiruan, uji mundur, OCR, mismatch/hold, akun demo | Nota + koreksi, banner simulasi, mode demo |
| **Pasca-MVP** | Kolam nyata, multi-gerai, kemitraan | Fitur lanjutan |

---

## 18. Keputusan Terbuka

1. **Supabase vs Neon + auth kustom** — default Supabase; pindah jika butuh kontrol penuh.
2. **Gemini vs OpenAI vision** untuk nota — default Gemini Flash; eval dengan 50 nota nyata.
3. **Peran operator** — apakah punya login sendiri atau memakai perangkat pemilik?
4. **Multi-usaha per akun** — default 1 akun = 1 usaha untuk MVP.
5. **Distribusi demo** — TestFlight + Play internal vs APK langsung; iOS butuh review TestFlight (biasanya cepat).
6. **Kebijakan retensi** — 90 hari untuk gambar nota, data transaksi disimpan selama akun aktif.

---

## 19. Checklist Kesiapan Teknis

- [ ] `openapi.yaml` v1 disepakati dan client Dart ter-generate.
- [ ] Skema DB dimigrasikan; constraint uang & approval aktif.
- [ ] Kalkulator HPP lulus property test + fixture PRD.
- [ ] Policy engine lulus test batas plafon & level aksi.
- [ ] Approval token HMAC + single-use teruji.
- [ ] Webhook Telegram tervalidasi secret + chat_id.
- [ ] OCR + hold teruji dengan nota sintetis.
- [ ] Push FCM/APNs sampai ke device fisik.
- [ ] Golden test 5 layar utama.
- [ ] E2E 7 adegan demo hijau.
- [ ] Tidak ada dependency payment di repo.
- [ ] Sentry menerima error dari iOS & Android.
