# STATUS — Boash Academic System (BAS)

Terakhir diperbarui: 2026-12-18 (PR #4–#13 merge: fullstack Go+MySQL 8.4, branch `main`, README + Light/Dark diagram + 8 screenshot, App Icon resmi Universitas Boash)

> Sumber kebenaran progres mingguan mata kuliah **Pemrograman Mobile**. Terhubung dengan `AGENTS.md` (aturan), `ARCHITECTURE.md` (resep tambah modul), dan `DESIGN.md` (UI).

## Tujuan Saat Ini
- Migrasi bertahap endpoint akademik dari MockAPI ke backend Go (`api-bas/`) + MySQL 8.4 (`database/init/01_schema.sql`) mengikuti materi mingguan dosen.
- Menjaga kualitas kode Flutter + Go selalu hijau di CI (`verify-flutter` & `verify-api`).

## Sudah Selesai (Riwayat PR)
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
| `program_studi` | Ya | CRUD (`/program_studi`) | Belum | Backend siap; menunggu integrasi Flutter |
| `user` | Ya | Belum | MockAPI (`AuthApi`) | Target migrasi ke `POST /auth/login` |
| `mahasiswa` | Ya | Belum | MockAPI (`MahasiswaApi`) | Target migrasi |
| `setting` | Ya | Belum | MockAPI (`SettingApi`) | Target migrasi |
| `matkul_paket` | Ya | Belum | MockAPI (`MatkulPaketApi`) | Cek mismatch kolom `semester_now` |
| `kontrak_mk` | Ya | Belum | MockAPI (`KrsApi`) | Cek mismatch kolom `status` |
| `nilai` | Ya | Belum | MockAPI (`NilaiApi`) | Target migrasi |
| `kehadiran` | Ya | Belum | MockAPI (`KehadiranApi`) | Target migrasi |
| `bimbingan_data` | Ya | Belum | MockAPI (`BimbinganApi`) | Cek mismatch tipe `tugas_akhir` (`int` vs `String`) |
| `fin_mhs_payment` | Ya | Belum | MockAPI (`FinanceApi`) | Target migrasi |
| `fakultas` | Ya | Belum | Belum | Master referensi |
| `kelas` | Ya | Belum | Belum | Master referensi |
| `matkul` | Ya | Belum | Belum | Dibutuhkan untuk nama & SKS di KRS |
| `dosen` | Ya | Belum | Belum | Dibutuhkan untuk nama dosen di KRS/Bimbingan |
| `jadwal_mk` | Ya | Belum | Belum | Dibutuhkan untuk jadwal di KRS |
| `staff` | Ya | Belum | Belum | Master referensi |
| `tbl_kehadiran` | Ya | Belum | Belum | Tabel kehadiran sekunder |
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
