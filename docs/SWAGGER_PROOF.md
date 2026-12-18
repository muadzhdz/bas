# API-BAS — Swagger UI Live Verification Proof (17 Tables / 88 Screenshots)

Bukti eksekusi live seluruh endpoint REST API `api-bas` (`http://localhost:8085/docs`) terhadap MySQL 8.4 (`bas`). Seluruh operasi `POST (201) -> GET (200) -> GET/{id} (200) -> PUT/{id} (200) -> DELETE/{id} (200)` + `GET /health` + `POST /auth/login` lolos 100% tanpa error.

## System Endpoints

| Endpoint | Status | Screenshot |
| --- | --- | --- |
| `GET /docs` (Overview) | `200 OK` | [00-overview.png](assets/swagger/00-overview.png) |
| `GET /health` | `200 OK` | [00-system-health.png](assets/swagger/00-system-health.png) |

<details>
<summary>Lihat Screenshot System Overview & Health</summary>
<br />
<table><tr>
<td><img src="assets/swagger/00-overview.png" alt="Swagger Overview" width="100%" /></td>
<td><img src="assets/swagger/00-system-health.png" alt="GET /health" width="100%" /></td>
</tr></table>
</details>

## Matriks 17 Tabel Database (`bas`)

| # | Tabel | PK | POST | GET List | GET by ID | PUT | DELETE | Ekstra |
| --- | --- | --- | :---: | :---: | :---: | :---: | :---: | :---: |
| 01 | `program_studi` | `kd_progstudi` | [201](assets/swagger/01-program_studi/01-post.png) | [200](assets/swagger/01-program_studi/02-get-list.png) | [200](assets/swagger/01-program_studi/03-get-by-id.png) | [200](assets/swagger/01-program_studi/04-put.png) | [200](assets/swagger/01-program_studi/05-delete.png) | — |
| 02 | `fakultas` | `kd_fakultas` | [201](assets/swagger/02-fakultas/01-post.png) | [200](assets/swagger/02-fakultas/02-get-list.png) | [200](assets/swagger/02-fakultas/03-get-by-id.png) | [200](assets/swagger/02-fakultas/04-put.png) | [200](assets/swagger/02-fakultas/05-delete.png) | — |
| 03 | `kelas` | `kd_kelas` | [201](assets/swagger/03-kelas/01-post.png) | [200](assets/swagger/03-kelas/02-get-list.png) | [200](assets/swagger/03-kelas/03-get-by-id.png) | [200](assets/swagger/03-kelas/04-put.png) | [200](assets/swagger/03-kelas/05-delete.png) | — |
| 04 | `matkul` | `kd_matkul` | [201](assets/swagger/04-matkul/01-post.png) | [200](assets/swagger/04-matkul/02-get-list.png) | [200](assets/swagger/04-matkul/03-get-by-id.png) | [200](assets/swagger/04-matkul/04-put.png) | [200](assets/swagger/04-matkul/05-delete.png) | — |
| 05 | `dosen` | `nip` | [201](assets/swagger/05-dosen/01-post.png) | [200](assets/swagger/05-dosen/02-get-list.png) | [200](assets/swagger/05-dosen/03-get-by-id.png) | [200](assets/swagger/05-dosen/04-put.png) | [200](assets/swagger/05-dosen/05-delete.png) | — |
| 06 | `staff` | `nip` | [201](assets/swagger/06-staff/01-post.png) | [200](assets/swagger/06-staff/02-get-list.png) | [200](assets/swagger/06-staff/03-get-by-id.png) | [200](assets/swagger/06-staff/04-put.png) | [200](assets/swagger/06-staff/05-delete.png) | — |
| 07 | `setting` | `id` | [201](assets/swagger/07-setting/01-post.png) | [200](assets/swagger/07-setting/02-get-list.png) | [200](assets/swagger/07-setting/03-get-by-id.png) | [200](assets/swagger/07-setting/04-put.png) | [200](assets/swagger/07-setting/05-delete.png) | — |
| 08 | `mahasiswa` | `npm` | [201](assets/swagger/08-mahasiswa/01-post.png) | [200](assets/swagger/08-mahasiswa/02-get-list.png) | [200](assets/swagger/08-mahasiswa/03-get-by-id.png) | [200](assets/swagger/08-mahasiswa/04-put.png) | [200](assets/swagger/08-mahasiswa/05-delete.png) | — |
| 09 | `matkul_paket` | `id` | [201](assets/swagger/09-matkul_paket/01-post.png) | [200](assets/swagger/09-matkul_paket/02-get-list.png) | [200](assets/swagger/09-matkul_paket/03-get-by-id.png) | [200](assets/swagger/09-matkul_paket/04-put.png) | [200](assets/swagger/09-matkul_paket/05-delete.png) | — |
| 10 | `kontrak_mk` | `id` | [201](assets/swagger/10-kontrak_mk/01-post.png) | [200](assets/swagger/10-kontrak_mk/02-get-list.png) | [200](assets/swagger/10-kontrak_mk/03-get-by-id.png) | [200](assets/swagger/10-kontrak_mk/04-put.png) | [200](assets/swagger/10-kontrak_mk/05-delete.png) | — |
| 11 | `jadwal_mk` | `id` | [201](assets/swagger/11-jadwal_mk/01-post.png) | [200](assets/swagger/11-jadwal_mk/02-get-list.png) | [200](assets/swagger/11-jadwal_mk/03-get-by-id.png) | [200](assets/swagger/11-jadwal_mk/04-put.png) | [200](assets/swagger/11-jadwal_mk/05-delete.png) | — |
| 12 | `nilai` | `id` | [201](assets/swagger/12-nilai/01-post.png) | [200](assets/swagger/12-nilai/02-get-list.png) | [200](assets/swagger/12-nilai/03-get-by-id.png) | [200](assets/swagger/12-nilai/04-put.png) | [200](assets/swagger/12-nilai/05-delete.png) | — |
| 13 | `bimbingan_data` | `kd_bimbingan` | [201](assets/swagger/13-bimbingan_data/01-post.png) | [200](assets/swagger/13-bimbingan_data/02-get-list.png) | [200](assets/swagger/13-bimbingan_data/03-get-by-id.png) | [200](assets/swagger/13-bimbingan_data/04-put.png) | [200](assets/swagger/13-bimbingan_data/05-delete.png) | — |
| 14 | `kehadiran` | `id` | [201](assets/swagger/14-kehadiran/01-post.png) | [200](assets/swagger/14-kehadiran/02-get-list.png) | [200](assets/swagger/14-kehadiran/03-get-by-id.png) | [200](assets/swagger/14-kehadiran/04-put.png) | [200](assets/swagger/14-kehadiran/05-delete.png) | — |
| 15 | `tbl_kehadiran` | `kd_kehadiran` | [201](assets/swagger/15-tbl_kehadiran/01-post.png) | [200](assets/swagger/15-tbl_kehadiran/02-get-list.png) | [200](assets/swagger/15-tbl_kehadiran/03-get-by-id.png) | [200](assets/swagger/15-tbl_kehadiran/04-put.png) | [200](assets/swagger/15-tbl_kehadiran/05-delete.png) | — |
| 16 | `fin_mhs_payment` | `nid` | [201](assets/swagger/16-fin_mhs_payment/01-post.png) | [200](assets/swagger/16-fin_mhs_payment/02-get-list.png) | [200](assets/swagger/16-fin_mhs_payment/03-get-by-id.png) | [200](assets/swagger/16-fin_mhs_payment/04-put.png) | [200](assets/swagger/16-fin_mhs_payment/05-delete.png) | — |
| 17 | `user` | `userid` | [201](assets/swagger/17-user/01-post.png) | [200](assets/swagger/17-user/02-get-list.png) | [200](assets/swagger/17-user/03-get-by-id.png) | [200](assets/swagger/17-user/05-put.png) | [200](assets/swagger/17-user/06-delete.png) | [POST /auth/login](assets/swagger/17-user/04-auth-login.png) |

