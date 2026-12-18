# AGENTS.md — Boash Academic System (BAS)

## Deskripsi
Monorepo portal akademik mobile mahasiswa Universitas Boash (**Pemrograman Mobile** — berkembang setiap minggu mengikuti materi dosen): aplikasi **Flutter** (Android/iOS/Web), backend REST API **Go (`api-bas/`)**, dan skema database **MySQL 8.4 (`database/`)**.

## Peta Dokumentasi (Progressive Disclosure)
Baca seperlunya untuk menghemat token dan menjaga satu sumber kebenaran (*Single Source of Truth*):
- **`AGENTS.md`** *(berkas ini)* — peta repo, stack, perintah verifikasi, dan aturan wajib.
- **`STATUS.md`** — baca saat mulai sesi atau selesai tugas mingguan (progres pertemuan, matriks migrasi 17+3 tabel, risiko aktif, dan langkah berikutnya).
- **`ARCHITECTURE.md`** — baca saat menyentuh `api-bas/`, `database/`, `lib/api/`, `lib/models/`, `lib/config/`, autentikasi, atau migrasi MockAPI ke `api-bas`.
- **`DESIGN.md`** — baca saat menyentuh `lib/theme/`, `lib/ui/`, `lib/widgets/`, atau membuat/mengubah halaman di `lib/screens/`.
- **`README.md`** — panduan instalasi dan operasional untuk manusia/dosen.

## Tumpukan Teknologi
- **Mobile/Web App:** Flutter `3.47.0` (Dart SDK `^3.13.0`), `http`, `crypto`, `shared_preferences`, `mobile_scanner`. App ID: `id.ac.boash.bas`.
- **Backend API (`api-bas/`):** Go `1.27.5` (`net/http` standar, `go-sql-driver/mysql`), Docker multi-stage Alpine.
- **Database (`database/`):** MySQL `8.4` (`bas`, `InnoDB`, `utf8mb4`).
- **Dev Environment:** Nix Flake (`flake.nix`) untuk Flutter/Android SDK + Docker Compose untuk `api-bas` & MySQL.

## Peta Folder Penting
- `lib/config/api_config.dart` — pusat base URL (`--dart-define=API_BAS_URL=...`) dan timeout jaringan.
- `lib/api/` — 12 client HTTP (saat ini transisi dari MockAPI ke `api-bas`).
- `lib/models/` — 12 model domain akademik.
- `lib/screens/` — seluruh halaman UI (`auth_screen.dart`, `main_shell.dart`, `home_screen.dart`, `krs_screen.dart`, `khs_screen.dart`, `dhs_screen.dart`, `finance_screen.dart`, `presensi_screen.dart`, `bimbingan_screen.dart`, `info_screen.dart`, `news_screen.dart`, `sertifikat_screen.dart`, `profile_screen.dart`).
- `lib/services/` — `session_service.dart` & `qr_service.dart`.
- `lib/theme/`, `lib/ui/`, `lib/widgets/` — design system Apple-style (lihat `DESIGN.md`).
- `test/` — unit & widget test Flutter deterministik offline (`MockClient`).
- `api-bas/` — server Go (`main.go`, `routes.go`, `models/`, `controllers/`, `Dockerfile`, `compose.yml`, `Makefile`, `.env.example`).
- `database/raw/db_bas.sql` — dump SQL asli dari dosen (jangan diubah; simpan sebagai referensi).
- `database/init/01_schema.sql` — skema MySQL 8.4 siap pakai (auto-mount ke Docker `bas-db`).

## Perintah Verifikasi Utama
```sh
# Flutter (jalankan di dalam nix develop)
nix develop --offline --command bash -c "dart format --output=none --set-exit-if-changed lib test && flutter analyze --no-fatal-infos && flutter test"

# Backend Go (api-bas)
cd api-bas && gofmt -l . && go vet ./... && go test -race -count=1 ./...

# Stack Docker lokal (MySQL :3307 + API :8085)
cd api-bas && make up && curl -s http://localhost:8085/health
```

## Aturan Wajib (Invariants)
1. **Satu Sumber URL & Konfigurasi:** Selalu daftarkan endpoint baru di `lib/config/api_config.dart`; jangan hardcode URL di file `lib/api/` atau screen.
2. **Tanpa Secret atau Dummy Hardcoded:** Jangan commit `.env`, password DB, atau data pengguna palsu. `SessionService` tidak boleh menyimpan `pass` atau `pass_sha1`.
3. **Sinkronisasi Skema ↔ Backend ↔ Flutter:** Setiap modul mingguan baru wajib selaras antara `database/init/01_schema.sql`, `api-bas/`, dan `lib/models/` + `lib/api/` (ikuti resep 5 langkah di `ARCHITECTURE.md`).
4. **Test Wajib Offline & Deterministik:** Unit test Flutter wajib menggunakan `MockClient` (jangan nembak MockAPI/internet live); setiap controller Go baru wajib disertai `*_test.go`.
5. **Disiplin Git & Dokumentasi:** Gunakan branch pendek (`feat/...`, `fix/...`, `chore/...`, `docs/...`), format **Conventional Commits** (divalidasi `.githooks/commit-msg`), lolos `.githooks/pre-commit`, dan selalu perbarui `STATUS.md` setelah menyelesaikan materi/tugas mingguan.
