# Brief Produk: Aplikasi Android (Flutter) — SaaS Toko Online (Dual-Mode: Pembeli & Pemilik Toko)

> Dokumen perencanaan produk & pengembangan aplikasi mobile Android (Flutter) untuk platform **SaaS Toko Online Berbasis Subdomain** (backend: Laravel 13 + Tenancy for Laravel v4, multi-database).
> Status: **DRAFT** — mencakup **Mode Pembeli** (default, guest checkout) dan **Mode Pemilik Toko** (kelola toko, katalog, order, langganan) dalam 1 aplikasi, dengan pembagian kerja bertahap per fase.
> Terakhir diperbarui: 27 Desember 2026

---

## 1. Ringkasan Produk & Pembagian Peran

Platform SaaS yang memungkinkan pemilik usaha (UMKM) membuka toko online sendiri dengan subdomain pribadi (`namatoko.domain.id`) seharga **Rp19.900/bulan**, sekaligus memudahkan pembeli berbelanja baik lewat web subdomain maupun lewat aplikasi Android.

| Platform | Target Pengguna | Peran |
|---|---|---|
| **Aplikasi Android (Flutter)** — *dokumen ini* | **Pembeli (Default, tanpa login)** | Cari/buka toko (direktori, riwayat, deep link subdomain), lihat etalase, keranjang per toko, checkout tamu + upload bukti bayar, dan lacak pesanan. |
| **Aplikasi Android (Flutter)** — *dokumen ini* | **Pemilik Toko (Login)** | Daftar/login, buat toko & subdomain custom, foto & kelola produk dari HP, proses pesanan, hubungi pembeli via WhatsApp, dan kelola langganan Rp19.900/bln. |
| **Web Storefront (Subdomain Laravel)** | **Pembeli (Browser)** | Etalase mobile-first di `{slug}.domain.id` untuk pembeli yang tidak/belum menginstall aplikasi. |
| **Web Panel Admin (Central Laravel)** | **Superadmin Platform** | Kelola tenant, verifikasi transfer langganan manual, suspend/aktifkan toko, dan audit log. |

---

## 2. Kondisi Proyek Saat Ini

### 2.1 Backend (Laravel — sudah berjalan)
- **Framework:** Laravel 13 + MySQL/MariaDB + Tenancy for Laravel v4 (**multi-database**: 1 toko = 1 tenant = 1 database).
- **Keputusan backend yang sudah dikunci:** 1 toko per akun (paket Standar), trial 7 hari + grace 3 hari + data disimpan 30 hari saat suspended, pembayaran MVP transfer manual + konfirmasi admin, domain utama `.id`, ganti subdomain dengan redirect 30 hari.
- **Kebutuhan API untuk Flutter:** REST API JSON (`/api/v1/...`) yang dibagi dua:
  - **API Publik Pembeli** (tanpa login): direktori toko dari database central (`GET /public/stores`) dan operasional belanja per tenant berdasarkan `{slug}` (`GET/POST /public/stores/{slug}/...`).
  - **API Pemilik Toko** (Bearer token Laravel Sanctum): akun & langganan di central, serta katalog & pesanan di tenant milik user yang sedang login.

### 2.2 Aplikasi Android (Flutter — repo `tokoonline` ini)
| Komponen | Status | Catatan |
|---|---|---|
| Starter & arsitektur | ✅ Siap | `app → features → core` (Riverpod 3, Dio, Freezed, GoRouter) |
| Networking & error handling | ✅ Siap | `dioProvider`, `AuthInterceptor`, `RedactingLogInterceptor`, `guardApi`, `AppException` |
| Penyimpanan lokal | ✅ Siap | `flutter_secure_storage` (token) & `shared_preferences` (preferensi, riwayat toko & order lokal) |
| UI dasar & tema | ✅ Siap | `AppTheme`, `AppSpacing`/`AppRadius`/`AppDurations`, `AsyncValueView`, `home`, `settings` |
| Fitur bisnis toko online | ❌ Belum ada | Dikerjakan bertahap dari Fase 0 hingga Fase 7 |

---

## 3. Gambaran Flow Aplikasi (Dual-Mode)