## Galeri Detail per Tabel

<details>
<summary><strong>01. <code>/program_studi</code></strong> (PK: <code>kd_progstudi</code> — POST, GET, GET/{kd_progstudi}, PUT, DELETE)</summary>
<br />
#### `POST /program_studi (201)`
<img src="assets/swagger/01-program_studi/01-post.png" alt="POST /program_studi (201)" width="100%" />

#### `GET /program_studi (200)`
<img src="assets/swagger/01-program_studi/02-get-list.png" alt="GET /program_studi (200)" width="100%" />

#### `GET /program_studi/{kd_progstudi} (200)`
<img src="assets/swagger/01-program_studi/03-get-by-id.png" alt="GET /program_studi/{kd_progstudi} (200)" width="100%" />

#### `PUT /program_studi/{kd_progstudi} (200)`
<img src="assets/swagger/01-program_studi/04-put.png" alt="PUT /program_studi/{kd_progstudi} (200)" width="100%" />

#### `DELETE /program_studi/{kd_progstudi} (200)`
<img src="assets/swagger/01-program_studi/05-delete.png" alt="DELETE /program_studi/{kd_progstudi} (200)" width="100%" />

</details>

<details>
<summary><strong>02. <code>/fakultas</code></strong> (PK: <code>kd_fakultas</code> — POST, GET, GET/{kd_fakultas}, PUT, DELETE)</summary>
<br />
#### `POST /fakultas (201)`
<img src="assets/swagger/02-fakultas/01-post.png" alt="POST /fakultas (201)" width="100%" />

