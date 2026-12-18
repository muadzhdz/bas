import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/finance_api.dart';
import '../api/setting_api.dart';
import '../models/finance_model.dart';
import '../models/mahasiswa_model.dart';
import '../models/setting_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../widgets/shimmer_loading.dart';

class FinanceScreen extends StatefulWidget {
  final UserModel? user;

  const FinanceScreen({super.key, this.user});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final FinanceApi _financeApi = FinanceApi();
  final SettingApi _settingApi = SettingApi();

  bool _isLoading = true;
  String? _errorMessage;
  List<FinanceModel> _allPayments = [];
  SettingModel? _setting;
  MahasiswaModel? _mahasiswa;

  String _selectedTahun = 'Semua';
  String _selectedSemester = 'Semua';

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
            ? Future<List<FinanceModel>>.value([])
            : _financeApi.fetchPaymentsByNpm(npm),
        _settingApi.fetchActiveSetting(),
      ]);

      final payments = results[0] as List<FinanceModel>;
      final freshSetting = results[1] as SettingModel?;
      final activeSetting = freshSetting ?? cachedSetting;
      if (freshSetting != null) {
        await SessionService.saveSetting(freshSetting);
      }

      // Urutkan transaksi terbaru di atas berdasarkan tanggal bayar & nid.
      final sorted = List<FinanceModel>.from(payments)
        ..sort((a, b) {
          final dateCmp = b.tanggalBayar.compareTo(a.tanggalBayar);
          if (dateCmp != 0) return dateCmp;
          return b.id.compareTo(a.id);
        });

      final availableYears = _extractYears(sorted, activeSetting);
      String nextTahun = _selectedTahun;
      String nextSemester = _selectedSemester;

      final isInitialOrInvalid =
          _allPayments.isEmpty ||
          (nextTahun != 'Semua' && !availableYears.contains(nextTahun));

      if (isInitialOrInvalid) {
        final settingYear = activeSetting?.thnAkademik.trim() ?? '';
        final settingSem = activeSetting?.semesterNow.trim() ?? '';

        final hasSettingExact =
            settingYear.isNotEmpty &&
            sorted.any(
              (p) =>
                  p.tahunAkademik == settingYear &&
                  p.normalizedSemester == settingSem,
            );

        if (hasSettingExact) {
          nextTahun = settingYear;
          nextSemester = settingSem;
        } else if (settingYear.isNotEmpty &&
            sorted.any((p) => p.tahunAkademik == settingYear)) {
          final firstInSettingYear = sorted.firstWhere(
            (p) => p.tahunAkademik == settingYear,
          );
          nextTahun = settingYear;
          nextSemester = firstInSettingYear.normalizedSemester.isNotEmpty
              ? firstInSettingYear.normalizedSemester
              : 'ganjil';
        } else if (sorted.isNotEmpty) {
          nextTahun = sorted.first.tahunAkademik.isNotEmpty
              ? sorted.first.tahunAkademik
              : 'Semua';
          nextSemester = sorted.first.normalizedSemester.isNotEmpty
              ? sorted.first.normalizedSemester
              : 'ganjil';
        } else {
          nextTahun = settingYear.isNotEmpty ? settingYear : 'Semua';
          nextSemester = settingSem.isNotEmpty ? settingSem : 'ganjil';
        }
      }

      if (!mounted) return;
      setState(() {
        _mahasiswa = cachedMhs;
        _setting = activeSetting;
        _allPayments = sorted;
        _selectedTahun = nextTahun;
        _selectedSemester = nextSemester;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data keuangan. Periksa koneksi internet Anda dan coba lagi.';
        _isLoading = false;
      });
    }
  }

  List<String> _extractYears(
    List<FinanceModel> payments,
    SettingModel? setting,
  ) {
    final set = <String>{};
    for (final p in payments) {
      if (p.tahunAkademik.isNotEmpty) set.add(p.tahunAkademik);
    }
    if (setting != null && setting.thnAkademik.trim().isNotEmpty) {
      set.add(setting.thnAkademik.trim());
    }
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  List<FinanceModel> get _filteredPayments {
    return _allPayments.where((item) {
      final matchYear =
          _selectedTahun == 'Semua' || item.tahunAkademik == _selectedTahun;
      final matchSem =
          _selectedSemester == 'Semua' ||
          item.normalizedSemester == _selectedSemester;
      return matchYear && matchSem;
    }).toList();
  }

  String _formatCurrency(int amount) {
    final isNegative = amount < 0;
    final str = amount.abs().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    final formatted = buffer.toString().split('').reversed.join('');
    return isNegative ? '-Rp $formatted' : 'Rp $formatted';
  }

  String get _semesterFilterLabel {
    switch (_selectedSemester) {
      case 'ganjil':
        return 'Ganjil';
      case 'genap':
        return 'Genap';
      default:
        return 'Semua Semester';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppleGlassAppBar(
        title: 'Keuangan',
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
      return const ShimmerListPlaceholder(itemCount: 3, cardHeight: 110);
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
                'Gagal memuat data keuangan',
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

    final years = _extractYears(_allPayments, _setting);
    final filtered = _filteredPayments;
    final totalAmount = filtered.fold<int>(
      0,
      (sum, item) => sum + item.nominal,
    );

    final studentName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : (_mahasiswa?.nama.trim().isNotEmpty == true ? _mahasiswa!.nama : '-');
    final studentNpm = widget.user?.userid.toString().trim() ?? '-';

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          _buildFilterCard(years),
          const SizedBox(height: 14),
          _buildPeriodSummaryBar(filtered.length, totalAmount),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            _buildEmptyReceiptState()
          else
            for (final item in filtered) ...[
              ApplePressable(
                scale: 0.985,
                onTap: () => _openReceiptZoomModal(
                  context,
                  item: item,
                  studentName: studentName,
                  studentNpm: studentNpm,
                  prodiName: _mahasiswa?.namaProdi,
                ),
                child: _ReceiptPaperCard(
                  item: item,
                  studentName: studentName,
                  studentNpm: studentNpm,
                  prodiName: _mahasiswa?.namaProdi,
                ),
              ),
              const SizedBox(height: 18),
            ],
        ],
      ),
    );
  }

  void _openReceiptZoomModal(
    BuildContext context, {
    required FinanceModel item,
    required String studentName,
    required String studentNpm,
    String? prodiName,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.pop(dialogContext),
                icon: const Icon(Icons.close_rounded, color: AppColors.white),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.navy.withValues(alpha: 0.85),
                ),
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 2.5,
                child: SingleChildScrollView(
                  child: _ReceiptPaperCard(
                    item: item,
                    studentName: studentName,
                    studentNpm: studentNpm,
                    prodiName: prodiName,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard(List<String> years) {
    final yearOptions = ['Semua', ...years];
    final currentYear = yearOptions.contains(_selectedTahun)
        ? _selectedTahun
        : 'Semua';

    return AppleCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppleSelectTile(
            label: 'TAHUN AKADEMIK',
            value: currentYear == 'Semua'
                ? 'Semua Tahun Akademik'
                : 'Tahun Akademik $currentYear',
            icon: Icons.calendar_today_outlined,
            onTap: () async {
              final picked = await showApplePickerSheet<String>(
                context: context,
                title: 'Pilih Tahun Akademik',
                selected: currentYear,
                options: yearOptions
                    .map(
                      (y) => (
                        y,
                        y == 'Semua'
                            ? 'Semua Tahun Akademik'
                            : 'Tahun Akademik $y',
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
          const SizedBox(height: 10),
          AppleSegmentedControl<String>(
            items: const [
              ('ganjil', 'Ganjil'),
              ('genap', 'Genap'),
              ('Semua', 'Semua'),
            ],
            selected: _selectedSemester,
            onChanged: (v) => setState(() => _selectedSemester = v),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSummaryBar(int count, int totalAmount) {
    final tahunLabel = _selectedTahun == 'Semua'
        ? 'Semua T.A.'
        : 'T.A. $_selectedTahun';

    return AppleCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$tahunLabel • ${_semesterFilterLabel.toUpperCase()}',
                  style: AppText.overline.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(totalAmount),
                  style: AppText.largeTitle.copyWith(
                    fontSize: 22,
                    color: AppColors.navy,
                    fontFeatures: AppText.tabular,
                  ),
                ),
              ],
            ),
          ),
          ApplePillBadge(
            label: '$count Kwitansi',
            tone: ApplePillTone.gold,
            icon: Icons.receipt_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReceiptState() {
    return AppleEmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'Tidak Ada Kwitansi Pada Periode Ini',
      subtitle:
          'Belum ditemukan catatan pembayaran untuk ${_selectedTahun == 'Semua' ? 'semua tahun akademik' : 'T.A. $_selectedTahun'} ($_semesterFilterLabel).',
    );
  }
}

class _ReceiptPaperCard extends StatelessWidget {
  final FinanceModel item;
  final String studentName;
  final String studentNpm;
  final String? prodiName;

  const _ReceiptPaperCard({
    required this.item,
    required this.studentName,
    required this.studentNpm,
    this.prodiName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFD5D9E0)),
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
            // Strip dekoratif vertikal di sisi kiri kertas kwitansi
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 6, color: AppColors.navy),
            ),

            // Watermark logo Boash
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.055,
                  child: Image.asset(
                    'assets/images/boash.png',
                    width: 210,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Kwitansi
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/boash.png',
                            width: 42,
                            height: 42,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'UNIVERSITAS BOASH',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                    color: AppColors.navy,
                                  ),
                                ),
                                Text(
                                  'BAGIAN KEUANGAN & ADMINISTRASI',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.navy,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'KWITANSI',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'No. ${item.nomorKwitansi}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(height: 2, color: AppColors.navy),
                      const SizedBox(height: 1.5),
                      Container(height: 0.8, color: AppColors.gold),
                    ],
                  ),
                ),

                // Isi Formulir Kwitansi
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _receiptRow(
                        'Telah Terima Dari',
                        '$studentName (NPM $studentNpm)',
                        isBold: true,
                      ),
                      if (prodiName != null && prodiName!.isNotEmpty)
                        _receiptRow('Program Studi', prodiName!),
                      _receiptRow(
                        'Periode Akademik',
                        '${item.tahunAkademik} — Semester ${item.semesterLabel}',
                      ),
                      _receiptRow(
                        'Untuk Pembayaran',
                        item.keterangan.isNotEmpty ? item.keterangan : '-',
                        isBold: true,
                      ),
                      if (item.regId != null && item.regId!.isNotEmpty)
                        _receiptRow('No. Registrasi', item.regId!),
                      const SizedBox(height: 8),
                      const Text(
                        'Uang Sejumlah :',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Text(
                          item.terbilang,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Garis Sobekan Perforated Khas Kwitansi
                const _PerforatedReceiptDivider(),

                // Footer: Kotak Nominal + Stempel LUNAS + Tanggal & Petugas
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Kotak Nominal Resmi Kwitansi
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'JUMLAH BAYAR',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                border: Border.all(
                                  color: AppColors.navy,
                                  width: 1.6,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${item.formattedNominal},-',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Stempel LUNAS miring
                      Transform.rotate(
                        angle: -math.pi / 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF15803D),
                              width: 1.8,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LUNAS',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Tanggal & Petugas
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              item.tanggalBayar.isNotEmpty
                                  ? item.tanggalBayar
                                  : '-',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Bagian Keuangan',
                              style: TextStyle(
                                fontSize: 9,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: 84,
                              height: 0.8,
                              color: AppColors.ink,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.userEntry.isNotEmpty
                                  ? 'Petugas: ${item.userEntry}'
                                  : 'Tervalidasi Digital',
                              style: const TextStyle(
                                fontSize: 8.5,
                                color: AppColors.muted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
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
    );
  }

  Widget _receiptRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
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
            style: TextStyle(
              fontSize: 10.5,
              color: AppColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 2),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                ),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerforatedReceiptDivider extends StatelessWidget {
  const _PerforatedReceiptDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashCount = (constraints.maxWidth / 10).floor();
          return Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  dashCount,
                  (_) => Container(
                    width: 5,
                    height: 1.2,
                    color: const Color(0xFFCBD5E1),
                  ),
                ),
              ),
              Positioned(
                left: -9,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3F5),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD5D9E0)),
                  ),
                ),
              ),
              Positioned(
                right: -9,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3F5),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD5D9E0)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
