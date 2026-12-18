import 'dart:ui';

import 'package:flutter/material.dart';

import '../api/krs_api.dart';
import '../api/matkul_paket_api.dart';
import '../api/setting_api.dart';
import '../models/krs_model.dart';
import '../models/matkul_paket_model.dart';
import '../models/setting_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../ui/apple_toast.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/sweet_alert.dart';

class KrsScreen extends StatefulWidget {
  final UserModel? user;

  const KrsScreen({super.key, this.user});

  @override
  State<KrsScreen> createState() => _KrsScreenState();
}

class _KrsScreenState extends State<KrsScreen> {
  final KrsApi _krsApi = KrsApi();
  final SettingApi _settingApi = SettingApi();
  final MatkulPaketApi _matkulPaketApi = MatkulPaketApi();

  bool _isLoading = true;
  String? _errorMessage;
  List<KrsModel> _krsList = [];
  SettingModel? _setting;
  List<MatkulPaketModel> _matkulPaket = [];

  @override
  void initState() {
    super.initState();
    _loadKrs();
  }

  Future<void> _loadKrs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final npm = widget.user?.userid.toString().trim() ?? '';
    try {
      final cachedSetting = await SessionService.getSetting();
      final freshSetting = await _settingApi.fetchActiveSetting();
      final setting = freshSetting ?? cachedSetting;
      if (freshSetting != null) {
        await SessionService.saveSetting(freshSetting);
      }

      if (npm.isEmpty) {
        if (!mounted) return;
        setState(() {
          _setting = setting;
          _krsList = [];
          _matkulPaket = [];
          _isLoading = false;
          _errorMessage = 'Sesi pengguna tidak ditemukan. Silakan login ulang.';
        });
        return;
      }

      final results = await Future.wait([
        _krsApi.fetchKrsByNpm(
          npm,
          thnAkademik: setting?.thnAkademik,
          semesterNow: setting?.semesterNow,
        ),
        _matkulPaketApi.fetchMatkulPaket(
          thnAkademik: setting?.thnAkademik,
          semesterNow: setting?.semesterNow,
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _setting = setting;
        _krsList = results[0] as List<KrsModel>;
        _matkulPaket = results[1] as List<MatkulPaketModel>;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data Kartu Rencana Studi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddKrsSheet(BuildContext context) async {
    if (_setting == null) {
      await SweetAlert.error(
        context: context,
        title: 'Setting Tidak Tersedia',
        message: 'Tahun akademik/semester aktif tidak ditemukan. Coba muat ulang halaman.',
        buttonText: 'Mengerti',
      );
      return;
    }

    if (_matkulPaket.isEmpty) {
      await SweetAlert.error(
        context: context,
        title: 'Paket Matkul Kosong',
        message:
            'Tidak ada mata kuliah paket untuk ${_setting!.thnAkademik} semester ${_setting!.semesterNow}.',
        buttonText: 'Mengerti',
      );
      return;
    }

    MatkulPaketModel selectedMatkul = _matkulPaket.first;
    bool isSubmitting = false;

    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Ajukan Mata Kuliah',
                            style: AppText.title,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(modalContext),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Paket T.A. ${_setting!.thnAkademik} • Semester ${_setting!.semesterNow}',
                      style: AppText.caption,
                    ),
                    const SizedBox(height: 18),
                    AppleSelectTile(
                      label: 'MATA KULIAH PAKET',
                      value:
                          '${selectedMatkul.kdMatkul} • Kelas ${selectedMatkul.kdKelas} • Sem ${selectedMatkul.semester}',
                      icon: Icons.book_outlined,
                      onTap: () async {
                        if (isSubmitting) return;
                        final picked = await showApplePickerSheet<MatkulPaketModel>(
                          context: ctx,
                          title: 'Pilih Mata Kuliah Paket',
                          selected: selectedMatkul,
                          options: _matkulPaket
                              .map(
                                (m) => (
                                  m,
                                  m.kdMatkul,
                                  'Kelas ${m.kdKelas} • Semester ${m.semester}',
                                ),
                              )
                              .toList(),
                        );
                        if (picked != null) {
                          setModalState(() => selectedMatkul = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    AppleInsetGroup(
                      children: [
                        AppleGroupRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Tahun Akademik',
                          value: _setting!.thnAkademik,
                        ),
                        AppleGroupRow(
                          icon: Icons.layers_outlined,
                          label: 'Semester',
                          value: _setting!.semesterNow.toUpperCase(),
                        ),
                        AppleGroupRow(
                          icon: Icons.meeting_room_outlined,
                          label: 'Kelas',
                          value: selectedMatkul.kdKelas,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.goldSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: AppColors.navy,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pengajuan baru berstatus Menunggu hingga disetujui Dosen Wali.',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AppleButton(
                      label: 'Kirim Pengajuan KRS',
                      style: AppleButtonStyle.filled,
                      capsule: true,
                      isLoading: isSubmitting,
                      onPressed: () async {
                        final isAlreadyTaken = _krsList.any(
                          (k) =>
                              k.kdMatkul.toUpperCase() ==
                              selectedMatkul.kdMatkul.toUpperCase(),
                        );
                        if (isAlreadyTaken) {
                          AppleToast.show(
                            context,
                            title: 'Mata kuliah sudah terdaftar',
                            description:
                                '${selectedMatkul.kdMatkul} sudah ada di KRS Anda.',
                            tone: AppleToastTone.error,
                          );
                          return;
                        }

                        setModalState(() => isSubmitting = true);
                        final studentNpm =
                            widget.user?.userid.toString().trim() ?? '';
                        final created = await _krsApi.submitKrs(
                          npm: studentNpm,
                          kdMatkul: selectedMatkul.kdMatkul,
                          kdKelas: selectedMatkul.kdKelas,
                          thnAkademik: _setting!.thnAkademik,
                          semester: selectedMatkul.semester,
                          semesterNow: _setting!.semesterNow,
                        );

                        if (!modalContext.mounted) return;
                        Navigator.pop(modalContext);

                        if (created != null) {
                          if (context.mounted) {
                            AppleToast.show(
                              context,
                              title: 'Pengajuan KRS terkirim',
                              description:
                                  '${selectedMatkul.kdMatkul} menunggu persetujuan Dosen Wali.',
                              tone: AppleToastTone.success,
                            );
                          }
                          if (mounted) {
                            _loadKrs();
                          }
                        } else if (context.mounted) {
                          await SweetAlert.error(
                            context: context,
                            title: 'Pengajuan Gagal',
                            message: 'Terjadi kendala saat mengirim pengajuan ke server.',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteKrs(KrsModel course) async {
    final confirmed = await SweetAlert.confirm(
      context: context,
      title: 'Batalkan Pengajuan?',
      message:
          'Mata kuliah ${course.kdMatkul} akan dihapus dari daftar rencana studi Anda.',
      confirmText: 'Batalkan',
      cancelText: 'Tutup',
    );
    if (!confirmed || !mounted) return;

    final success = await _krsApi.deleteKrs(course.id);
    if (!mounted) return;
    if (success) {
      AppleToast.show(
        context,
        title: 'Pengajuan dibatalkan',
        description: '${course.kdMatkul} dihapus dari KRS.',
        tone: AppleToastTone.info,
      );
      _loadKrs();
    } else {
      AppleToast.show(
        context,
        title: 'Gagal membatalkan',
        description: 'Coba beberapa saat lagi.',
        tone: AppleToastTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : '-';
    final studentNpm = widget.user?.userid.toString().trim() ?? '-';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppleGlassAppBar(
        title: 'Kartu Rencana Studi',
        actions: [
          AppleBarAction(
            icon: Icons.refresh_rounded,
            tooltip: 'Segarkan',
            onTap: _loadKrs,
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildBody(studentName, studentNpm),
          if (!_isLoading && _errorMessage == null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: BoxDecoration(
                      color: AppColors.canvas.withValues(alpha: 0.86),
                      border: const Border(
                        top: BorderSide(color: AppColors.border, width: 0.7),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: AppleButton(
                        label: 'Ajukan Mata Kuliah',
                        icon: Icons.add_rounded,
                        style: AppleButtonStyle.filled,
                        capsule: true,
                        onPressed: () => _showAddKrsSheet(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(String studentName, String studentNpm) {
    if (_isLoading) {
      return const ShimmerListPlaceholder(itemCount: 4, cardHeight: 84);
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AppleEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Gagal Memuat KRS',
            subtitle: _errorMessage!,
            actionLabel: 'Coba Lagi',
            onAction: _loadKrs,
          ),
        ),
      );
    }

    final (String statusLabel, ApplePillTone statusTone) = _krsList.isEmpty
        ? ('Belum Ada Pengajuan', ApplePillTone.neutral)
        : _krsList.any((k) => k.isRejected)
        ? ('Ada Matkul Ditolak', ApplePillTone.danger)
        : _krsList.any((k) => k.isPending)
        ? ('Menunggu Persetujuan', ApplePillTone.warning)
        : ('Disetujui Dosen Wali', ApplePillTone.success);

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _loadKrs,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
        children: [
          AppleCard(
            padding: const EdgeInsets.all(18),
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            studentName,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              color: AppColors.navyDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NPM $studentNpm',
                            style: AppText.caption.copyWith(
                              fontFeatures: AppText.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ApplePillBadge(
                      label: statusLabel,
                      tone: statusTone,
                      showDot: true,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _metricCell(
                        'TAHUN AKADEMIK',
                        _setting?.thnAkademik ?? '-',
                      ),
                    ),
                    Expanded(
                      child: _metricCell(
                        'SEMESTER',
                        (_setting?.semesterNow ?? '-').toUpperCase(),
                      ),
                    ),
                    Expanded(
                      child: _metricCell(
                        'TOTAL MATKUL',
                        '${_krsList.length}',
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Padding(
            padding: EdgeInsets.only(left: 6, bottom: 10),
            child: Text('MATA KULIAH TERDAFTAR', style: AppText.overline),
          ),

          if (_krsList.isEmpty)
            AppleEmptyState(
              icon: Icons.assignment_outlined,
              title: 'Belum Ada Rencana Studi',
              subtitle: _setting == null
                  ? 'Setting tahun akademik aktif belum tersedia.'
                  : 'Belum ada kontrak mata kuliah untuk ${_setting!.thnAkademik} semester ${_setting!.semesterNow}.',
              actionLabel: 'Ajukan Sekarang',
              onAction: () => _showAddKrsSheet(context),
            )
          else
            for (int i = 0; i < _krsList.length; i++)
              AppleEntrance(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildCourseCard(_krsList[i]),
                ),
              ),
        ],
      ),
    );
  }

  Widget _metricCell(String label, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: AppText.tabular,
            color: AppColors.navyDark,
          ),
        ),
      ],
    );
  }

  Widget _buildCourseCard(KrsModel course) {
    final ApplePillTone tone = course.isRejected
        ? ApplePillTone.danger
        : course.isPending
        ? ApplePillTone.warning
        : ApplePillTone.success;

    return AppleCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.navySoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              course.kdMatkul,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFamily: 'monospace',
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelas ${course.kdKelas} • Sem ${course.semester}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(course.thnAkademik, style: AppText.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ApplePillBadge(label: course.statusLabel, tone: tone),
              if (course.isPending) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _confirmDeleteKrs(course),
                  child: const Text(
                    'Batalkan',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
