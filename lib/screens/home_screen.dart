import 'package:flutter/material.dart';

import '../api/mahasiswa_api.dart';
import '../api/setting_api.dart';
import '../models/mahasiswa_model.dart';
import '../models/setting_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../ui/apple_toast.dart';
import '../widgets/gender_avatar.dart';
import '../widgets/sweet_alert.dart';
import 'bimbingan_screen.dart';
import 'dhs_screen.dart';
import 'finance_screen.dart';
import 'khs_screen.dart';
import 'krs_screen.dart';
import 'presensi_screen.dart';
import 'sertifikat_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(String title) onOpenMenu;
  final VoidCallback? onOpenProfileTab;
  final UserModel? user;

  const HomeScreen({
    super.key,
    required this.onOpenMenu,
    this.onOpenProfileTab,
    this.user,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MahasiswaApi _mahasiswaApi = MahasiswaApi();
  final SettingApi _settingApi = SettingApi();

  MahasiswaModel? _mahasiswa;
  SettingModel? _setting;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final cachedMhs = await SessionService.getMahasiswa();
    final cachedSetting = await SessionService.getSetting();
    if (mounted) {
      setState(() {
        if (cachedMhs != null) _mahasiswa = cachedMhs;
        if (cachedSetting != null) _setting = cachedSetting;
      });
    }

    final npm = widget.user?.userid.toString().trim() ?? '';
    try {
      final results = await Future.wait([
        npm.isEmpty
            ? Future<MahasiswaModel?>.value(null)
            : _mahasiswaApi.fetchMahasiswaByNpm(npm),
        _settingApi.fetchActiveSetting(),
      ]);

      final freshMhs = results[0] as MahasiswaModel?;
      final freshSetting = results[1] as SettingModel?;

      if (freshMhs != null) {
        await SessionService.saveMahasiswa(freshMhs);
      }
      if (freshSetting != null) {
        await SessionService.saveSetting(freshSetting);
      }

      if (mounted) {
        setState(() {
          if (freshMhs != null) _mahasiswa = freshMhs;
          if (freshSetting != null) _setting = freshSetting;
        });
      }
    } catch (_) {}
  }

  Future<void> _openDestination(String label) async {
    if (label == 'KRS' && !(widget.user?.isKrsAktif ?? true)) {
      await SweetAlert.error(
        context: context,
        title: 'Akses KRS Belum Aktif',
        message: 'Silakan hubungi Bagian Keuangan.',
        buttonText: 'Mengerti',
      );
      return;
    }

    if (label == 'Presensi' && !(widget.user?.isAbsenAktif ?? true)) {
      AppleToast.show(
        context,
        title: 'Presensi Dinonaktifkan',
        description:
            'Status akses presensi akun Anda sedang nonaktif (babsen = 0).',
        tone: AppleToastTone.error,
      );
      return;
    }

    final Widget? page = switch (label) {
      'KRS' => KrsScreen(user: widget.user),
      'KHS' => KhsScreen(user: widget.user),
      'DHS' => DhsScreen(user: widget.user),
      'Finance' => FinanceScreen(user: widget.user),
      'Bimbingan' => BimbinganScreen(user: widget.user),
      'Sertifikat' => SertifikatScreen(user: widget.user),
      'Presensi' => PresensiScreen(user: widget.user),
      _ => null,
    };

    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    } else {
      widget.onOpenMenu(label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama.trim()
        : (_mahasiswa?.nama.trim().isNotEmpty == true
              ? _mahasiswa!.nama.trim()
              : 'Mahasiswa');
    final npm = widget.user != null
        ? widget.user!.userid.toString()
        : (_mahasiswa?.npm ?? '-');
    final prodi = _mahasiswa?.namaProdi ?? 'Program Studi';
    final isFemale = _mahasiswa?.isPerempuan ?? true;
    final isAktif = widget.user?.isStatusAktif ?? true;
    final krsAktif = widget.user?.isKrsAktif ?? true;
    final absenAktif = widget.user?.isAbsenAktif ?? true;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppleGlassAppBar(title: 'Beranda', showBack: false),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: _loadDashboardData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            // Apple Wallet–Style BAS Navy & Gold Pass
            AppleEntrance(
              index: 0,
              child: _StudentWalletPass(
                name: fullName,
                npm: npm,
                prodi: prodi,
                kelas: _mahasiswa?.kdKelas ?? '-',
                angkatan: _mahasiswa?.tahunMasuk ?? '-',
                isAktif: isAktif,
                isFemale: isFemale,
                periodeAktif: _setting != null
                    ? 'T.A. ${_setting!.thnAkademik} • ${_setting!.semesterNow.toUpperCase()}'
                    : null,
                onAvatarTap: widget.onOpenProfileTab,
              ),
            ),
            const SizedBox(height: 24),

            // Aksi Utama (2-Column Apple Widget Cards)
            const Padding(
              padding: EdgeInsets.only(left: 6, bottom: 10),
              child: Text('AKSI UTAMA', style: AppText.overline),
            ),
            AppleEntrance(
              index: 1,
              child: Row(
                children: [
                  Expanded(
                    child: _FeaturedAppleTile(
                      icon: Icons.assignment_outlined,
                      title: 'KRS',
                      subtitle: krsAktif
                          ? 'Kontrak mata kuliah'
                          : 'Hubungi Keuangan',
                      badge: krsAktif ? 'Terbuka' : 'Terkunci',
                      badgeTone: krsAktif
                          ? ApplePillTone.success
                          : ApplePillTone.danger,
                      accentBg: krsAktif
                          ? AppColors.navySoft
                          : AppColors.dangerSoft,
                      accentColor: krsAktif ? AppColors.navy : AppColors.danger,
                      onTap: () => _openDestination('KRS'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FeaturedAppleTile(
                      icon: Icons.qr_code_scanner_rounded,
                      title: 'Presensi',
                      subtitle: absenAktif
                          ? 'Scan QR perkuliahan'
                          : 'Akses dinonaktifkan',
                      badge: absenAktif ? 'Aktif' : 'Nonaktif',
                      badgeTone: absenAktif
                          ? ApplePillTone.gold
                          : ApplePillTone.neutral,
                      accentBg: AppColors.goldSoft,
                      accentColor: AppColors.navy,
                      onTap: () => _openDestination('Presensi'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Layanan & Dokumen Akademik (Apple iOS Inset Group)
            AppleEntrance(
              index: 2,
              child: AppleInsetGroup(
                header: 'Dokumen & Layanan',
                children: [
                  _ServiceMenuRow(
                    icon: Icons.fact_check_outlined,
                    iconBg: AppColors.navySoft,
                    iconColor: AppColors.navy,
                    title: 'Kartu Hasil Studi (KHS)',
                    subtitle: 'Transkrip per semester & progres IPK',
                    onTap: () => _openDestination('KHS'),
                  ),
                  _ServiceMenuRow(
                    icon: Icons.description_outlined,
                    iconBg: AppColors.goldSoft,
                    iconColor: AppColors.navy,
                    title: 'Daftar Hasil Studi (DHS)',
                    subtitle: 'Transkrip akademik kumulatif resmi',
                    onTap: () => _openDestination('DHS'),
                  ),
                  _ServiceMenuRow(
                    icon: Icons.receipt_long_outlined,
                    iconBg: AppColors.goldSoft,
                    iconColor: AppColors.navy,
                    title: 'Keuangan & Kwitansi',
                    subtitle: 'Riwayat pembayaran & kwitansi resmi',
                    onTap: () => _openDestination('Finance'),
                  ),
                  _ServiceMenuRow(
                    icon: Icons.verified_outlined,
                    iconBg: AppColors.navySoft,
                    iconColor: AppColors.navy,
                    title: 'Bimbingan & SK Kaprodi',
                    subtitle: 'SK Proposal & SK Tugas Akhir terpisah',
                    onTap: () => _openDestination('Bimbingan'),
                  ),
                  _ServiceMenuRow(
                    icon: Icons.workspace_premium_outlined,
                    iconBg: AppColors.goldSoft,
                    iconColor: AppColors.navy,
                    title: 'Portofolio Sertifikat',
                    subtitle: 'Galeri prestasi & unggah sertifikat',
                    onTap: () => _openDestination('Sertifikat'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Modul Mendatang
            AppleEntrance(
              index: 3,
              child: Row(
                children: [
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      radius: 16,
                      onTap: () => _openDestination('Materi'),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 18,
                            color: AppColors.navy,
                          ),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Materi',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navyDark,
                              ),
                            ),
                          ),
                          ApplePillBadge(
                            label: 'Segera',
                            tone: ApplePillTone.neutral,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      radius: 16,
                      onTap: () => _openDestination('Tugas'),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 18,
                            color: AppColors.navy,
                          ),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Tugas',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navyDark,
                              ),
                            ),
                          ),
                          ApplePillBadge(
                            label: 'Segera',
                            tone: ApplePillTone.neutral,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentWalletPass extends StatelessWidget {
  final String name;
  final String npm;
  final String prodi;
  final String kelas;
  final String angkatan;
  final bool isAktif;
  final bool isFemale;
  final String? periodeAktif;
  final VoidCallback? onAvatarTap;

  const _StudentWalletPass({
    required this.name,
    required this.npm,
    required this.prodi,
    required this.kelas,
    required this.angkatan,
    required this.isAktif,
    required this.isFemale,
    this.periodeAktif,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Image.asset('assets/images/boash.png'),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'UNIVERSITAS BOASH',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.gold,
                      ),
                    ),
                    if (periodeAktif != null)
                      Text(
                        periodeAktif!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9FB0C9),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isAktif
                            ? const Color(0xFF4ADE80)
                            : AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isAktif ? 'Aktif' : 'Nonaktif',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.35,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'NPM $npm',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppText.tabular,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ApplePressable(
                onTap: onAvatarTap,
                child: GenderAvatar(
                  isFemale: isFemale,
                  size: 52,
                  borderColor: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 0.8,
            color: AppColors.white.withValues(alpha: 0.14),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(flex: 3, child: _walletMeta('PROGRAM STUDI', prodi)),
              Expanded(child: _walletMeta('KELAS', kelas, alignEnd: true)),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: _walletMeta('ANGKATAN', angkatan, alignEnd: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _walletMeta(String label, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: Color(0xFF9FB0C9),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

class _FeaturedAppleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final ApplePillTone badgeTone;
  final Color accentBg;
  final Color accentColor;
  final VoidCallback onTap;

  const _FeaturedAppleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeTone,
    required this.accentBg,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppleCard(
      padding: const EdgeInsets.all(15),
      radius: 20,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 21, color: accentColor),
              ),
              ApplePillBadge(label: badge, tone: badgeTone, showDot: true),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: AppColors.navyDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}

class _ServiceMenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ServiceMenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13.5),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19.5, color: iconColor),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                      color: AppColors.navyDark,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: AppColors.subtle,
            ),
          ],
        ),
      ),
    );
  }
}
