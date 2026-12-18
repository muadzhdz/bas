# STATUS — Boash Academic System (BAS)

Terakhir diperbarui: 2026-12-18 (PR #4–#17 merge & Release `v0.2.0`: fullstack Flutter + Go 17-table CRUD + MySQL 8.4 + Swagger UI + 88 live proof screenshots + App Icon)

> Sumber kebenaran progres mingguan mata kuliah **Pemrograman Mobile**. Terhubung dengan `AGENTS.md` (aturan), `ARCHITECTURE.md` (resep tambah modul), dan `DESIGN.md` (UI).

## Tujuan Saat Ini
- Migrasi bertahap endpoint akademik dari MockAPI ke backend Go (`api-bas/`) + MySQL 8.4 (`database/init/01_schema.sql`) mengikuti materi mingguan dosen.
- Menjaga kualitas kode Flutter + Go selalu hijau di CI (`verify-flutter` & `verify-api`).

## Sudah Selesai (Riwayat PR)
- **PR #18 (`chore/prune-swagger-shots`)**: Menghapus 88 screenshot mentah Swagger (47 MB) dan `docs/SWAGGER_PROOF.md` dari repo (bukti lengkap sudah terkompilasi ke PDF `3.3 MB`), menyisakan 1 gambar ringkas `docs/assets/swagger-overview.png`.
- **PR #17 (`chore/release-v0.2.0`)**: Bump versi `pubspec.yaml` ke `0.2.0+3`, tambah info Swagger UI & `make smoke` di `README.md`, bersihkan 3 branch lama, dan persiapan rilis `v0.2.0`.
- **PR #16 (`docs/swagger-proof`)**: Menambahkan 88 screenshot bukti eksekusi live Swagger UI untuk seluruh 17 tabel (`docs/assets/swagger/`) dan galeri terstruktur `docs/SWAGGER_PROOF.md`.
- **PR #15 (`feat/api-docs`)**: Menambahkan dokumentasi interaktif Swagger UI (`GET /docs`), spesifikasi OpenAPI 3.0.3 (`GET /openapi.json`), dan live smoke test `make smoke` (`api-bas/scripts/smoke_test.py`) untuk seluruh 17 tabel.
- **PR #14 (`feat/api-crud`)**: Menambahkan endpoint CRUD lengkap (`GET`, `GET/{id}`, `POST`, `PUT/{id}`, `DELETE/{id}`) untuk seluruh 17 tabel `database/init/01_schema.sql` serta `POST /auth/login`.
- **PR #13 (`feat/app-icon`)**: Memasang App Launcher Icon resmi Universitas Boash (Konsep A — Official Crest on White) untuk Android Adaptive Icon (`mipmap-anydpi-v26` + `mipmap-*`), iOS `AppIcon.appiconset`, dan Web favicon/PWA icons.
- **PR #12 (`docs/readme-ui`)**: Memperbarui `README.md` bergaya minimalis dengan diagram arsitektur Light & Dark mode (`docs/assets/architecture.png` & `architecture-dark.png`) serta 8 screenshot aplikasi asli (`docs/assets/screenshots/`).
- **PR #11 (`chore/linux-flake`)**: Menambahkan dependensi build Linux desktop (`cmake`, `ninja`, `pkg-config`, `gtk3`) di `flake.nix` dan memfokuskan CI ke branch default `main` (rename dari `master`).
- **PR #9 (`ci/fullstack`)**: Menambahkan job `verify-api` (`gofmt`, `go vet`, `go test -race`) di GitHub Actions `build.yml`, memperluas `.githooks/pre-commit` untuk Flutter + Go, dan merapikan template PR/Bug Report.
- **PR #8 (`fix/platform-tests`)**: Mengganti App ID & Bundle ID ke `id.ac.boash.bas`, menambahkan izin cleartext/local HTTP untuk `api-bas` di Android & iOS, memperbarui metadata Web, dan mengubah seluruh unit test Flutter ke `MockClient` offline (38/38 lolos + cakupan `KrsApi`, `SettingApi`, `MatkulPaketApi`, `QrService`).
- **PR #7 (`fix/flutter-bugs`)**: Menambahkan `lib/config/api_config.dart`, memperbaiki bug inflasi desimal 10x/100x & format negatif di `FinanceModel`/`FinanceScreen`, memperbaiki handling submit presensi, `AppleToast` key, `mounted` checks, status mahasiswa `0..4`, validasi eksak + DI `AuthApi`, dan menghapus penyimpanan `pass`/`pass_sha1` di `SessionService`.
- **PR #6 (`feat/api-bas`)**: Mengamankan & merapikan backend Go `api-bas/` (multi-stage non-root `Dockerfile`, `.env.example`, mount `database/init`, `/health`, CORS, graceful shutdown, HTTP timeouts, DB pool tuning, JSON error konsisten, klasifikasi error MySQL tanpa bocor SQL, validasi kolom, dan unit test Go).
- **PR #5 (`feat/db-schema`)**: Menyimpan dump asli dosen di `database/raw/db_bas.sql` dan menyusun `database/init/01_schema.sql` kompatibel MySQL 8.4 (`bas`, `InnoDB`, `utf8mb4`, perbaikan zero-date `'0000-00-00'`, PK `tbl_kehadiran`, hapus index duplikat).
- **PR #4 (`chore/cleanup`)**: Menghapus 5 file dead code Flutter, memindahkan `lib/pages/auth_page.dart` → `lib/screens/auth_screen.dart`, menghapus `api-bas/postman/` & `api-bas/views/`, membersihkan `flake.nix`, dan melengkapi `.gitignore`.
- **PR #2–#3 (`v0.0.1`–`v0.1.0`)**: Redesign portal Apple-style, penghapusan data dummy, integrasi KRS/Setting/Matkul Paket via MockAPI.

## Matriks Migrasi Skema (17 Tabel `db_bas.sql` + 3 Ekstra)

| Tabel | Di `db_bas.sql` | Endpoint `api-bas` | Terhubung Flutter | Status |
|---|---|---|---|---|
| `program_studi` | Ya | CRUD (`/program_studi`) | Belum | Backend siap (Swagger `/docs`) |
| `user` | Ya | CRUD (`/user` + `POST /auth/login`) | MockAPI (`AuthApi`) | Backend siap; siap migrasi Flutter |
| `mahasiswa` | Ya | CRUD (`/mahasiswa`) | MockAPI (`MahasiswaApi`) | Backend siap; siap migrasi Flutter |
| `setting` | Ya | CRUD (`/setting`) | MockAPI (`SettingApi`) | Backend siap; siap migrasi Flutter |
| `matkul_paket` | Ya | CRUD (`/matkul_paket`) | MockAPI (`MatkulPaketApi`) | Backend siap; cek kolom `semester_now` |
| `kontrak_mk` | Ya | CRUD (`/kontrak_mk`) | MockAPI (`KrsApi`) | Backend siap; cek kolom `status` |
| `nilai` | Ya | CRUD (`/nilai`) | MockAPI (`NilaiApi`) | Backend siap; siap migrasi Flutter |
| `kehadiran` | Ya | CRUD (`/kehadiran`) | MockAPI (`KehadiranApi`) | Backend siap; siap migrasi Flutter |
| `bimbingan_data` | Ya | CRUD (`/bimbingan_data`) | MockAPI (`BimbinganApi`) | Backend siap; cek tipe `tugas_akhir` (`int` vs `String`) |
| `fin_mhs_payment` | Ya | CRUD (`/fin_mhs_payment`) | MockAPI (`FinanceApi`) | Backend siap; siap migrasi Flutter |
| `fakultas` | Ya | CRUD (`/fakultas`) | Belum | Backend siap (Swagger `/docs`) |
| `kelas` | Ya | CRUD (`/kelas`) | Belum | Backend siap (Swagger `/docs`) |
| `matkul` | Ya | CRUD (`/matkul`) | Belum | Backend siap (Swagger `/docs`) |
| `dosen` | Ya | CRUD (`/dosen`) | Belum | Backend siap (Swagger `/docs`) |
| `jadwal_mk` | Ya | CRUD (`/jadwal_mk`) | Belum | Backend siap (Swagger `/docs`) |
| `staff` | Ya | CRUD (`/staff`) | Belum | Backend siap (Swagger `/docs`) |
| `tbl_kehadiran` | Ya | CRUD (`/tbl_kehadiran`) | Belum | Backend siap (Swagger `/docs`) |
| `berita` | **Tidak** | Belum | MockAPI (`NewsApi`) | Perlu tabel migrasi tambahan / konfirmasi dosen |
| `informasi` | **Tidak** | Belum | MockAPI (`InfoApi`) | Perlu tabel migrasi tambahan / konfirmasi dosen |
| `sertifikat` | **Tidak** | Belum | MockAPI (`SertifikatApi`) | Perlu tabel migrasi tambahan / konfirmasi dosen |

## Blocker / Risiko Aktif
- **3 Tabel Non-SQL:** `berita`, `informasi`, dan `sertifikat` belum ada di `database/raw/db_bas.sql`; perlu tabel tambahan `database/init/02_extra_tables.sql` jika akan dipindahkan penuh dari MockAPI.
- **Mismatch Kolom Legacy:** `kontrak_mk.status`, `matkul_paket.semester_now`, dan tipe `bimbingan_data.tugas_akhir` (`int` di SQL vs `String` di Flutter) perlu diselaraskan saat endpoint Go masing-masing dibuat.
- **Autentikasi `api-bas`:** Endpoint `api-bas` saat ini belum memakai middleware JWT/session token (masih tahap CRUD kuliah).

## Next Step (1–3)
1. Uji jalankan stack Docker lokal (`cd api-bas && cp .env.example .env && make up`) lalu verifikasi `GET http://localhost:8085/health` dan `/program_studi`.
2. Tambah endpoint mingguan berikutnya di `api-bas/` (prioritas: `fakultas`, `matkul`, `mahasiswa`, atau `auth`) menggunakan resep 5 langkah di `ARCHITECTURE.md`.
3. Mulai migrasikan 1 per 1 `lib/api/*` dari MockAPI ke `ApiConfig.apiBasBaseUrl` seiring endpoint Go siap.