### 3.1 Flow Utama: Masuk, Pindah Mode & Deep Link

```mermaid
flowchart TD
    A["Buka Aplikasi"] --> DL{"Masuk lewat Deep Link (namatoko.domain.id)?"}
    DL -- Ya --> ET["Langsung ke Etalase Toko tersebut (Mode Pembeli)"]
    DL -- Tidak --> B{"Cek mode terakhir & sesi login"}
    B -- "Default / Guest" --> BUY["Mode Pembeli (3 Tab: Jelajah, Pesanan Saya, Akun)"]
    B -- "Pemilik Toko aktif" --> GUARD{"Cek Status Langganan"}

    BUY --> SW["Tap 'Kelola Toko / Buka Toko' di Tab Akun"]
    SW --> AUTH{"Sudah Login?"}
    AUTH -- Belum --> LOGIN["Login / Register (Email atau Google)"]
    LOGIN --> HAS{"Sudah punya toko?"}
    AUTH -- Ya --> HAS
    HAS -- Belum --> CREATE["Onboarding: Buat Toko + Cek Subdomain Real-time"]
    CREATE --> GUARD
    HAS -- Ya --> GUARD

    GUARD -- "Trial / Aktif" --> MERCH["Mode Pemilik (4 Tab: Beranda, Produk, Pesanan, Toko)"]
    GUARD -- "Grace (3 hari)" --> MERCH_G["Mode Pemilik + Banner Peringatan Perpanjang"]
    GUARD -- "Suspended" --> SUSP["Layar Toko Nonaktif (Perpanjang / Pindah ke Mode Pembeli / Logout)"]
```

### 3.2 Flow Mode Pembeli (Tanpa Wajib Login)

```mermaid
flowchart LR
    P1["Beranda Pembeli: Cari Toko / Direktori / Riwayat / Scan QR"] --> P2["Etalase Toko (Tenant {slug})"]
    P2 --> P3{"Status Toko Aktif?"}
    P3 -- Suspended --> P3x["Layar 'Toko Sedang Nonaktif'"]
    P3 -- Aktif --> P4["Cari Produk / Filter Kategori / Detail Produk"]
    P4 --> P5["Keranjang Belanja (Terisolasi per Toko)"]
    P5 --> P6["Checkout Tamu (Nama, WA, Alamat auto-fill, Ongkir, Upload Bukti Bayar)"]
    P6 --> P7["Konfirmasi Order (Kode Order + Tombol WA Penjual)"]
    P7 --> P8["Tersimpan Otomatis di Tab 'Pesanan Saya' (Lacak Status)"]
```

### 3.3 Flow Mode Pemilik Toko (Login)

```mermaid
flowchart LR
    M1["Beranda Pemilik: Ringkasan, Status Langganan, Share Link Subdomain"]
    M2["Tab Produk: CRUD Kategori & Produk + Foto Kamera/Galeri"]
    M3["Tab Pesanan: Order Masuk → Cek Bukti Bayar → Ubah Status → WA Pembeli"]
    M4["Tab Toko: Profil, Ganti Subdomain, Rekening & Ongkir, Langganan Rp19.900"]
```

---

## 4. Arsitektur Flutter & Pemetaan Modul

Mengikuti kontrak proyek (`AGENTS.md`):
- **Dependency rule:** `app → features → core`. `lib/core/` tidak pernah mengimpor `lib/app/` atau `lib/features/`.
- **State management:** Riverpod 3 (`Notifier` / `AsyncNotifier`), model immutable dengan Freezed.
- **Networking:** Dio terpusat (`dioProvider`) + `AuthInterceptor` + `guardApi` (UI tidak pernah melihat `DioException`).
- **Routing:** GoRouter terpusat (`app_router.dart` & `app_routes.dart`) dengan branch terpisah untuk **Mode Pembeli** dan **Mode Pemilik**, plus deep link handler.
- **Scaffolding:** setiap modul baru dibuat dengan `make feature name=<snake_name>`.

### Pemetaan Modul (`lib/features/`)