#### `GET /fakultas (200)`
<img src="assets/swagger/02-fakultas/02-get-list.png" alt="GET /fakultas (200)" width="100%" />

#### `GET /fakultas/{kd_fakultas} (200)`
<img src="assets/swagger/02-fakultas/03-get-by-id.png" alt="GET /fakultas/{kd_fakultas} (200)" width="100%" />

#### `PUT /fakultas/{kd_fakultas} (200)`
<img src="assets/swagger/02-fakultas/04-put.png" alt="PUT /fakultas/{kd_fakultas} (200)" width="100%" />

#### `DELETE /fakultas/{kd_fakultas} (200)`
<img src="assets/swagger/02-fakultas/05-delete.png" alt="DELETE /fakultas/{kd_fakultas} (200)" width="100%" />

</details>

<details>
<summary><strong>03. <code>/kelas</code></strong> (PK: <code>kd_kelas</code> — POST, GET, GET/{kd_kelas}, PUT, DELETE)</summary>
<br />
#### `POST /kelas (201)`
<img src="assets/swagger/03-kelas/01-post.png" alt="POST /kelas (201)" width="100%" />

#### `GET /kelas (200)`
<img src="assets/swagger/03-kelas/02-get-list.png" alt="GET /kelas (200)" width="100%" />

#### `GET /kelas/{kd_kelas} (200)`
<img src="assets/swagger/03-kelas/03-get-by-id.png" alt="GET /kelas/{kd_kelas} (200)" width="100%" />

#### `PUT /kelas/{kd_kelas} (200)`
<img src="assets/swagger/03-kelas/04-put.png" alt="PUT /kelas/{kd_kelas} (200)" width="100%" />

#### `DELETE /kelas/{kd_kelas} (200)`
<img src="assets/swagger/03-kelas/05-delete.png" alt="DELETE /kelas/{kd_kelas} (200)" width="100%" />

</details>

<details>
<summary><strong>04. <code>/matkul</code></strong> (PK: <code>kd_matkul</code> — POST, GET, GET/{kd_matkul}, PUT, DELETE)</summary>
<br />
#### `POST /matkul (201)`
<img src="assets/swagger/04-matkul/01-post.png" alt="POST /matkul (201)" width="100%" />

#### `GET /matkul (200)`
<img src="assets/swagger/04-matkul/02-get-list.png" alt="GET /matkul (200)" width="100%" />

#### `GET /matkul/{kd_matkul} (200)`
<img src="assets/swagger/04-matkul/03-get-by-id.png" alt="GET /matkul/{kd_matkul} (200)" width="100%" />

#### `PUT /matkul/{kd_matkul} (200)`
<img src="assets/swagger/04-matkul/04-put.png" alt="PUT /matkul/{kd_matkul} (200)" width="100%" />

#### `DELETE /matkul/{kd_matkul} (200)`
<img src="assets/swagger/04-matkul/05-delete.png" alt="DELETE /matkul/{kd_matkul} (200)" width="100%" />

</details>

<details>
<summary><strong>05. <code>/dosen</code></strong> (PK: <code>nip</code> — POST, GET, GET/{nip}, PUT, DELETE)</summary>
<br />
#### `POST /dosen (201)`
<img src="assets/swagger/05-dosen/01-post.png" alt="POST /dosen (201)" width="100%" />

#### `GET /dosen (200)`
<img src="assets/swagger/05-dosen/02-get-list.png" alt="GET /dosen (200)" width="100%" />

