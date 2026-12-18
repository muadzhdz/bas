import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/mahasiswa_api.dart';
import '../models/mahasiswa_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../ui/apple_toast.dart';
import '../widgets/gender_avatar.dart';
import '../widgets/shimmer_loading.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  final UserModel? user;

  const ProfileScreen({super.key, required this.onLogout, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final MahasiswaApi _mahasiswaApi = MahasiswaApi();
  MahasiswaModel? _mahasiswa;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isAcademicExpanded = false;
  bool _isPersonalExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final cached = await SessionService.getMahasiswa();
    if (mounted && cached != null) {
      setState(() {
        _mahasiswa = cached;
        _isLoading = false;
      });
    }

    final npm = widget.user?.userid.toString().trim() ?? '';
    if (npm.isEmpty) {
      if (mounted && _mahasiswa == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Sesi pengguna tidak ditemukan. Silakan login ulang.';
        });
      }
      return;
    }
    try {
      final fresh = await _mahasiswaApi.fetchMahasiswaByNpm(npm);
      if (mounted) {
        if (fresh != null) {
          await SessionService.saveMahasiswa(fresh);
          if (!mounted) return;
          setState(() {
            _mahasiswa = fresh;
            _isLoading = false;
            _errorMessage = null;
          });
        } else if (_mahasiswa == null) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Data profil mahasiswa tidak ditemukan.';
          });
        }
      }
    } catch (_) {
      if (mounted && _mahasiswa == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat profil mahasiswa.';
        });
      }
    }
  }

  void _copyValue(String label, String value) {
    if (value == '-' || value.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: value));
    AppleToast.show(
      context,
      title: '$label disalin',
      description: value,
      tone: AppleToastTone.success,
    );
  }

  void _openInteractiveKtm(BuildContext context) {
    final name = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama.trim()
        : (_mahasiswa?.nama.trim().isNotEmpty == true ? _mahasiswa!.nama : '-');
    final npm = widget.user != null
        ? widget.user!.userid.toString()
        : (_mahasiswa?.npm ?? '-');
    final prodi = _mahasiswa?.namaProdi ?? '-';
    final jenjang = _mahasiswa?.jenjangFormatted ?? '-';
    final angkatan = _mahasiswa?.tahunMasuk ?? '-';
    final isFemale = _mahasiswa?.isPerempuan ?? false;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup KTM',
      barrierColor: AppColors.navyDark.withValues(alpha: 0.55),
      transitionDuration: AppMotion.normal,
      pageBuilder: (ctx, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: Colors.transparent,
            child: _FlipKtmDialog(
              name: name,
              npm: npm,
              prodi: prodi,
              jenjang: jenjang,
              angkatan: angkatan,
              isFemale: isFemale,
            ),
          ),
        ),
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeOut,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _handleLogout() {
    HapticFeedback.lightImpact();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama.trim()
        : (_mahasiswa?.nama.trim().isNotEmpty == true ? _mahasiswa!.nama : '-');
    final displayNpm = widget.user != null
        ? widget.user!.userid.toString()
        : (_mahasiswa?.npm.trim().isNotEmpty == true ? _mahasiswa!.npm : '-');
    final prodi = _mahasiswa?.namaProdi ?? '-';
    final jenjang = _mahasiswa?.jenjangFormatted ?? '-';
    final isFemale = _mahasiswa?.isPerempuan ?? false;
    final isAktif = _mahasiswa?.isAktif ?? (widget.user?.isStatusAktif ?? true);

    final email = _mahasiswa?.email.isNotEmpty == true
        ? _mahasiswa!.email
        : (displayNpm != '-' ? '$displayNpm@boash.ac.id' : '-');
    final hp = _mahasiswa?.handphone.isNotEmpty == true
        ? _mahasiswa!.handphone
        : '-';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppleGlassAppBar(
        title: 'Profil Mahasiswa',
        showBack: false,
      ),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: _loadProfile,
        child: _isLoading && _mahasiswa == null
            ? const ShimmerListPlaceholder(itemCount: 4, cardHeight: 80)
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  if (_errorMessage != null && _mahasiswa == null) ...[
                    AppleEmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Gagal Memuat Profil',
                      subtitle: _errorMessage!,
                      actionLabel: 'Coba Lagi',
                      onAction: _loadProfile,
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Apple Account Header Card
                  AppleCard(
                    padding: const EdgeInsets.all(18),
                    radius: 22,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GenderAvatar(
                              isFemale: isFemale,
                              size: 62,
                              borderColor: AppColors.gold,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.3,
                                      color: AppColors.navyDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  GestureDetector(
                                    onTap: () => _copyValue('NPM', displayNpm),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'NPM $displayNpm',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: AppText.tabular,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.copy_rounded,
                                          size: 12.5,
                                          color: AppColors.subtle,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      ApplePillBadge(
                                        label: isAktif ? 'Aktif' : 'Nonaktif',
                                        tone: isAktif
                                            ? ApplePillTone.success
                                            : ApplePillTone.danger,
                                        showDot: true,
                                      ),
                                      ApplePillBadge(
                                        label:
                                            'Kelas ${_mahasiswa?.kdKelas ?? "-"}',
                                        tone: ApplePillTone.gold,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppleButton(
                          label: 'Lihat KTM Digital (3D Flip)',
                          icon: Icons.badge_outlined,
                          style: AppleButtonStyle.gold,
                          height: 44,
                          onPressed: () => _openInteractiveKtm(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Accordion: Informasi Akademik (collapsed by default)
                  _CollapsibleProfileSection(
                    icon: Icons.school_outlined,
                    iconBg: AppColors.navySoft,
                    iconColor: AppColors.navy,
                    title: 'Informasi Akademik',
                    subtitle: prodi != '-'
                        ? '$prodi • $jenjang'
                        : 'Program studi, angkatan & status akses',
                    isExpanded: _isAcademicExpanded,
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      setState(
                        () => _isAcademicExpanded = !_isAcademicExpanded,
                      );
                    },
                    children: [
                      AppleGroupRow(
                        icon: Icons.account_balance_outlined,
                        label: 'Program Studi',
                        value: prodi,
                      ),
                      AppleGroupRow(
                        icon: Icons.school_outlined,
                        label: 'Jenjang',
                        value: jenjang,
                      ),
                      AppleGroupRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Angkatan',
                        value: _mahasiswa?.tahunMasuk ?? '-',
                      ),
                      AppleGroupRow(
                        icon: Icons.assignment_outlined,
                        label: 'Akses KRS',
                        trailing: ApplePillBadge(
                          label: (widget.user?.isKrsAktif ?? false)
                              ? 'Aktif'
                              : 'Dibatasi',
                          tone: (widget.user?.isKrsAktif ?? false)
                              ? ApplePillTone.success
                              : ApplePillTone.danger,
                        ),
                      ),
                      AppleGroupRow(
                        icon: Icons.qr_code_scanner_rounded,
                        label: 'Akses Presensi',
                        trailing: ApplePillBadge(
                          label: (widget.user?.isAbsenAktif ?? false)
                              ? 'Aktif'
                              : 'Dibatasi',
                          tone: (widget.user?.isAbsenAktif ?? false)
                              ? ApplePillTone.success
                              : ApplePillTone.danger,
                        ),
                      ),
                      AppleGroupRow(
                        icon: Icons.fact_check_outlined,
                        label: 'Akses Ujian',
                        trailing: ApplePillBadge(
                          label: (widget.user?.isUjianAktif ?? false)
                              ? 'Aktif'
                              : 'Dibatasi',
                          tone: (widget.user?.isUjianAktif ?? false)
                              ? ApplePillTone.success
                              : ApplePillTone.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Accordion: Data Pribadi & Kontak (collapsed by default)
                  _CollapsibleProfileSection(
                    icon: Icons.person_outline_rounded,
                    iconBg: AppColors.goldSoft,
                    iconColor: AppColors.navy,
                    title: 'Data Pribadi & Kontak',
                    subtitle: 'Biodata, email, nomor HP & domisili',
                    isExpanded: _isPersonalExpanded,
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      setState(
                        () => _isPersonalExpanded = !_isPersonalExpanded,
                      );
                    },
                    children: [
                      AppleGroupRow(
                        icon: Icons.wc_outlined,
                        iconBg: AppColors.goldSoft,
                        label: 'Jenis Kelamin',
                        value: _mahasiswa?.jenisKelaminFormatted ?? '-',
                      ),
                      AppleGroupRow(
                        icon: Icons.cake_outlined,
                        iconBg: AppColors.goldSoft,
                        label: 'Tempat, Tgl Lahir',
                        value: _mahasiswa?.ttlFormatted ?? '-',
                      ),
                      AppleGroupRow(
                        icon: Icons.mosque_outlined,
                        iconBg: AppColors.goldSoft,
                        label: 'Agama',
                        value: _mahasiswa?.agama.isNotEmpty == true
                            ? _mahasiswa!.agama
                            : '-',
                      ),
                      AppleGroupRow(
                        icon: Icons.email_outlined,
                        iconBg: AppColors.navySoft,
                        label: 'Email',
                        value: email,
                        trailing: const Icon(
                          Icons.copy_rounded,
                          size: 14,
                          color: AppColors.subtle,
                        ),
                        onTap: () => _copyValue('Email', email),
                      ),
                      AppleGroupRow(
                        icon: Icons.phone_outlined,
                        iconBg: AppColors.navySoft,
                        label: 'No. Handphone',
                        value: hp,
                        trailing: const Icon(
                          Icons.copy_rounded,
                          size: 14,
                          color: AppColors.subtle,
                        ),
                        onTap: () => _copyValue('No. Handphone', hp),
                      ),
                      AppleGroupRow(
                        icon: Icons.home_outlined,
                        iconBg: AppColors.goldSoft,
                        label: 'Domisili',
                        value: _mahasiswa?.alamatLengkap ?? '-',
                      ),
                      AppleGroupRow(
                        icon: Icons.domain_outlined,
                        iconBg: AppColors.goldSoft,
                        label: 'Asal Sekolah',
                        value: _mahasiswa?.asalSekolah.isNotEmpty == true
                            ? _mahasiswa!.asalSekolah
                            : '-',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  AppleButton(
                    label: 'Keluar dari Akun',
                    icon: Icons.logout_rounded,
                    style: AppleButtonStyle.destructive,
                    onPressed: _handleLogout,
                  ),
                ],
              ),
      ),
    );
  }
}

/// Kartu informasi profil yang tersembunyi secara default dan dapat
/// dibuka/tutup dengan animasi Apple fluid yang halus dan bersih.
class _CollapsibleProfileSection extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isExpanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const _CollapsibleProfileSection({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isExpanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded
              ? AppColors.navy.withValues(alpha: 0.14)
              : AppColors.border,
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onToggle,
              splashColor: AppColors.navy.withValues(alpha: 0.04),
              highlightColor: AppColors.navy.withValues(alpha: 0.03),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(icon, size: 18, color: iconColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: AppColors.navyDark,
                            ),
                          ),
                          const SizedBox(height: 1.5),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 0.8),
                      ),
                      child: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: AppMotion.normal,
                        curve: AppMotion.easeOut,
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.medium,
              curve: AppMotion.easeOut,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? AnimatedOpacity(
                      opacity: isExpanded ? 1.0 : 0.0,
                      duration: AppMotion.normal,
                      curve: AppMotion.easeOut,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Divider(
                            height: 1,
                            thickness: 0.8,
                            color: AppColors.border,
                          ),
                          for (int i = 0; i < children.length; i++) ...[
                            children[i],
                            if (i < children.length - 1)
                              const Divider(
                                height: 1,
                                thickness: 0.7,
                                indent: 56,
                                color: AppColors.border,
                              ),
                          ],
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu KTM Digital dengan animasi 3D Perspective Flip (palet Navy & Gold).
class _FlipKtmDialog extends StatefulWidget {
  final String name;
  final String npm;
  final String prodi;
  final String jenjang;
  final String angkatan;
  final bool isFemale;

  const _FlipKtmDialog({
    required this.name,
    required this.npm,
    required this.prodi,
    required this.jenjang,
    required this.angkatan,
    required this.isFemale,
  });

  @override
  State<_FlipKtmDialog> createState() => _FlipKtmDialogState();
}

class _FlipKtmDialogState extends State<_FlipKtmDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    HapticFeedback.lightImpact();
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _flip,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final curved = AppMotion.easeInOut.transform(_controller.value);
              final angle = curved * math.pi;
              final showBack = angle > (math.pi / 2);

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _buildBack(),
                      )
                    : _buildFront(),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.navy.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Ketuk kartu untuk membalik (3D)',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFront() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.7),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDark.withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Image.asset('assets/images/boash.png'),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UNIVERSITAS BOASH',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      'KARTU TANDA MAHASISWA',
                      style: TextStyle(
                        color: Color(0xFF9FB0C9),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.contactless_rounded,
                color: AppColors.gold,
                size: 21,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              GenderAvatar(isFemale: widget.isFemale, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.npm,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppText.tabular,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.prodi} • ${widget.jenjang}',
                      style: const TextStyle(
                        color: Color(0xFF9FB0C9),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDark.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.navySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              size: 68,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VALIDASI DIGITAL',
                  style: AppText.overline.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 6),
                Text(
                  'NPM ${widget.npm}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppText.tabular,
                    color: AppColors.navyDark,
                  ),
                ),
                Text('Angkatan ${widget.angkatan}', style: AppText.caption),
                const SizedBox(height: 8),
                const Text(
                  'Identitas digital sah mahasiswa aktif Universitas Boash.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
