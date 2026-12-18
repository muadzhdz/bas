import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../api/kehadiran_api.dart';
import '../models/kehadiran_model.dart';
import '../models/user_model.dart';
import '../services/qr_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/sweet_alert.dart';

enum _PresensiTab { scanner, history }

class PresensiScreen extends StatefulWidget {
  final UserModel? user;

  const PresensiScreen({super.key, this.user});

  @override
  State<PresensiScreen> createState() => _PresensiScreenState();
}

class _PresensiScreenState extends State<PresensiScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final QrService _qrService = QrService();
  final KehadiranApi _kehadiranApi = KehadiranApi();

  late Future<List<KehadiranModel>> _kehadiranFuture;
  _PresensiTab _activeTab = _PresensiTab.scanner;
  bool _isProcessing = false;
  bool _isTorchOn = false;

  @override
  void initState() {
    super.initState();
    _loadKehadiran();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _loadKehadiran() {
    final userId = widget.user?.userid.toString().trim() ?? '';
    setState(() {
      _kehadiranFuture = userId.isEmpty
          ? Future<List<KehadiranModel>>.value([])
          : _kehadiranApi.fetchKehadiranByUserId(userId);
    });
  }

  Future<void> _handleRefresh() async {
    _loadKehadiran();
    await _kehadiranFuture;
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null ||
        barcode.rawValue == null ||
        barcode.rawValue!.trim().isEmpty) {
      return;
    }

    final code = barcode.rawValue!.trim();
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    final isValid = _qrService.validateQr(code) || code.length >= 4;
    final displayName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : '-';
    final displayNpm = widget.user?.userid.toString().trim() ?? '-';

    if (isValid) {
      final now = DateTime.now();
      final jam =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
      final tanggal =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final record = KehadiranModel(
        id: 0,
        userId: displayNpm,
        jamLogin: jam,
        kodeMatkul: code.contains('-') ? code.split('-').first : 'GC327',
        kodeKelas: 'A',
        tanggal: tanggal,
        keterangan: '1',
        session: '1',
        tahunAkademik: '2026/2027',
        semester: '1',
        bhadirCheck: '1',
      );

      try {
        final submitted = await _kehadiranApi.submitKehadiran(record);
        if (!mounted) return;

        if (submitted) {
          await SweetAlert.success(
            context: context,
            title: 'Presensi Tercatat',
            message:
                '$displayName ($displayNpm)\nMatkul ${record.kodeMatkul} • Jam $jam',
            autoCloseDuration: const Duration(milliseconds: 2200),
          );
          if (!mounted) return;
          _loadKehadiran();
        } else {
          await SweetAlert.error(
            context: context,
            title: 'Presensi Gagal',
            message: 'Gagal mengirim data presensi ke server. Coba lagi.',
            buttonText: 'Tutup',
          );
        }
      } catch (_) {
        if (mounted) {
          await SweetAlert.error(
            context: context,
            title: 'Presensi Gagal',
            message: 'Terjadi kesalahan jaringan saat mencatat presensi.',
            buttonText: 'Tutup',
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      }
    } else {
      if (mounted) {
        await SweetAlert.error(
          context: context,
          title: 'QR Tidak Valid',
          message:
              'Kode "$code" tidak terdaftar sebagai QR presensi perkuliahan yang sah.',
          buttonText: 'Scan Ulang',
        );
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      }
    }
  }

  Future<void> _toggleTorch() async {
    HapticFeedback.selectionClick();
    await _controller.toggleTorch();
    if (mounted) setState(() => _isTorchOn = !_isTorchOn);
  }

  Future<void> _switchCamera() async {
    HapticFeedback.selectionClick();
    await _controller.switchCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppleGlassAppBar(
        title: 'Presensi Perkuliahan',
        actions: [
          if (_activeTab == _PresensiTab.history)
            AppleBarAction(
              icon: Icons.refresh_rounded,
              tooltip: 'Segarkan',
              onTap: _loadKehadiran,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: AppleSegmentedControl<_PresensiTab>(
              items: const [
                (_PresensiTab.scanner, 'Scan QR'),
                (_PresensiTab.history, 'Riwayat Kehadiran'),
              ],
              selected: _activeTab,
              onChanged: (v) => setState(() => _activeTab = v),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.normal,
              child: _activeTab == _PresensiTab.scanner
                  ? KeyedSubtree(
                      key: const ValueKey('scanner'),
                      child: _scannerTab(),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('history'),
                      child: _historyTab(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scannerTab() {
    final displayName = widget.user?.nama.trim().isNotEmpty == true
        ? widget.user!.nama
        : '-';
    final displayNpm = widget.user?.userid.toString().trim().isNotEmpty == true
        ? 'NPM ${widget.user!.userid}'
        : 'NPM -';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            const Center(child: _MinimalistScannerReticle()),
            // Top frosted Navy glass identity pill
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyDark.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              Text(
                                displayNpm,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: AppText.tabular,
                                  color: AppColors.gold,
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
                            color: const Color(0xFF16A34A)
                                .withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFF4ADE80)
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 6,
                                color: Color(0xFF4ADE80),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Siap Scan',
                                style: TextStyle(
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
                  ),
                ),
              ),
            ),

            // Bottom frosted Navy HUD controls
            Positioned(
              bottom: 18,
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyDark.withValues(alpha: 0.76),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      children: [
                        _hudCircleButton(
                          icon: _isTorchOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          active: _isTorchOn,
                          onTap: _toggleTorch,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Arahkan ke QR Dosen',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Posisikan kode di dalam bingkai bidik',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _hudCircleButton(
                          icon: Icons.cameraswitch_rounded,
                          active: false,
                          onTap: _switchCamera,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hudCircleButton({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? AppColors.gold
              : AppColors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
          color: active ? AppColors.navyDark : AppColors.white,
        ),
      ),
    );
  }

  Widget _historyTab() {
    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _handleRefresh,
      child: FutureBuilder<List<KehadiranModel>>(
        future: _kehadiranFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ShimmerListPlaceholder(itemCount: 4, cardHeight: 80);
          }

          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppleEmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Gagal Memuat Riwayat',
                  subtitle: 'Periksa koneksi internet Anda dan coba lagi.',
                  actionLabel: 'Coba Lagi',
                  onAction: _loadKehadiran,
                ),
              ],
            );
          }

          final items = snapshot.data ?? [];
          final hadirCount = items.where((i) => i.isHadir).length;
          final pct = items.isEmpty
              ? 0
              : ((hadirCount / items.length) * 100).round();

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TOTAL HADIR', style: AppText.overline),
                          const SizedBox(height: 4),
                          Text(
                            '$hadirCount',
                            style: AppText.largeTitle.copyWith(
                              fontSize: 25,
                              fontFeatures: AppText.tabular,
                            ),
                          ),
                          Text(
                            'dari ${items.length} sesi',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TINGKAT HADIR', style: AppText.overline),
                          const SizedBox(height: 4),
                          Text(
                            '$pct%',
                            style: AppText.largeTitle.copyWith(
                              fontSize: 25,
                              color: AppColors.navy,
                              fontFeatures: AppText.tabular,
                            ),
                          ),
                          const Text('Rekap aktif', style: AppText.caption),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (items.isEmpty)
                const AppleEmptyState(
                  icon: Icons.event_busy_rounded,
                  title: 'Belum Ada Riwayat Presensi',
                  subtitle:
                      'Pindai QR Code dosen untuk mencatat kehadiran kuliah.',
                )
              else
                AppleInsetGroup(
                  header: 'Catatan Kehadiran',
                  children: [
                    for (final item in items)
                      AppleGroupRow(
                        icon: Icons.class_outlined,
                        iconBg: item.isHadir
                            ? AppColors.successSoft
                            : AppColors.dangerSoft,
                        iconColor: item.isHadir
                            ? AppColors.success
                            : AppColors.danger,
                        label: '${item.kodeMatkul} • Sesi ${item.session}',
                        value: '${item.tanggal}\n${item.jamLogin}',
                        trailing: ApplePillBadge(
                          label: item.isHadir ? 'Hadir' : 'Absen',
                          tone: item.isHadir
                              ? ApplePillTone.success
                              : ApplePillTone.danger,
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MinimalistScannerReticle extends StatefulWidget {
  const _MinimalistScannerReticle();

  @override
  State<_MinimalistScannerReticle> createState() =>
      _MinimalistScannerReticleState();
}

class _MinimalistScannerReticleState extends State<_MinimalistScannerReticle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _CornerBracketPainter()),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final y = 18 + (_controller.value * 192);
              return Positioned(
                top: y,
                left: 16,
                right: 16,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.gold,
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.75),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  const _CornerBracketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    const double len = 28;
    const double r = 16;

    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(len, 0),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, len),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - len)
        ..lineTo(0, size.height - r)
        ..quadraticBezierTo(0, size.height, r, size.height)
        ..lineTo(len, size.height),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width - r, size.height)
        ..quadraticBezierTo(
          size.width,
          size.height,
          size.width,
          size.height - r,
        )
        ..lineTo(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
