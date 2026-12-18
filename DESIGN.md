# DESIGN — Boash Academic System (BAS)

> Sumber kebenaran visual, token warna, tipografi, motion, dan katalog komponen Flutter. Terhubung dengan `AGENTS.md` dan diimplementasikan di `lib/theme/app_theme.dart`, `lib/ui/`, serta `lib/widgets/`.

## 1. Arah Visual
**Apple-Inspired Academic Portal** — bersih, lapang, kontras jelas, dengan identitas institusi Universitas Boash (**Deep Navy `#182B52`** + **Academic Gold `#D3A62A`**) di atas permukaan kanvas terang (`#F2F5FA`).

- Gunakan token dari `AppColors`, `AppText`, dan `AppMotion` (`lib/theme/app_theme.dart`); hindari warna hex ad-hoc baru.
- Latar belakang standar halaman adalah `AppColors.canvas` (`#F2F5FA`) dengan kartu `AppleCard` putih (`#FFFFFF`, radius `20`).

## 2. Token Warna (`AppColors` di `lib/theme/app_theme.dart`)

| Role | Token | Nilai | Penggunaan |
|---|---|---|---|
| Brand Primary | `AppColors.navy` | `#182B52` | AppBar, tombol utama, aksen aktif |
| Brand Dark | `AppColors.navyDark` | `#0F1C36` | Judul besar, heading |
| Brand Soft | `AppColors.navySoft` | `#EAF0FA` | Latar badge / pill info |
| Accent Gold | `AppColors.gold` | `#D3A62A` | Overline, indikator badge, aksen border AppBar |
| Accent Gold Soft | `AppColors.goldSoft` | `#FBF4E2` | Latar highlight emas |
| Canvas | `AppColors.canvas` | `#F2F5FA` | Latar utama `Scaffold` |
| Surface White | `AppColors.white` | `#FFFFFF` | Kartu, dock navigasi, modal option |
| Surface Field | `AppColors.offWhite` | `#F8FAFC` | Isian `TextField`, `AppleSelectTile` |
| Ink Primary | `AppColors.ink` | `#0F172A` | Teks isi utama |
| Ink Secondary | `AppColors.inkSecondary` | `#334155` | Paragraf body |
| Muted / Subtle | `AppColors.muted` / `subtle` | `#64748B` / `#94A3B8` | Caption, metadata, footer |
| Border | `AppColors.border` / `borderStrong` | `#E2E8F0` / `#CBD5E1` | Hairline divider & outline |
| Semantic Success | `AppColors.success` (+ `Soft`/`Border`) | `#15803D` | Lulus, hadir, terverifikasi |
| Semantic Warning | `AppColors.warning` (+ `Soft`/`Border`) | `#B45309` | Menunggu persetujuan |
| Semantic Danger | `AppColors.danger` (+ `Soft`/`Border`) | `#DC2626` | Error, ditolak, aksi destruktif |

## 3. Tipografi & Motion (`AppText`, `AppMotion`)
- **Skala Teks:** `largeTitle` (28/w800), `title` (19/w700), `section` (15.5/w700), `body` (14/w400), `caption` (12/w500), `overline` (10.5/w700).
- **Angka Tabular:** Terapkan `fontFeatures: AppText.tabular` pada NPM, IPK/IPS, SKS, nominal Rupiah, dan jam agar kolom angka selalu sejajar.
- **Kurva & Durasi:** `AppMotion.easeOut` (`Cubic(0.22, 1.0, 0.36, 1.0)`), `easeInOut`; durasi `fast` (`140ms`), `normal` (`240ms`), `medium` (`300ms`).

## 4. Katalog Komponen Reusable (Wajib Dipakai Ulang)

| File | Komponen | Kegunaan |
|---|---|---|
| `lib/ui/apple_chrome.dart` | `AppleGlassAppBar`, `AppleBarAction`, `AppleGlassDock` | AppBar Navy 60px dengan aksen emas & dock navigasi bawah dengan pill indikator |
| `lib/ui/apple_components.dart` | `AppleButton`, `AppleCard`, `ApplePressable`, `ApplePillBadge`, `AppleSegmentedControl`, `AppleSelectTile`, `showApplePickerSheet`, `AppleInsetGroup`, `AppleGroupRow`, `AppleEmptyState`, `AppleEntrance` | Seluruh elemen interaktif, daftar bergaya iOS Settings, picker sheet, dan empty state |
| `lib/ui/apple_toast.dart` | `AppleToast.show(...)` | Notifikasi frosted-glass mengambang di bawah (tone `info`/`success`/`error`, swipe-down) |
| `lib/widgets/shimmer_loading.dart` | `ShimmerListPlaceholder` | Skeleton loading daftar data |
| `lib/widgets/sweet_alert.dart` | `SweetAlert.success` / `error` / `confirm` | Dialog konfirmasi dan feedback aksi kritikal |
| `lib/widgets/gender_avatar.dart` | `GenderAvatar` | Avatar mahasiswa berbasis gender |

## 5. Konvensi UX Halaman Baru
- **Loading:** Gunakan `ShimmerListPlaceholder` (bukan spinner mentah di layar kosong).
- **Kosong / Error:** Gunakan `AppleEmptyState` disertai aksi muat ulang; bedakan state kosong dengan state gagal jaringan.
- **Feedback Taktil:** Gunakan `HapticFeedback.lightImpact()` untuk aksi primer dan `selectionClick()` untuk perubahan tab/pilihan.
- **Async Safety:** Selalu cek `if (!mounted) return;` sebelum memanggil `setState` atau `Navigator` setelah `await`.