| Modul | Mode | Tanggung Jawab |
|---|---|---|
| `auth` | Bersama | Login, register, Google Sign-In, lupa password, simpan token di `flutter_secure_storage`, switch mode Pembeli ↔ Pemilik. |
| `buyer_discovery` | Pembeli | Beranda pembeli, cari toko, direktori toko (central), riwayat toko terakhir dikunjungi, scan QR toko. |
| `storefront` | Pembeli | Etalase toko (`{slug}`), filter kategori, pencarian & detail produk, status toko nonaktif. |
| `cart_checkout` | Pembeli | Keranjang belanja per `slug` toko, checkout tamu (auto-fill data pembeli lokal), upload bukti transfer, konfirmasi order. |
| `order_tracking` | Pembeli | Tab Pesanan Saya (riwayat order lokal + fetch status terbaru) dan form lacak order manual (Kode Order + No. WA). |
| `merchant_store` | Pemilik | Onboarding buat toko, cek subdomain real-time, edit profil toko, ganti subdomain, pengaturan rekening & ongkir. |
| `merchant_dashboard` | Pemilik | Ringkasan penjualan bulan ini, badge order baru, produk terlaris, kartu status langganan, salin/share link subdomain. |
| `merchant_catalog` | Pemilik | CRUD kategori & produk, pagination, pencarian, ambil & kompres foto dari kamera/galeri. |
| `merchant_orders` | Pemilik | Daftar pesanan per status, detail + preview bukti bayar, ubah status, chat pembeli via `wa.me`. |
| `subscription` | Pemilik | Info paket Rp19.900/bln, status trial/aktif/grace/suspended, upload bukti transfer manual, riwayat invoice. |
| `settings` | Bersama | Tema gelap/terang, data profil default pembeli, S&K/Kebijakan Privasi, logout. |

---

## 5. Kontrak REST API Backend Laravel (`/api/v1`)

> Catatan multi-database: **tidak ada fitur pencarian produk lintas seluruh toko di MVP** karena akan membebani cPanel shared hosting (harus menembus banyak database tenant). Pencarian di halaman awal pembeli hanya menargetkan **daftar toko di database central**; setelah masuk ke satu toko (`{slug}`), barulah query diarahkan ke database tenant tersebut.

| Grup | Scope DB | Endpoint Minimal |
|---|---|---|
| Direktori Publik | Central | `GET /public/stores?q=&page=`, `GET /public/stores/{slug}` |
| Storefront & Order Pembeli | Tenant (`{slug}`) | `GET /public/stores/{slug}/categories`, `GET /public/stores/{slug}/products`, `GET /public/stores/{slug}/products/{id}`, `POST /public/stores/{slug}/checkout`, `POST /public/stores/{slug}/orders/track` |
| Auth Pemilik | Central | `POST /auth/register`, `POST /auth/login`, `POST /auth/google`, `POST /auth/forgot-password`, `POST /auth/logout`, `GET /auth/me` |
| Toko Pemilik | Central | `GET /merchant/store`, `POST /merchant/store`, `PATCH /merchant/store`, `GET /merchant/store/check-subdomain?slug=`, `PATCH /merchant/store/subdomain` |
| Dashboard & Katalog Pemilik | Tenant (dari user login) | `GET /merchant/dashboard`, CRUD `/merchant/categories`, CRUD `/merchant/products` (multipart foto) |
| Pesanan Pemilik | Tenant (dari user login) | `GET /merchant/orders`, `GET /merchant/orders/{id}`, `PATCH /merchant/orders/{id}/status` |
| Langganan Pemilik | Central | `GET /merchant/subscription`, `POST /merchant/subscription/manual-payment`, `GET /merchant/subscription/invoices` |

---

## 6. Flow Pekerjaan Bertahap Per Fase

Prinsip kerja: **kerjakan satu fase sampai tuntas dan terverifikasi di emulator/HP sebelum pindah ke fase berikutnya.** Jangan mencampur pekerjaan lintas fase agar mudah diaudit, dites, dan di-debug.

### Alur Kerja Standar di Setiap Fase

