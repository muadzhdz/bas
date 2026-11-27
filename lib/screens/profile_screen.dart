import 'package:flutter/material.dart';

import '../api/mahasiswa_api.dart';
import '../models/mahasiswa_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gender_avatar.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: _loadProfile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            if (_errorMessage != null && _mahasiswa == null) ...[
              _errorCard(),
              const SizedBox(height: 16),
            ],
            if (_isLoading && _mahasiswa == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.navy),
                ),
              )
            else ...[
              _identityCard(),
              const SizedBox(height: 12),
              _ktmButton(context),
              const SizedBox(height: 20),
              _CollapsibleSection(
                icon: Icons.school_outlined,
                title: 'Informasi Akademik',
                children: _academicRows(),
              ),
              const SizedBox(height: 12),
              _CollapsibleSection(
                icon: Icons.person_outline_rounded,
                title: 'Data Pribadi & Kontak',
                children: _personalRows(),
              ),
              const SizedBox(height: 24),
              _logoutButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _errorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Column(
        children: [
          Text(
            _errorMessage!,
            style: const TextStyle(
              color: AppColors.danger,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _identityCard() {
    final displayName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : (_mahasiswa?.nama.trim().isNotEmpty == true ? _mahasiswa!.nama : '-');
    final displayNpm = widget.user != null
        ? 'NPM ${widget.user!.userid}'
        : (_mahasiswa?.npm.trim().isNotEmpty == true
              ? 'NPM ${_mahasiswa!.npm}'
              : 'NPM -');
    final prodi = _mahasiswa?.namaProdi ?? '-';
    final jenjang = _mahasiswa?.jenjangFormatted ?? '-';
    final isFemale = _mahasiswa?.isPerempuan ?? false;
    final isAktif = _mahasiswa?.isAktif ?? (widget.user?.isStatusAktif ?? true);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GenderAvatar(isFemale: isFemale, size: 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayNpm,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$prodi • $jenjang',
                      style: const TextStyle(
                        color: Color(0xFF9FB0C9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHeaderBadge(
                  icon: isAktif
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  iconColor: isAktif
                      ? const Color(0xFF10B981)
                      : AppColors.danger,
                  label: isAktif ? 'Mahasiswa Aktif' : 'Nonaktif',
                ),
                Container(
                  width: 1,
                  height: 18,
                  color: AppColors.white.withValues(alpha: 0.2),
                ),
                _buildHeaderBadge(
                  icon: isFemale ? Icons.female_rounded : Icons.male_rounded,
                  iconColor: isFemale
                      ? const Color(0xFFF472B6)
                      : const Color(0xFF60A5FA),
                  label: isFemale ? 'Perempuan' : 'Laki-laki',
                ),
                Container(
                  width: 1,
                  height: 18,
                  color: AppColors.white.withValues(alpha: 0.2),
                ),
                _buildHeaderBadge(
                  icon: Icons.meeting_room_outlined,
                  iconColor: AppColors.gold,
                  label: 'Kelas ${_mahasiswa?.kdKelas ?? "A"}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBadge({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _ktmButton(BuildContext context) {
    final displayNpm = widget.user != null
        ? widget.user!.userid.toString()
        : (_mahasiswa?.npm.trim().isNotEmpty == true ? _mahasiswa!.npm : '-');

    return FilledButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'KTM Digital ($displayNpm) berhasil disimpan ke dokumen.',
              ),
              duration: const Duration(milliseconds: 1600),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.navy,
            ),
          );
      },
      icon: const Icon(Icons.download_rounded, size: 20),
      label: const Text('Download KTM Digital'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDark,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
  }

  List<_DetailRowData> _academicRows() {
    final prodi = _mahasiswa?.namaProdi ?? '-';
    final jenjang = _mahasiswa?.jenjangFormatted ?? '-';
    final kelas = _mahasiswa?.kdKelas.trim().isNotEmpty == true
        ? 'Kelas ${_mahasiswa!.kdKelas}'
        : '-';
    final angkatan = _mahasiswa?.tahunMasuk.trim().isNotEmpty == true
        ? _mahasiswa!.tahunMasuk
        : '-';
    final statusAkademik = _mahasiswa != null
        ? _mahasiswa!.statusMahasiswaLabel
        : '-';
    final statusKrs = widget.user == null
        ? '-'
        : (widget.user!.isKrsAktif ? 'Diizinkan (Aktif)' : 'Dibatasi (0)');
    final statusAbsen = widget.user == null
        ? '-'
        : (widget.user!.isAbsenAktif ? 'Diizinkan (Aktif)' : 'Dibatasi (0)');
    final statusUjian = widget.user == null
        ? '-'
        : (widget.user!.isUjianAktif ? 'Diizinkan (Aktif)' : 'Dibatasi (0)');

    return [
      _DetailRowData(Icons.account_balance_outlined, 'Program Studi', prodi),
      _DetailRowData(Icons.history_edu_outlined, 'Jenjang Pendidikan', jenjang),
      _DetailRowData(Icons.meeting_room_outlined, 'Kelas', kelas),
      _DetailRowData(
        Icons.calendar_today_outlined,
        'Tahun Masuk / Angkatan',
        angkatan,
      ),
      _DetailRowData(
        Icons.verified_user_outlined,
        'Status Mahasiswa',
        statusAkademik,
      ),
      _DetailRowData(Icons.assignment_outlined, 'Hak Akses KRS', statusKrs),
      _DetailRowData(
        Icons.how_to_reg_outlined,
        'Hak Akses Presensi',
        statusAbsen,
      ),
      _DetailRowData(
        Icons.description_outlined,
        'Hak Akses Ujian',
        statusUjian,
      ),
    ];
  }

  List<_DetailRowData> _personalRows() {
    final gender = _mahasiswa?.jenisKelaminFormatted ?? '-';
    final ttl = _mahasiswa?.ttlFormatted ?? '-';
    final agama = _mahasiswa?.agama.isNotEmpty == true
        ? _mahasiswa!.agama
        : '-';
    final warganegara = _mahasiswa?.wargaNegara.isNotEmpty == true
        ? _mahasiswa!.wargaNegara
        : '-';
    final statusNikah = _mahasiswa?.perkawinan.isNotEmpty == true
        ? _mahasiswa!.perkawinan
        : '-';
    final npmForEmail = _mahasiswa?.npm.trim().isNotEmpty == true
        ? _mahasiswa!.npm
        : (widget.user?.userid.toString().trim() ?? '');
    final email = _mahasiswa?.email.isNotEmpty == true
        ? _mahasiswa!.email
        : (npmForEmail.isNotEmpty ? '$npmForEmail@boash.ac.id' : '-');
    final hp = _mahasiswa?.handphone.isNotEmpty == true
        ? _mahasiswa!.handphone
        : '-';
    final telp = _mahasiswa?.tlpRumah.isNotEmpty == true
        ? _mahasiswa!.tlpRumah
        : '-';
    final alamat = _mahasiswa?.alamatLengkap ?? '-';
    final sekolah = _mahasiswa?.asalSekolah.isNotEmpty == true
        ? _mahasiswa!.asalSekolah
        : '-';

    return [
      _DetailRowData(Icons.wc_outlined, 'Jenis Kelamin', gender),
      _DetailRowData(Icons.cake_outlined, 'Tempat, Tgl Lahir', ttl),
      _DetailRowData(Icons.mosque_outlined, 'Agama', agama),
      _DetailRowData(Icons.flag_outlined, 'Kewarganegaraan', warganegara),
      _DetailRowData(
        Icons.favorite_border_rounded,
        'Status Pernikahan',
        statusNikah,
      ),
      _DetailRowData(Icons.email_outlined, 'Email Kampus', email),
      _DetailRowData(Icons.phone_android_outlined, 'No. Handphone / WA', hp),
      _DetailRowData(Icons.phone_outlined, 'Telepon Rumah', telp),
      _DetailRowData(Icons.home_outlined, 'Alamat Domisili', alamat),
      _DetailRowData(Icons.account_balance_outlined, 'Asal Sekolah', sekolah),
    ];
  }

  Widget _logoutButton(BuildContext context) {
    return TextButton.icon(
      onPressed: widget.onLogout,
      icon: const Icon(Icons.logout_rounded, size: 18),
      label: const Text('Keluar dari Akun'),
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: AppColors.danger,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }
}

class _CollapsibleSection extends StatefulWidget {
  final IconData icon;
  final String title;
  final List<_DetailRowData> children;

  const _CollapsibleSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  State<_CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<_CollapsibleSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: AppColors.navy),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 4),
                  for (final row in widget.children) _DetailRow(data: row),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class _DetailRowData {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRowData(this.icon, this.label, this.value);
}

class _DetailRow extends StatelessWidget {
  final _DetailRowData data;

  const _DetailRow({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 17, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: Text(
              data.label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              data.value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