#### `GET /dosen/{nip} (200)`
<img src="assets/swagger/05-dosen/03-get-by-id.png" alt="GET /dosen/{nip} (200)" width="100%" />

#### `PUT /dosen/{nip} (200)`
<img src="assets/swagger/05-dosen/04-put.png" alt="PUT /dosen/{nip} (200)" width="100%" />

#### `DELETE /dosen/{nip} (200)`
<img src="assets/swagger/05-dosen/05-delete.png" alt="DELETE /dosen/{nip} (200)" width="100%" />

</details>

<details>
<summary><strong>06. <code>/staff</code></strong> (PK: <code>nip</code> — POST, GET, GET/{nip}, PUT, DELETE)</summary>
<br />
#### `POST /staff (201)`
<img src="assets/swagger/06-staff/01-post.png" alt="POST /staff (201)" width="100%" />

#### `GET /staff (200)`
<img src="assets/swagger/06-staff/02-get-list.png" alt="GET /staff (200)" width="100%" />

#### `GET /staff/{nip} (200)`
<img src="assets/swagger/06-staff/03-get-by-id.png" alt="GET /staff/{nip} (200)" width="100%" />

#### `PUT /staff/{nip} (200)`
<img src="assets/swagger/06-staff/04-put.png" alt="PUT /staff/{nip} (200)" width="100%" />

#### `DELETE /staff/{nip} (200)`
<img src="assets/swagger/06-staff/05-delete.png" alt="DELETE /staff/{nip} (200)" width="100%" />

</details>

<details>
<summary><strong>07. <code>/setting</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /setting (201)`
<img src="assets/swagger/07-setting/01-post.png" alt="POST /setting (201)" width="100%" />

#### `GET /setting (200)`
<img src="assets/swagger/07-setting/02-get-list.png" alt="GET /setting (200)" width="100%" />

#### `GET /setting/{id} (200)`
<img src="assets/swagger/07-setting/03-get-by-id.png" alt="GET /setting/{id} (200)" width="100%" />

#### `PUT /setting/{id} (200)`
<img src="assets/swagger/07-setting/04-put.png" alt="PUT /setting/{id} (200)" width="100%" />

#### `DELETE /setting/{id} (200)`
<img src="assets/swagger/07-setting/05-delete.png" alt="DELETE /setting/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>08. <code>/mahasiswa</code></strong> (PK: <code>npm</code> — POST, GET, GET/{npm}, PUT, DELETE)</summary>
<br />
#### `POST /mahasiswa (201)`
<img src="assets/swagger/08-mahasiswa/01-post.png" alt="POST /mahasiswa (201)" width="100%" />

#### `GET /mahasiswa (200)`
<img src="assets/swagger/08-mahasiswa/02-get-list.png" alt="GET /mahasiswa (200)" width="100%" />

#### `GET /mahasiswa/{npm} (200)`
<img src="assets/swagger/08-mahasiswa/03-get-by-id.png" alt="GET /mahasiswa/{npm} (200)" width="100%" />

#### `PUT /mahasiswa/{npm} (200)`
<img src="assets/swagger/08-mahasiswa/04-put.png" alt="PUT /mahasiswa/{npm} (200)" width="100%" />

#### `DELETE /mahasiswa/{npm} (200)`
<img src="assets/swagger/08-mahasiswa/05-delete.png" alt="DELETE /mahasiswa/{npm} (200)" width="100%" />

</details>

<details>
<summary><strong>09. <code>/matkul_paket</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /matkul_paket (201)`
<img src="assets/swagger/09-matkul_paket/01-post.png" alt="POST /matkul_paket (201)" width="100%" />

#### `GET /matkul_paket (200)`
<img src="assets/swagger/09-matkul_paket/02-get-list.png" alt="GET /matkul_paket (200)" width="100%" />

#### `GET /matkul_paket/{id} (200)`
<img src="assets/swagger/09-matkul_paket/03-get-by-id.png" alt="GET /matkul_paket/{id} (200)" width="100%" />

#### `PUT /matkul_paket/{id} (200)`
<img src="assets/swagger/09-matkul_paket/04-put.png" alt="PUT /matkul_paket/{id} (200)" width="100%" />

#### `DELETE /matkul_paket/{id} (200)`
<img src="assets/swagger/09-matkul_paket/05-delete.png" alt="DELETE /matkul_paket/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>10. <code>/kontrak_mk</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /kontrak_mk (201)`
<img src="assets/swagger/10-kontrak_mk/01-post.png" alt="POST /kontrak_mk (201)" width="100%" />