```mermaid
flowchart LR
    W1["1. Kunci Kontrak API Fase Ini (Laravel)"] --> W2["2. Generate Modul (make feature)"]
    W2 --> W3["3. Buat Model Freezed + API + Repository"]
    W3 --> W4["4. Buat Controller Riverpod + UI"]
    W4 --> W5["5. Tulis Unit & Widget Test"]
    W5 --> W6["6. Jalankan make check + Uji di Emulator/HP"]
```

---

### Fase 0 — Fondasi, Keputusan & Kontrak API (≈2–3 hari)

**Tujuan:** semua prasyarat teknis siap sebelum menulis satu baris fitur bisnis.

- **Prasyarat Backend:** endpoint kesehatan `/api/v1/health` atau `/api/v1/auth/login` sudah bisa diakses dari jaringan lokal/staging.
- **Pekerjaan:**
  1. Konfirmasi keputusan terbuka di Bagian 9 (Sanctum, Play Billing vs web, FCM).
  2. Konfigurasi `Env` (`lib/core/config/env.dart`) untuk URL lokal emulator (`10.0.2.2`), staging, dan produksi via `--dart-define`.
  3. Setup Google Cloud OAuth Client ID (Android SHA-1 + Web Client ID untuk verifikasi backend).
  4. Tambahkan paket utilitas awal yang pasti dipakai (`intl`, `url_launcher`, `share_plus`) lewat evaluasi `starter-add-package`.
- **Selesai bila:** aplikasi starter berhasil menghubungi backend Laravel dari emulator Android dan menerima respons JSON valid.

---

### Fase 1 — Kerangka Dual-Mode, Auth & Onboarding Toko (≈1 minggu)

**Tujuan:** navigasi Dual-Mode terbentuk; pemilik bisa mendaftar, login, dan membuat toko pertamanya sehingga data toko nyata tersedia untuk fase berikutnya.

- **Flow yang jadi di fase ini:**
  `Buka App (Mode Pembeli kosong) → Tab Akun → Login/Register/Google → Buat Toko + Cek Subdomain → Masuk Mode Pemilik → Switch balik ke Mode Pembeli`.
- **Prasyarat API Laravel:** grup **Auth Pemilik** & **Toko Pemilik** (`POST /merchant/store`, `check-subdomain`).
- **Pekerjaan Flutter:**
  1. Buat kerangka GoRouter Dual-Mode (`BuyerShell` 3 tab & `MerchantShell` 4 tab) + provider `appModeProvider`.
  2. `make feature name=auth`: login email/password, register, Google Sign-In (`google_sign_in`), lupa password, simpan token di `flutter_secure_storage`, auto-logout saat 401.
  3. `make feature name=merchant_store` (tahap onboarding): form buat toko, cek subdomain real-time (debounce 400ms, status tersedia/dipakai/reserved), pilih logo.
- **Selesai bila:** user baru bisa daftar (email/Google) → buat toko `namaku.domain.id` → sesi tetap bertahan setelah app ditutup/dibuka ulang → `make check` hijau & teruji di emulator.

---

### Fase 2 — Mode Pemilik: Beranda & Katalog Produk (≈1–1,5 minggu)

**Tujuan:** pemilik sudah bisa mengisi toko dengan kategori & produk berfoto langsung dari HP.

- **Flow yang jadi di fase ini:**
  `Beranda Pemilik (salin/share link toko) → Tab Produk → Buat Kategori → Tambah Produk + Foto Kamera/Galeri → Produk tampil di daftar & di web subdomain`.
- **Prasyarat API Laravel:** `GET /merchant/dashboard`, CRUD `/merchant/categories`, CRUD `/merchant/products` (multipart upload).
- **Pekerjaan Flutter:**
  1. Tambahkan paket `image_picker`, `flutter_image_compress`, `cached_network_image`.
  2. `make feature name=merchant_dashboard`: kartu link subdomain (Salin, Bagikan, Buka di Browser), ringkasan awal, kartu status langganan.
  3. `make feature name=merchant_catalog`: CRUD kategori, daftar produk (search debounce, filter kategori, pagination), form tambah/edit produk + kompresi foto (< 500 KB) sebelum upload, toggle aktif/nonaktif & stok.
