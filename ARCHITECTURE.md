# ARCHITECTURE — Boash Academic System (BAS)

> Sumber kebenaran arsitektur teknis, topologi Flutter + Go + MySQL, pemetaan 17+3 tabel, kontrak API, dan resep menambah modul mingguan. Terhubung dengan `AGENTS.md` dan `STATUS.md`.

## 1. Topologi Sistem

```text
  [ Flutter App (Android / iOS / Web) ]
      │  lib/config/api_config.dart (--dart-define=API_BAS_URL)
      ├──► (Transisi) MockAPI HTTPS (user, mahasiswa, krs, nilai, dll.)
      └──► [ api-bas (Go 1.27 :8085) ]
               │  models/db.go (mysql pool, utf8mb4, PingContext)
               └──► [ MySQL 8.4 (bas-db, 127.0.0.1:3307 -> :3306) ]
                        └─ auto-init: database/init/01_schema.sql
```

- **Local Development:** Jalankan `cd api-bas && make up` (Docker Compose). Emulator Android mengakses host via `http://10.0.2.2:8085`; perangkat fisik via IP LAN host (`flutter run --dart-define=API_BAS_URL=http://<LAN_IP>:8085`).
- **Cleartext HTTP Lokal:** Diizinkan lewat `android:usesCleartextTraffic="true"` (`AndroidManifest.xml`) dan `NSAllowsLocalNetworking` (`Info.plist`) untuk development ke `api-bas` lokal.

## 2. Pengelompokan 17 Tabel `database/init/01_schema.sql`

File asli dosen disimpan utuh di `database/raw/db_bas.sql`. File siap-pakai `database/init/01_schema.sql` sudah dinormalisasi untuk MySQL 8.4 (`bas`, `InnoDB`, `utf8mb4`, tanpa `'0000-00-00'`, PK `tbl_kehadiran`, tanpa index duplikat).

- **Master Akademik:** `fakultas`, `program_studi`, `kelas`, `matkul`, `dosen`, `staff`, `setting`.
- **Akademik Mahasiswa:** `mahasiswa`, `matkul_paket`, `kontrak_mk`, `jadwal_mk`, `nilai`, `bimbingan_data`.
- **Kehadiran & Keuangan:** `kehadiran`, `tbl_kehadiran`, `fin_mhs_payment`.
- **Autentikasi:** `user` (`userid varchar(12)`, `roleid=14` untuk mahasiswa, `status='1'` & `aktif='1'`).
- **3 Resource Flutter di Luar `db_bas.sql`:** `berita`, `informasi`, `sertifikat` (masih di MockAPI; buat `database/init/02_extra_tables.sql` jika akan dipindahkan ke MySQL).

### Catatan Mismatch Skema (Wajib Diperhatikan Saat Migrasi)
| Area | Flutter Saat Ini | `db_bas.sql` | Aksi Saat Migrasi |
|---|---|---|---|
| `kontrak_mk` | `KrsApi.submitKrs` kirim `status: 0` | Tidak ada kolom `status` | Tambah kolom `status` di migrasi atau sesuaikan response API. |
| `matkul_paket` | Query `semester_now` | Hanya ada kolom `semester` | Filter pakai `thn_akademik` + `semester` + `kd_progstudi`. |
| `bimbingan_data` | `tugas_akhir` sebagai `String` | `tugas_akhir int NOT NULL` | Mapping judul dari `judul`, bukan `tugas_akhir`. |
| `user` | `userid` sebagai `int` | `userid varchar(12)` | Pertimbangkan migrasi ke `String` jika ada ID non-numerik/leading zero. |

## 3. Kontrak Standar REST API (`api-bas/`)

Semua response (termasuk 400/404/405/500) **wajib JSON** dengan amplop seragam:

```json
// Sukses
{ "status": true, "message": "...", "data": { ... } }

// Gagal
{ "status": false, "message": "Pesan aman untuk client" }
```

- **Server Invariants (`api-bas/`):**
  - Gunakan `r.Context()` pada semua query DB (`QueryContext`, `QueryRowContext`, `ExecContext`).
  - Batasi ukuran body (`http.MaxBytesReader` 1 MB) dan tolak field tak dikenal (`DisallowUnknownFields`).
  - Klasifikasikan `*mysql.MySQLError` (`1062` → `409 Conflict`, `1406` → `400 Bad Request`, lainnya → `500` dengan pesan generik; log error asli hanya di server).
  - Endpoint healthcheck: `GET /health` (memeriksa `DB.PingContext`).
  - CORS header & `OPTIONS` preflight ditangani terpusat di middleware `routes.go`.

## 4. Autentikasi & Keamanan Sesi
- **Saat Ini (Transisi MockAPI):** `AuthApi.verifyLogin` memvalidasi kecocokan eksak `userid` + `pass_sha1`, `roleid == 14`, dan `isStatusAktif`. `SessionService.saveUser` mengosongkan `pass` & `pass_sha1` sebelum disimpan ke `SharedPreferences`.
- **Target Saat Pindah ke `api-bas`:** Gunakan `POST /auth/login` (body JSON, bukan GET query string), ganti SHA-1 dengan bcrypt/argon2 jika dosen mengizinkan, dan kembalikan token sesi untuk header `Authorization: Bearer ...`.

## 5. Resep 5 Langkah Menambah Modul Mingguan

1. **Cek Skema DB:** Periksa definisi kolom & panjang maksimum di `database/init/01_schema.sql` (jika tabel baru di luar dump dosen, tambahkan file bernomor seperti `database/init/02_<nama>.sql`).
2. **Backend Go (`api-bas/`):** Buat struct di `api-bas/models/<modul>.go`, handler CRUD + validasi panjang kolom di `api-bas/controllers/<modul>.go`, dan daftarkan route di `api-bas/routes.go`.
3. **Test Backend:** Tambahkan unit test di `api-bas/controllers/<modul>_test.go` dan jalankan `cd api-bas && go vet ./... && go test -race ./...`.
4. **Integrasi Flutter:** Tambahkan/arahkan endpoint di `lib/config/api_config.dart`, perbarui `lib/models/` + `lib/api/` (dengan `http.Client` injectable), dan tambah unit test `MockClient` di `test/`.
5. **Sinkronisasi Status:** Perbarui tabel matriks & log di `STATUS.md` sebelum commit/PR.