#### `GET /kontrak_mk (200)`
<img src="assets/swagger/10-kontrak_mk/02-get-list.png" alt="GET /kontrak_mk (200)" width="100%" />

#### `GET /kontrak_mk/{id} (200)`
<img src="assets/swagger/10-kontrak_mk/03-get-by-id.png" alt="GET /kontrak_mk/{id} (200)" width="100%" />

#### `PUT /kontrak_mk/{id} (200)`
<img src="assets/swagger/10-kontrak_mk/04-put.png" alt="PUT /kontrak_mk/{id} (200)" width="100%" />

#### `DELETE /kontrak_mk/{id} (200)`
<img src="assets/swagger/10-kontrak_mk/05-delete.png" alt="DELETE /kontrak_mk/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>11. <code>/jadwal_mk</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /jadwal_mk (201)`
<img src="assets/swagger/11-jadwal_mk/01-post.png" alt="POST /jadwal_mk (201)" width="100%" />

#### `GET /jadwal_mk (200)`
<img src="assets/swagger/11-jadwal_mk/02-get-list.png" alt="GET /jadwal_mk (200)" width="100%" />

#### `GET /jadwal_mk/{id} (200)`
<img src="assets/swagger/11-jadwal_mk/03-get-by-id.png" alt="GET /jadwal_mk/{id} (200)" width="100%" />

#### `PUT /jadwal_mk/{id} (200)`
<img src="assets/swagger/11-jadwal_mk/04-put.png" alt="PUT /jadwal_mk/{id} (200)" width="100%" />

#### `DELETE /jadwal_mk/{id} (200)`
<img src="assets/swagger/11-jadwal_mk/05-delete.png" alt="DELETE /jadwal_mk/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>12. <code>/nilai</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /nilai (201)`
<img src="assets/swagger/12-nilai/01-post.png" alt="POST /nilai (201)" width="100%" />

#### `GET /nilai (200)`
<img src="assets/swagger/12-nilai/02-get-list.png" alt="GET /nilai (200)" width="100%" />

#### `GET /nilai/{id} (200)`
<img src="assets/swagger/12-nilai/03-get-by-id.png" alt="GET /nilai/{id} (200)" width="100%" />

#### `PUT /nilai/{id} (200)`
<img src="assets/swagger/12-nilai/04-put.png" alt="PUT /nilai/{id} (200)" width="100%" />

#### `DELETE /nilai/{id} (200)`
<img src="assets/swagger/12-nilai/05-delete.png" alt="DELETE /nilai/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>13. <code>/bimbingan_data</code></strong> (PK: <code>kd_bimbingan</code> — POST, GET, GET/{kd_bimbingan}, PUT, DELETE)</summary>
<br />
#### `POST /bimbingan_data (201)`
<img src="assets/swagger/13-bimbingan_data/01-post.png" alt="POST /bimbingan_data (201)" width="100%" />

#### `GET /bimbingan_data (200)`
<img src="assets/swagger/13-bimbingan_data/02-get-list.png" alt="GET /bimbingan_data (200)" width="100%" />

#### `GET /bimbingan_data/{kd_bimbingan} (200)`
<img src="assets/swagger/13-bimbingan_data/03-get-by-id.png" alt="GET /bimbingan_data/{kd_bimbingan} (200)" width="100%" />

#### `PUT /bimbingan_data/{kd_bimbingan} (200)`
<img src="assets/swagger/13-bimbingan_data/04-put.png" alt="PUT /bimbingan_data/{kd_bimbingan} (200)" width="100%" />

#### `DELETE /bimbingan_data/{kd_bimbingan} (200)`
<img src="assets/swagger/13-bimbingan_data/05-delete.png" alt="DELETE /bimbingan_data/{kd_bimbingan} (200)" width="100%" />

</details>

<details>
<summary><strong>14. <code>/kehadiran</code></strong> (PK: <code>id</code> — POST, GET, GET/{id}, PUT, DELETE)</summary>
<br />
#### `POST /kehadiran (201)`
<img src="assets/swagger/14-kehadiran/01-post.png" alt="POST /kehadiran (201)" width="100%" />

#### `GET /kehadiran (200)`
<img src="assets/swagger/14-kehadiran/02-get-list.png" alt="GET /kehadiran (200)" width="100%" />