- **Selesai bila:** pemilik memotret produk dari HP/emulator, upload sukses, produk tampil di daftar aplikasi dan di web `{slug}.domain.id` → `make check` hijau.

---

### Fase 3 — Mode Pembeli: Jelajah Toko, Deep Link & Etalase (≈1 minggu)

**Tujuan:** pembeli bisa menemukan toko (cari, direktori, riwayat, atau deep link) dan melihat katalog produknya tanpa login.

- **Flow yang jadi di fase ini:**
  `Buka App (Guest) → Cari/Pilih Toko (atau klik link namatoko.domain.id) → Etalase Toko → Filter/Cari Produk → Detail Produk`.
- **Prasyarat API Laravel:** grup **Direktori Publik** (`GET /public/stores`) & **Storefront Publik** (`categories`, `products`, `product detail`).
- **Pekerjaan Flutter:**
  1. `make feature name=buyer_discovery`: Beranda Pembeli (kolom cari toko, daftar direktori toko aktif, daftar "Terakhir Dikunjungi" di `shared_preferences`).
  2. `make feature name=storefront`: halaman Etalase Toko (`{slug}`), tampilan khusus jika toko `suspended`, pencarian produk, filter kategori, halaman Detail Produk (foto, deskripsi, harga, stok).
  3. Konfigurasi Android App Links / Deep Link (`AndroidManifest.xml` + GoRouter) agar link `https://{slug}.domain.id` bisa membuka halaman etalase di aplikasi.
- **Selesai bila:** pembeli (tanpa login) bisa mencari toko yang dibuat di Fase 1, membuka etalasenya, dan melihat produk yang diupload di Fase 2 → `make check` hijau.

---

### Fase 4 — Mode Pembeli: Keranjang, Checkout Tamu & Lacak Order (≈1–1,5 minggu)

**Tujuan:** pembeli bisa bertransaksi end-to-end dari aplikasi dan melacak status pesanannya.

- **Flow yang jadi di fase ini:**
  `Detail Produk → + Keranjang (per toko) → Checkout Tamu (auto-fill lokal, ongkir, upload bukti transfer) → Konfirmasi Kode Order + WA Penjual → Tab Pesanan Saya (Lacak Status)`.
- **Prasyarat API Laravel:** `POST /public/stores/{slug}/checkout` (stok berkurang atomik), `POST /public/stores/{slug}/orders/track`.
- **Pekerjaan Flutter:**
  1. `make feature name=cart_checkout`: state keranjang terisolasi per `slug` toko, ubah jumlah/hapus item, validasi stok.
  2. Form checkout tamu (Nama, WA, Alamat dengan auto-fill dari `shared_preferences`), hitung ongkir, tampilan rekening toko, upload foto bukti bayar (kompresi), layar Konfirmasi Order + tombol `wa.me` ke penjual.
  3. `make feature name=order_tracking`: simpan riwayat `{slug, orderCode, phone}` secara lokal agar langsung muncul di tab **Pesanan Saya**, plus form manual lacak pesanan dari web.
- **Selesai bila:** pembeli bisa checkout penuh dari emulator, stok produk berkurang di backend, dan kode order langsung bisa dilacak di tab Pesanan Saya → `make check` hijau.

---

### Fase 5 — Mode Pemilik: Manajemen Pesanan & WhatsApp (≈1 minggu)

**Tujuan:** menutup loop transaksi penuh Pembeli ↔ Pemilik di dalam aplikasi Android.

- **Flow yang jadi di fase ini:**
  `Order dari Fase 4 masuk ke Tab Pesanan Pemilik → Buka Detail → Cek Foto Bukti Bayar → Ubah Status (Diproses/Dikirim/Selesai/Batal) → Chat Pembeli via Template WhatsApp → Status di HP Pembeli ikut berubah`.
