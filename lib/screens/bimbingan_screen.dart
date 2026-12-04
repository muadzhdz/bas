import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/bimbingan_api.dart';
import '../api/setting_api.dart';
import '../models/bimbingan_model.dart';
import '../models/mahasiswa_model.dart';
import '../models/setting_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../widgets/shimmer_loading.dart';

enum _SkTab { proposal, tugasAkhir }

class BimbinganScreen extends StatefulWidget {
  final UserModel? user;

  const BimbinganScreen({super.key, this.user});

  @override
  State<BimbinganScreen> createState() => _BimbinganScreenState();
}

class _BimbinganScreenState extends State<BimbinganScreen> {
  final BimbinganApi _bimbinganApi = BimbinganApi();
  final SettingApi _settingApi = SettingApi();

  bool _isLoading = true;
  String? _errorMessage;
  List<BimbinganModel> _records = [];
  SettingModel? _setting;
  MahasiswaModel? _mahasiswa;

  String _selectedTahun = '';
  _SkTab _activeTab = _SkTab.proposal;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final npm = widget.user?.userid.toString().trim() ?? '';

    try {
      final cachedMhs = await SessionService.getMahasiswa();
      final cachedSetting = await SessionService.getSetting();

      final results = await Future.wait([
        npm.isEmpty
            ? Future<List<BimbinganModel>>.value([])
            : _bimbinganApi.fetchBimbinganListByNpm(npm),
        _settingApi.fetchActiveSetting(),
      ]);

      final list = results[0] as List<BimbinganModel>;
      final freshSetting = results[1] as SettingModel?;
      final activeSetting = freshSetting ?? cachedSetting;
      if (freshSetting != null) {
        await SessionService.saveSetting(freshSetting);
      }

      final sorted = List<BimbinganModel>.from(list)
        ..sort((a, b) => b.tahunAkademik.compareTo(a.tahunAkademik));

      final years = _extractYears(sorted, activeSetting);
      String nextYear = _selectedTahun;

      if (nextYear.isEmpty || !years.contains(nextYear)) {
        final settingYear = activeSetting?.thnAkademik.trim() ?? '';
        if (settingYear.isNotEmpty &&
            sorted.any((r) => r.tahunAkademik == settingYear)) {
          nextYear = settingYear;
        } else if (sorted.isNotEmpty) {
          nextYear = sorted.first.tahunAkademik;
        } else if (settingYear.isNotEmpty) {
          nextYear = settingYear;
        }
      }

      if (!mounted) return;
      setState(() {
        _mahasiswa = cachedMhs;
        _setting = activeSetting;
        _records = sorted;
        _selectedTahun = nextYear;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data bimbingan. Periksa koneksi internet Anda dan coba lagi.';
        _isLoading = false;
      });
    }
  }

  List<String> _extractYears(
    List<BimbinganModel> records,
    SettingModel? setting,
  ) {
    final set = <String>{};
    for (final r in records) {
      if (r.tahunAkademik.trim().isNotEmpty) {
        set.add(r.tahunAkademik.trim());
      }
    }
    if (setting != null && setting.thnAkademik.trim().isNotEmpty) {
      set.add(setting.thnAkademik.trim());
    }
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  BimbinganModel? get _activeRecord {
    if (_records.isEmpty) return null;
    if (_selectedTahun.isEmpty) return _records.first;
    for (final r in _records) {
      if (r.tahunAkademik == _selectedTahun) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppleGlassAppBar(
        title: 'Bimbingan & SK',
        actions: [
          AppleBarAction(
            icon: Icons.refresh_rounded,
            tooltip: 'Segarkan',
            onTap: _loadData,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const ShimmerListPlaceholder(itemCount: 3, cardHeight: 115);
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: AppColors.muted,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat data bimbingan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _loadData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final years = _extractYears(_records, _setting);
    final activeData = _activeRecord;
    final studentName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama.trim()
        : (_mahasiswa?.nama.trim().isNotEmpty == true
              ? _mahasiswa!.nama.trim()
              : '-');
    final studentNpm = widget.user?.userid.toString().trim() ?? '-';
    final prodiName = _mahasiswa?.namaProdi ?? 'Program Studi';

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          // Filter Tahun Akademik + Info Akun NPM
          _buildFilterCard(years, studentNpm),
          const SizedBox(height: 14),

          if (activeData == null)
            _buildEmptyYearNotice()
          else ...[
            _buildMilestoneBar(activeData),
            const SizedBox(height: 12),
            // Switcher SK Terpisah: SK Proposal vs SK Tugas Akhir
            _buildSkTabSwitcher(activeData),
            const SizedBox(height: 16),

            // Tampilan Dokumen SK Kertas Terpisah sesuai Tab Aktif
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _activeTab == _SkTab.proposal
                  ? KeyedSubtree(
                      key: const ValueKey('sk_proposal'),
                      child: activeData.hasSkProposal
                          ? InteractiveViewer(
                              minScale: 1.0,
                              maxScale: 2.4,
                              child: _SkPaperDocument(
                                isTugasAkhir: false,
                                data: activeData,
                                studentName: studentName,
                                prodiName: prodiName,
                              ),
                            )
                          : _buildSkNotIssuedCard(
                              title: 'SK Bimbingan Proposal Belum Diterbitkan',
                              subtitle:
                                  'Status proposal saat ini adalah ${activeData.statusProposal} (belum disetujui), sehingga Surat Keputusan Bimbingan Proposal belum dikeluarkan oleh Kepala Program Studi.',
                              data: activeData,
                            ),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('sk_ta'),
                      child:
                          (activeData.statusTugasAkhir == 0 ||
                              !activeData.hasSkTugasAkhir)
                          ? _buildSkNotIssuedCard(
                              title:
                                  'SK Bimbingan Tugas Akhir Tidak Dikeluarkan',
                              subtitle:
                                  'Status Tugas Akhir saat ini bernilai ${activeData.statusTugasAkhir} (0 = belum aktif/belum disetujui), sehingga Surat Keputusan Bimbingan Tugas Akhir tidak dikeluarkan oleh Kepala Program Studi.',
                              data: activeData,
                            )
                          : InteractiveViewer(
                              minScale: 1.0,
                              maxScale: 2.4,
                              child: _SkPaperDocument(
                                isTugasAkhir: true,
                                data: activeData,
                                studentName: studentName,
                                prodiName: prodiName,
                              ),
                            ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMilestoneBar(BimbinganModel data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _milestoneStep('1. Proposal', data.isProposalApproved),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: data.hasSkProposal ? AppColors.navy : AppColors.border,
            ),
          ),
          _milestoneStep('2. SK Proposal', data.hasSkProposal),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: data.hasSkTugasAkhir ? AppColors.navy : AppColors.border,
            ),
          ),
          _milestoneStep('3. SK TA', data.hasSkTugasAkhir),
        ],
      ),
    );
  }

  Widget _milestoneStep(String label, bool done) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: done ? AppColors.successSoft : AppColors.offWhite,
            shape: BoxShape.circle,
            border: Border.all(
              color: done ? AppColors.success : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Icon(
            done ? Icons.check_rounded : Icons.circle,
            size: done ? 12 : 6,
            color: done ? AppColors.success : AppColors.muted,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: done ? FontWeight.w800 : FontWeight.w600,
            color: done ? AppColors.ink : AppColors.muted,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCard(List<String> years, String npm) {
    final currentYear = years.contains(_selectedTahun)
        ? _selectedTahun
        : (years.isNotEmpty ? years.first : '');

    return AppleCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('AGENDA BIMBINGAN', style: AppText.overline),
              const Spacer(),
              ApplePillBadge(label: 'NPM $npm', tone: ApplePillTone.navy),
            ],
          ),
          const SizedBox(height: 10),
          if (years.isEmpty)
            const Text(
              'Belum ada tahun akademik terdaftar',
              style: AppText.caption,
            )
          else
            AppleSelectTile(
              label: 'TAHUN AKADEMIK',
              value: 'Tahun Akademik $currentYear',
              icon: Icons.calendar_today_outlined,
              onTap: () async {
                final picked = await showApplePickerSheet<String>(
                  context: context,
                  title: 'Pilih Tahun Akademik',
                  selected: currentYear,
                  options: years
                      .map(
                        (y) => (
                          y,
                          'Tahun Akademik $y',
                          _setting?.thnAkademik == y ? 'Periode aktif' : null,
                        ),
                      )
                      .toList(),
                );
                if (picked != null) {
                  setState(() => _selectedTahun = picked);
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSkTabSwitcher(BimbinganModel data) {
    final proposalLabel = data.hasSkProposal
        ? 'SK Proposal • Terbit'
        : 'SK Proposal';
    final taLabel = data.hasSkTugasAkhir
        ? 'SK Tugas Akhir • Terbit'
        : 'SK TA • Status 0';

    return AppleSegmentedControl<_SkTab>(
      items: [(_SkTab.proposal, proposalLabel), (_SkTab.tugasAkhir, taLabel)],
      selected: _activeTab,
      onChanged: (tab) => setState(() => _activeTab = tab),
      height: 42,
    );
  }

  Widget _buildEmptyYearNotice() {
    return AppleEmptyState(
      icon: Icons.school_outlined,
      title: 'Data Bimbingan Belum Tersedia',
      subtitle: _selectedTahun.isEmpty
          ? 'Anda belum terdaftar pada agenda bimbingan proposal atau tugas akhir.'
          : 'Tidak ada agenda bimbingan untuk Tahun Akademik $_selectedTahun.',
    );
  }

  Widget _buildSkNotIssuedCard({
    required String title,
    required String subtitle,
    required BimbinganModel data,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFECACA), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 28,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border),
          const SizedBox(height: 10),
          _miniAgendaRow('Tahun Akademik', data.tahunAkademik),
          _miniAgendaRow(
            'Periode Bimbingan',
            '${data.tanggalMulai} s.d. ${data.tanggalSelesai}',
          ),
          _miniAgendaRow('Topik', data.topik.isNotEmpty ? data.topik : '-'),
          _miniAgendaRow(
            'Dosen Pembimbing',
            data.nipDosen.isNotEmpty ? 'NIP. ${data.nipDosen}' : '-',
          ),
        ],
      ),
    );
  }

  Widget _miniAgendaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lembar Kertas Surat Keputusan (SK) Resmi Kepala Program Studi
/// untuk SK Proposal maupun SK Tugas Akhir secara terpisah.
class _SkPaperDocument extends StatelessWidget {
  final bool isTugasAkhir;
  final BimbinganModel data;
  final String studentName;
  final String prodiName;

  const _SkPaperDocument({
    required this.isTugasAkhir,
    required this.data,
    required this.studentName,
    required this.prodiName,
  });

  @override
  Widget build(BuildContext context) {
    final skHeadline = isTugasAkhir
        ? 'SK BIMBINGAN TUGAS AKHIR'
        : 'SK BIMBINGAN PROPOSAL';
    final skNumber = isTugasAkhir ? data.skTugasAkhir : data.skProposal;
    final judulDisplay = isTugasAkhir
        ? data.judulTugasAkhirDisplay
        : data.judul;
    final jenisBimbingan = isTugasAkhir ? 'Tugas Akhir / Skripsi' : 'Proposal';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFD7DCE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          children: [
            // Watermark logo Boash
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.065,
                  child: Image.asset(
                    'assets/images/boash.png',
                    width: 250,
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
                  // 1. Kop Surat Program Studi
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/boash.png',
                        width: 54,
                        height: 54,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'UNIVERSITAS BOASH',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'PROGRAM STUDI ${prodiName.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Jl. Boash No. 1, Bogor Barat • Surat Keputusan Resmi Kaprodi',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Garis Ganda Kop Surat Resmi
                  Container(height: 2.5, color: AppColors.navy),
                  const SizedBox(height: 1.5),
                  Container(height: 0.8, color: AppColors.navy),
                  const SizedBox(height: 18),

                  // 2. Headline SK Kepala Program Studi
                  const Center(
                    child: Text(
                      'SURAT KEPUTUSAN KEPALA PROGRAM STUDI',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        skHeadline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Nomor: $skNumber',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace',
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. Mukadimah Penetapan SK
                  Text(
                    'Kepala Program Studi $prodiName Universitas Boash dengan ini menetapkan agenda dan penunjukan pembimbingan $jenisBimbingan Tahun Akademik ${data.tahunAkademik} kepada mahasiswa berikut:',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.55,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Rincian Identitas & Agenda Bimbingan (100% dari API)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _skDataRow('Nama Mahasiswa', studentName, isBold: true),
                        _skDataRow('NPM', data.npm, isBold: true),
                        _skDataRow('Program Studi', prodiName),
                        _skDataRow('Tahun Akademik', data.tahunAkademik),
                        _skDataRow(
                          'Periode Bimbingan',
                          '${data.tanggalMulai} s.d. ${data.tanggalSelesai}',
                        ),
                        _skDataRow(
                          'Dosen Pembimbing',
                          'NIP. ${data.nipDosen}',
                          isBold: true,
                        ),
                        _skDataRow(
                          'Topik Penelitian',
                          data.topik.isNotEmpty ? data.topik : '-',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 5. Kotak Judul & Fokus Permasalahan
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTugasAkhir ? 'JUDUL TUGAS AKHIR' : 'JUDUL PROPOSAL',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          judulDisplay.isNotEmpty ? judulDisplay : '-',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.4,
                          ),
                        ),
                        if (data.permasalahan.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Divider(
                            height: 1,
                            color: AppColors.gold.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'LATAR BELAKANG / PERMASALAHAN',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data.permasalahan,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.5,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 6. Penutup SK
                  const Text(
                    'Demikian Surat Keputusan ini ditetapkan untuk dilaksanakan dengan penuh tanggung jawab selama periode bimbingan yang berlaku.',
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 7. Pengesahan, Stempel SK Sah & Tanda Tangan Kepala Program Studi
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.rotate(
                            angle: -math.pi / 18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.navy,
                                  width: 1.6,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'SK BERLAKU',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.offWhite,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.qr_code_2_rounded,
                              size: 44,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tervalidasi digital melalui\nSIAKAD Universitas Boash.',
                            style: TextStyle(
                              fontSize: 8,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Ditetapkan: ${data.tanggalMulai.isNotEmpty ? data.tanggalMulai : '-'}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Kepala Program Studi,',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                            Text(
                              prodiName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 36),
                            Container(
                              width: 128,
                              height: 0.9,
                              color: AppColors.ink,
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Kaprodi Universitas Boash',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skDataRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