#### `GET /kehadiran/{id} (200)`
<img src="assets/swagger/14-kehadiran/03-get-by-id.png" alt="GET /kehadiran/{id} (200)" width="100%" />

#### `PUT /kehadiran/{id} (200)`
<img src="assets/swagger/14-kehadiran/04-put.png" alt="PUT /kehadiran/{id} (200)" width="100%" />

#### `DELETE /kehadiran/{id} (200)`
<img src="assets/swagger/14-kehadiran/05-delete.png" alt="DELETE /kehadiran/{id} (200)" width="100%" />

</details>

<details>
<summary><strong>15. <code>/tbl_kehadiran</code></strong> (PK: <code>kd_kehadiran</code> — POST, GET, GET/{kd_kehadiran}, PUT, DELETE)</summary>
<br />
#### `POST /tbl_kehadiran (201)`
<img src="assets/swagger/15-tbl_kehadiran/01-post.png" alt="POST /tbl_kehadiran (201)" width="100%" />

#### `GET /tbl_kehadiran (200)`
<img src="assets/swagger/15-tbl_kehadiran/02-get-list.png" alt="GET /tbl_kehadiran (200)" width="100%" />

#### `GET /tbl_kehadiran/{kd_kehadiran} (200)`
<img src="assets/swagger/15-tbl_kehadiran/03-get-by-id.png" alt="GET /tbl_kehadiran/{kd_kehadiran} (200)" width="100%" />

#### `PUT /tbl_kehadiran/{kd_kehadiran} (200)`
<img src="assets/swagger/15-tbl_kehadiran/04-put.png" alt="PUT /tbl_kehadiran/{kd_kehadiran} (200)" width="100%" />

#### `DELETE /tbl_kehadiran/{kd_kehadiran} (200)`
<img src="assets/swagger/15-tbl_kehadiran/05-delete.png" alt="DELETE /tbl_kehadiran/{kd_kehadiran} (200)" width="100%" />

</details>

<details>
<summary><strong>16. <code>/fin_mhs_payment</code></strong> (PK: <code>nid</code> — POST, GET, GET/{nid}, PUT, DELETE)</summary>
<br />
#### `POST /fin_mhs_payment (201)`
<img src="assets/swagger/16-fin_mhs_payment/01-post.png" alt="POST /fin_mhs_payment (201)" width="100%" />

#### `GET /fin_mhs_payment (200)`
<img src="assets/swagger/16-fin_mhs_payment/02-get-list.png" alt="GET /fin_mhs_payment (200)" width="100%" />

#### `GET /fin_mhs_payment/{nid} (200)`
<img src="assets/swagger/16-fin_mhs_payment/03-get-by-id.png" alt="GET /fin_mhs_payment/{nid} (200)" width="100%" />

#### `PUT /fin_mhs_payment/{nid} (200)`
<img src="assets/swagger/16-fin_mhs_payment/04-put.png" alt="PUT /fin_mhs_payment/{nid} (200)" width="100%" />

#### `DELETE /fin_mhs_payment/{nid} (200)`
<img src="assets/swagger/16-fin_mhs_payment/05-delete.png" alt="DELETE /fin_mhs_payment/{nid} (200)" width="100%" />

</details>

<details>
<summary><strong>17. <code>/user</code></strong> (PK: <code>userid</code> — POST, GET, GET/{userid}, PUT, DELETE)</summary>
<br />
#### `POST /user (201)`
<img src="assets/swagger/17-user/01-post.png" alt="POST /user (201)" width="100%" />

#### `GET /user (200)`
<img src="assets/swagger/17-user/02-get-list.png" alt="GET /user (200)" width="100%" />

#### `GET /user/{userid} (200)`
<img src="assets/swagger/17-user/03-get-by-id.png" alt="GET /user/{userid} (200)" width="100%" />

#### `POST /auth/login (200)`
<img src="assets/swagger/17-user/04-auth-login.png" alt="POST /auth/login (200)" width="100%" />

#### `PUT /user/{userid} (200)`
<img src="assets/swagger/17-user/05-put.png" alt="PUT /user/{userid} (200)" width="100%" />

#### `DELETE /user/{userid} (200)`
<img src="assets/swagger/17-user/06-delete.png" alt="DELETE /user/{userid} (200)" width="100%" />

</details>