- **Prasyarat API Laravel:** grup **Pesanan Pemilik** (`GET /merchant/orders`, detail, `PATCH status`).
- **Pekerjaan Flutter:**
  1. `make feature name=merchant_orders`: tab status (`Baru`, `Diproses`, `Dikirim`, `Selesai`, `Batal`), pull-to-refresh, pagination.
  2. Detail pesanan + viewer foto bukti transfer (bisa di-zoom), dialog konfirmasi ubah status, dan tombol **Hubungi Pembeli via WhatsApp** (`wa.me`) dengan pesan otomatis.
  3. Perbarui badge order baru & angka penjualan di Beranda Pemilik.
- **Selesai bila:** transaksi dari Mode Pembeli langsung muncul di Mode Pemilik, pemilik mengubah status, dan perubahan status langsung terlihat di tab Pesanan Saya milik pembeli → `make check` hijau.

---

### Fase 6 — Pengaturan Toko, Langganan & Guard Status (≈1 minggu)

**Tujuan:** pemilik bisa mengatur operasional toko dan memperpanjang langganan Rp19.900/bln; guard `grace` & `suspended` aktif penuh.

- **Flow yang jadi di fase ini:**
  `Tab Toko → Edit Profil / Ganti Subdomain / Rekening & Ongkir → Halaman Langganan → Upload Bukti Transfer Rp19.900 → Guard UI saat Grace/Suspended`.
- **Prasyarat API Laravel:** `PATCH /merchant/store`, `PATCH /merchant/store/subdomain`, grup **Langganan Pemilik**.
- **Pekerjaan Flutter:**
  1. Lengkapi `merchant_store`: edit profil toko, ganti subdomain (dialog peringatan redirect 30 hari), pengaturan rekening pembayaran manual & tarif ongkir.
  2. `make feature name=subscription`: halaman paket Standar Rp19.900/bln, status langganan, riwayat invoice, form upload bukti transfer manual.
  3. Aktifkan guard GoRouter & banner UI: banner peringatan saat `grace`, layar terkunci saat `suspended` (tetap bisa perpanjang, pindah ke Mode Pembeli, atau logout).
  4. *(Opsional sesuai keputusan Bagian 9)* Integrasi push notification FCM untuk order baru.
- **Selesai bila:** perubahan status `trial/active/grace/suspended` dari backend langsung bereaksi benar di UI; pemilik bisa upload bukti perpanjangan → `make check` hijau.

---

### Fase 7 — Polish, Scan QR, Testing & Beta Release (≈1 minggu)

**Tujuan:** aplikasi stabil, aman, dan siap diuji ke pengguna nyata (UMKM + pembeli).

- **Pekerjaan:**
  1. *(Opsional ringan)* Tambahkan tombol **Scan QR Toko** di Beranda Pembeli dan **Tampilkan/Unduh QR Toko** di Beranda Pemilik.
  2. Lengkapi unit test (model Freezed, repository fake HTTP, controller `ProviderContainer.test`) & widget test alur kritis Pembeli dan Pemilik.
  3. Tangani edge case mobile: koneksi lambat/putus, layar kecil, keyboard menutupi tombol, izin kamera/galeri ditolak.
  4. Build release APK/AAB (`--obfuscate`, signing keystore aman di luar git) + halaman S&K, Kebijakan Privasi, dan opsi permintaan hapus akun (syarat Play Store & UU PDP).
  5. Uji beta tertutup 10–20 UMKM + simulasi pembeli.
- **Selesai bila:** `make check` 100% hijau, 0 runtime error di HP fisik, seluruh alur Pembeli & Pemilik lolos uji beta.

---

### Ringkasan Timeline Per Fase

| Fase | Fokus | Estimasi | Output yang Bisa Dicoba di HP |
|---|---|---|---|
| **0** | Fondasi, Keputusan & Kontrak API | 2–3 hari | App terhubung ke API Laravel |
| **1** | Dual-Mode Shell, Auth & Buat Toko | 1 minggu | Daftar/Google Login → Buat toko + subdomain |
| **2** | Pemilik: Beranda & Katalog Produk | 1–1,5 minggu | Foto & upload produk dari HP |
| **3** | Pembeli: Jelajah Toko, Deep Link & Etalase | 1 minggu | Cari toko & lihat produk tanpa login |
| **4** | Pembeli: Keranjang, Checkout & Lacak Order | 1–1,5 minggu | Checkout tamu + upload bukti + lacak order |
| **5** | Pemilik: Manajemen Pesanan & WhatsApp | 1 minggu | Loop penuh transaksi Pembeli ↔ Pemilik |
| **6** | Pengaturan Toko, Langganan & Guard | 1 minggu | Billing Rp19.900 + guard grace/suspended |
| **7** | Polish, Testing & Beta Release | 1 minggu | APK/AAB siap uji beta UMKM |
| **Total** | | **±7–8,5 minggu** | |

