<p align="center">
  <img src="assets/images/boash.png" alt="Universitas Boash" width="88" />
</p>

<h1 align="center">Boash Academic System (BAS)</h1>

<p align="center">
  <a href="https://github.com/muadzhdz/bas/actions/workflows/build.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/muadzhdz/bas/build.yml?branch=main&style=flat-square&logo=github&label=CI" alt="CI" /></a>
  <a href="https://github.com/muadzhdz/bas/releases"><img src="https://img.shields.io/github/v/release/muadzhdz/bas?style=flat-square&label=release" alt="Release" /></a>
  <img src="https://img.shields.io/badge/flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.47" />
  <img src="https://img.shields.io/badge/go-1.27-00ADD8?style=flat-square&logo=go&logoColor=white" alt="Go 1.27" />
  <img src="https://img.shields.io/badge/mysql-8.4-4479A1?style=flat-square&logo=mysql&logoColor=white" alt="MySQL 8.4" />
</p>

<p align="center">
  Portal akademik mobile mahasiswa Universitas Boash berbasis Flutter, dilengkapi backend REST API Go (<code>api-bas</code>) dan skema MySQL 8.4.
</p>

<table>
  <tr>
    <td><img src="docs/assets/screenshots/01-login.png" alt="Login" width="100%" /></td>
    <td><img src="docs/assets/screenshots/02-home.png" alt="Beranda" width="100%" /></td>
    <td><img src="docs/assets/screenshots/06-krs.png" alt="KRS" width="100%" /></td>
    <td><img src="docs/assets/screenshots/07-khs.png" alt="KHS" width="100%" /></td>
  </tr>
</table>

<details>
<summary>Tampilan modul lainnya (Keuangan, Berita, Info Prodi, Profil)</summary>
<br />
<table>
  <tr>
    <td><img src="docs/assets/screenshots/08-finance.png" alt="Keuangan" width="100%" /></td>
    <td><img src="docs/assets/screenshots/04-berita.png" alt="Warta Boash" width="100%" /></td>
    <td><img src="docs/assets/screenshots/03-info.png" alt="Info Prodi" width="100%" /></td>
    <td><img src="docs/assets/screenshots/05-profil.png" alt="Profil Mahasiswa" width="100%" /></td>
  </tr>
</table>
</details>

## Architecture

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/architecture-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/architecture.png" />
  <img alt="BAS system architecture" src="docs/assets/architecture.png" width="100%" />
</picture>

- **Flutter Client (`lib/`)**: UI Apple-style (Android, iOS, Web) dengan pusat endpoint `lib/config/api_config.dart`, sesi lokal aman (`SessionService`), dan scanner QR presensi (`mobile_scanner`).
- **Go Backend (`api-bas/`)**: REST API `net/http` dengan multi-stage Docker Alpine, `/health`, CORS, graceful shutdown, connection pool, dan validasi kolom ketat.
- **Database (`database/`)**: Skema MySQL 8.4 (`bas`, 17 tabel `InnoDB` + `utf8mb4`) di `database/init/01_schema.sql` yang ter-inisialisasi otomatis via Docker Compose, dengan dump asli referensi di `database/raw/db_bas.sql`.
- **CI/CD & Dev Env**: Nix Flake (`flake.nix`) untuk Flutter + Android/Linux SDK, serta GitHub Actions untuk lint, unit test offline Flutter, `go vet`/`go test -race`, dan rilis APK otomatis.

## Quickstart

### Flutter App

```sh
git clone https://github.com/muadzhdz/bas.git
cd bas
flutter pub get
flutter test
flutter run --dart-define=API_BAS_URL=http://10.0.2.2:8085
```

### Backend `api-bas` + MySQL 8.4

```sh
cd api-bas
cp .env.example .env
make up
curl http://localhost:8085/health
# Swagger UI interaktif: http://localhost:8085/docs
```

## Verification

| Target | Perintah |
| --- | --- |
| Flutter format, analyze & test | `dart format --output=none --set-exit-if-changed lib test && flutter analyze --no-fatal-infos && flutter test` |
| Go vet & unit test | `cd api-bas && make vet && make test` |
| Live CRUD smoke test (17 tabel) | `cd api-bas && make smoke` |
| Reset & init ulang MySQL lokal | `cd api-bas && make clean && make up` |

## Documentation

- [Agent & Engineering Context](AGENTS.md)
- [Progress & Migration Matrix](STATUS.md)
- [System Architecture & API Contract](ARCHITECTURE.md)
- [UI Design System](DESIGN.md)
- [Swagger API Verification Proof (17 Tables / 88 Screenshots)](docs/SWAGGER_PROOF.md)
