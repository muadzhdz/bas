import 'package:flutter/material.dart';

import '../api/mahasiswa_api.dart';
import '../api/nilai_api.dart';
import '../models/mahasiswa_model.dart';
import '../models/nilai_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../widgets/shimmer_loading.dart';

class KhsScreen extends StatefulWidget {
  final UserModel? user;

  const KhsScreen({super.key, this.user});

  @override
  State<KhsScreen> createState() => _KhsScreenState();
}

class _KhsScreenState extends State<KhsScreen> {
  final NilaiApi _nilaiApi = NilaiApi();
  final MahasiswaApi _mahasiswaApi = MahasiswaApi();

  bool _isLoading = true;
  String? _errorMessage;
  KhsSummary? _summary;
  MahasiswaModel? _mahasiswa;
  String? _selectedSemester;

  @override
  void initState() {
    super.initState();
    _loadNilai();
  }

  Future<void> _loadNilai() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final cachedMhs = await SessionService.getMahasiswa();
    if (mounted && cachedMhs != null) {
      setState(() => _mahasiswa = cachedMhs);
    }

    final npm = widget.user?.userid.toString().trim() ?? '';
    if (npm.isEmpty) {
      if (!mounted) return;
      setState(() {
        _summary = KhsSummary(const []);
        _selectedSemester = null;
        _isLoading = false;
      });
      return;
    }