---

## 7. Paket Flutter Tambahan yang Direncanakan

Ditambahkan bertahap sesuai fase yang membutuhkannya (dievaluasi via skill `starter-add-package`):

| Fase | Paket | Kegunaan |
|---|---|---|
| Fase 0 | `intl`, `url_launcher`, `share_plus` | Format Rupiah/tanggal, deep-link `wa.me`/browser, bagikan link toko |
| Fase 1 | `google_sign_in` | Login Google native Android |
| Fase 2 | `image_picker`, `flutter_image_compress`, `cached_network_image` | Ambil & kompres foto produk/bukti bayar, cache gambar etalase |
| Fase 6 *(opsional)* | `firebase_messaging` | Notifikasi order baru untuk pemilik toko |
| Fase 7 *(opsional)* | `mobile_scanner`, `qr_flutter` | Scan & tampilkan QR toko |

---

## 8. Keamanan, Privasi & Risiko Khusus Mobile

- **Token aman:** Bearer token Sanctum wajib disimpan di `flutter_secure_storage`, bukan `shared_preferences`.
- **Isolasi tenant:** endpoint pemilik **tidak** menerima `tenant_id` dari client (ditentukan otomatis oleh backend dari user login). Endpoint pembeli hanya mengakses endpoint publik yang ter-scope ke `{slug}` toko aktif.
- **Anti-bot API:** ganti reCAPTCHA web dengan rate limiting ketat di API Laravel (khususnya login, register, check-subdomain, checkout, dan track order).
- **Kompresi gambar wajib:** foto kamera HP (5–15 MB) dikompres di Flutter (< 500 KB) sebelum upload agar tidak menghabiskan kuota storage cPanel (50 GB) dan cepat di jaringan UMKM.
- **Kebijakan Google Play Billing:** menjual langganan digital Rp19.900/bln via transfer manual di dalam app berisiko ditolak review Google Play. Perlu dikunci di Bagian 9 sebelum rilis Play Store.
- **Kepatuhan Play Store & UU PDP:** sediakan Kebijakan Privasi dan alur hapus akun.

---

## 9. Keputusan yang Harus Dikonfirmasi (Sebelum Fase 1)

| # | Keputusan | Rekomendasi Brief | Alternatif |
|---|---|---|---|
| 1 | **Autentikasi API Laravel** | **Laravel Sanctum (Bearer Token)** | JWT / Passport |
| 2 | **Langganan Rp19.900 vs Google Play Billing** | **Beta pakai APK dulu; saat rilis Play Store, pembayaran langganan diarahkan ke web dashboard** agar aman dari penolakan Play Billing | Integrasi Google Play Billing (komisi Google 15%) |
| 3 | **Push Notification (FCM) order baru** | **Masuk Fase 6 (akhir MVP)** agar pemilik cepat tahu ada order baru | Tunda ke pasca-MVP (cukup email + refresh manual) |
| 4 | **Fitur QR Toko (Scan & Tampilkan QR)** | **Masuk Fase 7 (opsional ringan)** | Tunda ke pasca-MVP |
| 5 | **Batas rilis awal** | **Android dulu** | Android + iOS bersamaan |

---

## 10. Di Luar Scope MVP (Backlog Pasca-Launch)

- Pencarian produk lintas seluruh toko (butuh indeks katalog di database central)
- Akun pembeli terpusat lintas toko & wishlist
- Payment gateway QRIS langsung di dalam aplikasi
- Mode offline penuh (local DB sync)
- Cetak struk Bluetooth / mode kasir POS
- Varian produk kompleks & ongkir otomatis kurir (RajaOngkir)
- Rilis iOS
