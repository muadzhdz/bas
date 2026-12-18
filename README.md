# Boash Academic System (BAS)

Portal akademik mobile mahasiswa Universitas Boash berbasis **Flutter**, dilengkapi backend REST API **Go (`api-bas/`)** dan skema database **MySQL 8.4 (`database/`)**.

## Modul Sistem

- **Autentikasi:** Login mahasiswa berbasis verifikasi SHA-1, validasi role (`14`), dan status akun aktif.
- **Beranda & Navigasi:** Ringkasan identitas mahasiswa, akses cepat layanan akademik, dan navigasi dock.
- **Berita & Informasi:** Pengumuman kegiatan perkuliahan dan informasi khusus per program studi.
- **Akademik:** Pengelolaan Kartu Rencana Studi (KRS), Kartu Hasil Studi (KHS), dan Daftar Hasil Studi (DHS).
- **Layanan Mahasiswa:** Riwayat pembayaran (Finance), log bimbingan akademik, dan repositori sertifikat.
- **Presensi Perkuliahan:** Pemindaian QR code presensi secara real-time via kamera perangkat.
- **Profil:** Rincian data mahasiswa dan KTM digital.

## Struktur Repositori

```text
bas/
├── lib/                 # Aplikasi Flutter (api, config, models, screens, services, theme, ui, widgets)
├── test/                # Unit & widget test Flutter (deterministik offline)
├── api-bas/             # Backend REST API Go (net/http + MySQL + Docker Compose)
├── database/
│   ├── raw/db_bas.sql   # Dump skema asli referensi kampus (17 tabel)
│   └── init/            # Skema MySQL 8.4 siap pakai (auto-mount Docker)
├── AGENTS.md            # Peta konteks & aturan kerja AI agent
├── STATUS.md            # Progres mingguan & matriks migrasi tabel
├── ARCHITECTURE.md      # Arsitektur teknis, kontrak API, dan resep tambah modul
└── DESIGN.md            # Design system & katalog komponen UI
```

## Persyaratan Lingkungan

- **Flutter:** `3.47.0` (Dart SDK `^3.13.0`)
- **Java:** OpenJDK 17 & Android SDK (API 34–36) — tersedia otomatis via `nix develop`
- **Backend (`api-bas/`):** Go `1.27+` dan Docker Compose (MySQL `8.4`)

## Menjalankan Aplikasi Flutter

```sh
flutter pub get
flutter test
flutter run
```

Untuk mengarahkan aplikasi ke backend lokal `api-bas`:

```sh
flutter run --dart-define=API_BAS_URL=http://10.0.2.2:8085
```

## Menjalankan Backend `api-bas` + MySQL

```sh
cd api-bas
cp .env.example .env
make up
curl http://localhost:8085/health
```

Menjalankan verifikasi backend Go:

```sh
cd api-bas
make vet
make test
```