    try {
      final summaryFuture = _nilaiApi.fetchKhsSummary(npm);
      final mhsFuture = cachedMhs == null
          ? _mahasiswaApi.fetchMahasiswaByNpm(npm)
          : Future<MahasiswaModel?>.value(cachedMhs);

      final summary = await summaryFuture;
      final freshMhs = await mhsFuture;
      if (cachedMhs == null && freshMhs != null) {
        await SessionService.saveMahasiswa(freshMhs);
      }

      if (!mounted) return;
      final semesters = summary.availableSemesters;
      String? nextSelected = _selectedSemester;
      if (semesters.isEmpty) {
        nextSelected = null;
      } else if (nextSelected == null || !semesters.contains(nextSelected)) {
        nextSelected = semesters.last;
      }

      setState(() {
        _mahasiswa = freshMhs ?? _mahasiswa;
        _summary = summary;
        _selectedSemester = nextSelected;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data KHS. Periksa koneksi internet Anda.';
        _isLoading = false;
      });
    }
  }

  void _showDetailModal(BuildContext context, NilaiModel nilai) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      nilai.kdMatkul,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nilai.namaMatkul,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${nilai.sks} SKS • Semester ${nilai.semester} • Dosen: ${nilai.nip}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        nilai.hm,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: AppColors.border),
              const SizedBox(height: 10),
              const Text(
                'Rincian Komponen Penilaian',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              _buildComponentRow(
                'Presensi / Kehadiran',
                '${nilai.hadir}%',
                nilai.naHadir,
              ),
              _buildComponentRow(
                'Tugas Mandiri',
                nilai.tugas.toString(),
                nilai.naTugas,
              ),
              _buildComponentRow(
                'Kuis Perkuliahan',
                nilai.quis.toString(),
                nilai.naQuis,
              ),
              _buildComponentRow(
                'Ujian Tengah Semester (UTS)',
                nilai.uts.toString(),
                nilai.naUts,
              ),
              _buildComponentRow(
                'Ujian Akhir Semester (UAS)',
                nilai.uas.toString(),
                nilai.naUas,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Nilai Akhir (NA) / Mutu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '${nilai.na}  (Mutu: ${nilai.mutu})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Dicatat pada: ${nilai.dentry}',
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildComponentRow(String label, String rawValue, double naValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          Text(
            rawValue,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            width: 55,
            child: Text(
              naValue.toStringAsFixed(1),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppleGlassAppBar(
        title: 'Kartu Hasil Studi',
        actions: [
          AppleBarAction(
            icon: Icons.refresh_rounded,
            tooltip: 'Segarkan KHS',
            onTap: _loadNilai,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const ShimmerListPlaceholder(itemCount: 4, cardHeight: 90);
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.danger,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.ink, fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadNilai,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final fullSummary = _summary;
    if (fullSummary == null || fullSummary.daftarNilai.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada data Kartu Hasil Studi yang terdaftar.',
          style: TextStyle(color: AppColors.muted),
        ),
      );
    }

    final semesters = fullSummary.availableSemesters;
    final activeSemester =
        (_selectedSemester != null && semesters.contains(_selectedSemester))
        ? _selectedSemester!
        : (semesters.isNotEmpty ? semesters.last : '');

    final semesterSummary = fullSummary.filterBySemester(activeSemester);
    final cumulativeSummary = fullSummary.cumulativeUpToSemester(
      activeSemester,
    );
    final performances = fullSummary.semesterPerformances;

    final studentName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : (_mahasiswa?.nama.trim().isNotEmpty == true ? _mahasiswa!.nama : '-');
    final studentNpm = widget.user?.userid.toString().trim() ?? '-';

    return RefreshIndicator(
      onRefresh: _loadNilai,
      color: AppColors.navy,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (semesters.isNotEmpty) ...[
              _buildSemesterSelector(semesters, activeSemester),
              const SizedBox(height: 14),
            ],
            if (performances.isNotEmpty) ...[
              _buildIpkProgressCard(performances, activeSemester),
              const SizedBox(height: 16),
            ],
            InteractiveViewer(
              minScale: 1.0,
              maxScale: 2.4,
              child: _buildKhsPaperDocument(
                name: studentName,
                npm: studentNpm,
                semester: activeSemester,
                semesterSummary: semesterSummary,
                cumulativeSummary: cumulativeSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterSelector(List<String> semesters, String activeSemester) {
    if (semesters.length >= 2 && semesters.length <= 4) {
      return AppleSegmentedControl<String>(
        items: semesters.map((s) => (s, 'Smt $s')).toList(),
        selected: activeSemester,
        onChanged: (sem) => setState(() => _selectedSemester = sem),
      );
    }

    return AppleSelectTile(
      label: 'LAPORAN SEMESTER',
      value: 'Semester $activeSemester',
      icon: Icons.school_outlined,
      onTap: () async {
        final picked = await showApplePickerSheet<String>(
          context: context,
          title: 'Pilih Semester KHS',
          selected: activeSemester,
          options: semesters
              .map(
                (s) => (s, 'Semester $s', 'Tampilkan laporan KHS semester $s'),
              )
              .toList(),
        );
        if (picked != null) {
          setState(() => _selectedSemester = picked);
        }
      },
    );
  }

  Widget _buildIpkProgressCard(
    List<SemesterPerformance> performances,
    String activeSemester,
  ) {
    final latestIpk = performances.last.ipkFormatted;
    return AppleCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PENCAPAIAN IPK', style: AppText.overline),
                    SizedBox(height: 2),
                    Text('Progres Per Semester', style: AppText.section),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'IPK KUMULATIF',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      latestIpk,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppText.tabular,
                        color: AppColors.navy,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final perf in performances)
            ApplePressable(
              scale: 0.985,
              onTap: () => setState(() => _selectedSemester = perf.semester),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: perf.semester == activeSemester
                      ? AppColors.navySoft.withValues(alpha: 0.65)
                      : AppColors.offWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: perf.semester == activeSemester
                        ? AppColors.navy.withValues(alpha: 0.3)
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Semester ${perf.semester}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyDark,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• ${perf.tahunAkademik} • ${perf.sksSemester} SKS',
                          style: AppText.caption,
                        ),
                        const Spacer(),
                        Text(
                          'IPS ${perf.ipsFormatted}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: AppText.tabular,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ApplePillBadge(
                          label: 'IPK ${perf.ipkFormatted}',
                          tone: perf.semester == activeSemester
                              ? ApplePillTone.navy
                              : ApplePillTone.gold,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (perf.ipkKumulatif / 4.0).clamp(0.0, 1.0),
                        minHeight: 4.5,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          perf.semester == activeSemester
                              ? AppColors.navy
                              : AppColors.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKhsPaperDocument({
    required String name,
    required String npm,
    required String semester,
    required KhsSummary semesterSummary,
    required KhsSummary cumulativeSummary,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFD7DCE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          children: [
            // Watermark logo institusi di tengah lembar kertas KHS
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.07,
                  child: Image.asset(
                    'assets/images/boash.png',
                    width: 260,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInstitutionalHeader(),
                  const SizedBox(height: 14),
                  Column(
                    children: [
                      Container(height: 2.5, color: AppColors.navy),
                      const SizedBox(height: 1.5),
                      Container(height: 0.8, color: AppColors.navy),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Text(
                      'KARTU HASIL STUDI (KHS)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'LAPORAN HASIL STUDI SEMESTER $semester • TAHUN AKADEMIK ${semesterSummary.thnAkademik}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildStudentInfoGrid(
                    name: name,
                    npm: npm,
                    semester: semester,
                    tahunAkademik: semesterSummary.thnAkademik,
                  ),
                  const SizedBox(height: 18),
                  _buildTranscriptTable(semesterSummary.daftarNilai),
                  const SizedBox(height: 6),
                  const Text(
                    '* Ketuk baris mata kuliah untuk melihat rincian nilai (Kehadiran, Tugas, Kuis, UTS, UAS).',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontStyle: FontStyle.italic,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSemesterAndCumulativeSummary(
                    semester: semester,
                    semesterSummary: semesterSummary,
                    cumulativeSummary: cumulativeSummary,
                  ),
                  const SizedBox(height: 24),
                  _buildSignaturesSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstitutionalHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/boash.png',
          width: 58,
          height: 58,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UNIVERSITAS BOASH',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  color: AppColors.navy,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'FAKULTAS TEKNOLOGI INFORMASI & MULTIMEDIA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Jl. Boash No. 1, Bogor Barat • Akreditasi BAN-PT: Unggul',
                style: TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudentInfoGrid({
    required String name,
    required String npm,
    required String semester,
    required String tahunAkademik,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildInfoItem('Nama Mahasiswa', name)),
              Expanded(
                child: _buildInfoItem(
                  'Program Studi',
                  _mahasiswa?.namaProdi ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInfoItem('Nomor Pokok (NPM)', npm)),
              Expanded(
                child: _buildInfoItem(
                  'Jenjang Pendidikan',
                  _mahasiswa?.jenjangFormatted ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInfoItem('Tahun Akademik', tahunAkademik)),
              Expanded(child: _buildInfoItem('Semester', 'Semester $semester')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.muted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildTranscriptTable(List<NilaiModel> list) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: const BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: const Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  'No',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  'Kode',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Mata Kuliah',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  'SKS',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  'HM',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  'AM',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 38,
                child: Text(
                  'Mutu',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
        for (int i = 0; i < list.length; i++)
          Material(
            color: i.isEven ? AppColors.white : const Color(0xFFFBFBFD),
            child: InkWell(
              onTap: () => _showDetailModal(context, list[i]),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: AppColors.border),
                    right: BorderSide(color: AppColors.border),
                    bottom: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.muted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 50,
                      child: Text(
                        list[i].kdMatkul,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        list[i].namaMatkul,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${list[i].sks}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        list[i].hm,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        list[i].am.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 38,
                      child: Text(
                        list[i].mutu.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSemesterAndCumulativeSummary({
    required String semester,
    required KhsSummary semesterSummary,
    required KhsSummary cumulativeSummary,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goldSoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.65)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'SKS Semester $semester',
                  '${semesterSummary.totalSks} SKS',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _buildSummaryMetric(
                  'Mutu Semester',
                  semesterSummary.totalMutu.toStringAsFixed(1),
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _buildSummaryMetric(
                  'IP Semester (IPS)',
                  semesterSummary.ipsFormatted,
                  isHighlighted: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColors.gold.withValues(alpha: 0.45)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'SKS Kumulatif',
                  '${cumulativeSummary.totalSks} SKS',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _buildSummaryMetric(
                  'IPK s.d. Smt $semester',
                  cumulativeSummary.ipkFormatted,
                  isHighlighted: true,
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _buildSummaryMetric(
                  'Predikat',
                  cumulativeSummary.predikat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 30,
      color: AppColors.gold.withValues(alpha: 0.4),
    );
  }

  Widget _buildSummaryMetric(
    String label,
    String value, {
    bool isHighlighted = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 9,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isHighlighted ? 14 : 11.5,
            fontWeight: FontWeight.w800,
            color: isHighlighted ? AppColors.navy : AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildSignaturesSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.qr_code_2_rounded,
                size: 48,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Dokumen KHS diterbitkan sah secara digital\nmelalui SIAKAD Universitas Boash.',
              style: TextStyle(fontSize: 8.5, color: AppColors.muted),
            ),
          ],
        ),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'a.n. Dekan Fakultas,',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
            Text(
              'Kepala Biro Administrasi Akademik',
              style: TextStyle(fontSize: 9.5, color: AppColors.muted),
            ),
            SizedBox(height: 38),
            SizedBox(
              width: 130,
              child: Divider(color: AppColors.ink, thickness: 0.9),
            ),
            Text(
              'Bagian Akademik Universitas Boash',
              style: TextStyle(fontSize: 9, color: AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }
}
