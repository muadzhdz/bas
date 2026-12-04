import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/info_api.dart';
import '../api/mahasiswa_api.dart';
import '../models/info_model.dart';
import '../models/mahasiswa_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_components.dart';
import '../ui/apple_toast.dart';

class InfoScreen extends StatefulWidget {
  final UserModel? user;

  const InfoScreen({super.key, this.user});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  final InfoApi _infoApi = InfoApi();
  final MahasiswaApi _mahasiswaApi = MahasiswaApi();

  bool _isLoading = true;
  String? _errorMessage;
  List<InfoModel> _items = [];
  MahasiswaModel? _mahasiswa;
  String? _prodiCode;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      MahasiswaModel? mhs = await SessionService.getMahasiswa();
      final npm = widget.user?.userid.toString().trim() ?? '';

      if (mhs == null && npm.isNotEmpty) {
        final fresh = await _mahasiswaApi.fetchMahasiswaByNpm(npm);
        if (fresh != null) {
          await SessionService.saveMahasiswa(fresh);
          mhs = fresh;
        }
      }

      final prodiCode = mhs?.kdProgstudi.trim().isNotEmpty == true
          ? mhs!.kdProgstudi.trim()
          : await SessionService.getProdiCode();

      final filtered = (prodiCode != null && prodiCode.trim().isNotEmpty)
          ? await _infoApi.fetchInfoByProdi(prodiCode)
          : <InfoModel>[];

      if (!mounted) return;
      setState(() {
        _mahasiswa = mhs;
        _prodiCode = prodiCode;
        _items = filtered;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat informasi. Periksa koneksi internet Anda dan coba lagi.';
        _isLoading = false;
      });
    }
  }

  void _showDetail(BuildContext context, InfoModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.sumber,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Prodi ${item.kodeProdi}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (item.tanggalPosting != null &&
                      item.tanggalPosting!.isNotEmpty)
                    Text(
                      item.tanggalPosting!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                item.judul,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 14),
              Text(
                item.isi,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AppleButton(
                      label: 'Salin',
                      icon: Icons.copy_rounded,
                      style: AppleButtonStyle.tinted,
                      capsule: true,
                      height: 44,
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: '${item.judul}\n\n${item.isi}'),
                        );
                        Navigator.pop(context);
                        AppleToast.show(
                          this.context,
                          title: 'Informasi disalin',
                          description: item.judul,
                          tone: AppleToastTone.success,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppleButton(
                      label: 'Tutup',
                      style: AppleButtonStyle.filled,
                      capsule: true,
                      height: 44,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prodiTitle = _mahasiswa?.namaProdi ?? 'Program Studi';
    final prodiCodeDisplay = (_prodiCode != null && _prodiCode!.isNotEmpty)
        ? _prodiCode!
        : '-';

    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F7),
      body: Column(
        children: [
          // Header Channel Chat ala WhatsApp dengan warna template Navy + Gold
          _buildChatChannelHeader(prodiTitle, prodiCodeDisplay),
          if (_isSearching) _buildInChatSearchBar(),

          // Area Percakapan dengan Wallpaper Pola Akademik Halus
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _ChatWallpaperPainter()),
                ),
                RefreshIndicator(
                  color: AppColors.navy,
                  onRefresh: _loadInfo,
                  child: _buildChatBody(prodiTitle, prodiCodeDisplay),
                ),
              ],
            ),
          ),

          // Bar Read-Only ala WhatsApp Announcement Channel (diberi ruang aman FloatingPillNavBar)
          _buildReadOnlyChannelFooter(prodiCodeDisplay),
        ],
      ),
    );
  }

  Widget _buildInChatSearchBar() {
    return Container(
      color: AppColors.navy,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
        decoration: InputDecoration(
          hintText: 'Cari informasi prodi...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
          prefixIcon: const Icon(Icons.search_rounded, size: 19),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildChatChannelHeader(String prodiTitle, String prodiCodeDisplay) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: AppColors.navy,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 60,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0x40D3A62A), width: 1.0),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 1.5),
                  ),
                  child: Image.asset(
                    'assets/images/boash.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              prodiTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 14.5,
                            color: AppColors.gold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Channel Prodi • Kode $prodiCodeDisplay',
                        style: const TextStyle(
                          color: Color(0xFFB3C3DC),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isSearching = !_isSearching;
                      if (!_isSearching) {
                        _searchController.clear();
                        _searchQuery = '';
                      }
                    });
                  },
                  icon: Icon(
                    _isSearching
                        ? Icons.search_off_rounded
                        : Icons.search_rounded,
                    color: AppColors.gold,
                    size: 20,
                  ),
                  tooltip: 'Cari Pesan',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatBody(String prodiTitle, String prodiCodeDisplay) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.navy),
      );
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.muted),
          const SizedBox(height: 12),
          const Text(
            'Gagal memuat informasi',
            textAlign: TextAlign.center,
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
          Center(
            child: OutlinedButton(
              onPressed: _loadInfo,
              child: const Text('Coba Lagi'),
            ),
          ),
        ],
      );
    }

    if (_items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 40),
          Center(
            child: _DateSeparatorPill(
              label: 'Prodi $prodiTitle (Kode $prodiCodeDisplay)',
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.mark_chat_read_outlined,
                  size: 44,
                  color: AppColors.navy,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Belum Ada Informasi Untuk Prodi Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pesan informasi hanya ditampilkan jika kode program studi sesuai (Kode Prodi: $prodiCodeDisplay).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _loadInfo,
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Bangun daftar pesan + pemisah tanggal ala WhatsApp
    final List<Widget> chatWidgets = [
      Center(
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.goldSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: AppColors.navy,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Informasi terfilter khusus Prodi $prodiTitle (Kode $prodiCodeDisplay)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    final visibleItems = _searchQuery.isEmpty
        ? _items
        : _items.where((item) {
            final q = _searchQuery.toLowerCase();
            return item.judul.toLowerCase().contains(q) ||
                item.isi.toLowerCase().contains(q) ||
                item.sumber.toLowerCase().contains(q);
          }).toList();

    String? lastDateHeader;
    for (final item in visibleItems) {
      final dateLabel =
          (item.tanggalPosting != null && item.tanggalPosting!.isNotEmpty)
          ? item.tanggalPosting!
          : 'Pengumuman Program Studi';

      if (dateLabel != lastDateHeader) {
        chatWidgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(child: _DateSeparatorPill(label: dateLabel)),
          ),
        );
        lastDateHeader = dateLabel;
      }

      chatWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _WhatsAppInfoBubble(
            item: item,
            onTap: () => _showDetail(context, item),
          ),
        ),
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 20),
      children: chatWidgets,
    );
  }

  Widget _buildReadOnlyChannelFooter(String prodiCodeDisplay) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.campaign_rounded, size: 16, color: AppColors.navy),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Hanya Admin Prodi $prodiCodeDisplay yang dapat mengirim informasi',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateSeparatorPill extends StatelessWidget {
  final String label;

  const _DateSeparatorPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFDDE5F2),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.06),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

class _WhatsAppInfoBubble extends StatelessWidget {
  final InfoModel item;
  final VoidCallback onTap;

  const _WhatsAppInfoBubble({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.84;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ekor bubble kiri atas khas WhatsApp
            const Padding(
              padding: EdgeInsets.only(top: 0),
              child: CustomPaint(
                size: Size(10, 14),
                painter: _BubbleTailPainter(color: AppColors.white),
              ),
            ),
            Flexible(
              child: Material(
                color: AppColors.white,
                elevation: 1.5,
                shadowColor: AppColors.navy.withValues(alpha: 0.14),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                  topLeft: Radius.circular(2),
                ),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                    topLeft: Radius.circular(2),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(13, 10, 12, 8),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                        topLeft: Radius.circular(2),
                      ),
                      border: Border.all(
                        color: AppColors.navy.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Baris Pengirim + Badge Kode Prodi
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                item.sumber,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.goldSoft,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Prodi ${item.kodeProdi}',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navyDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Judul Informasi
                        Text(
                          item.judul,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Isi Pesan Informasi
                        Text(
                          item.isi,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Timestamp + Double Check warna Gold template
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Text(
                              (item.tanggalPosting != null &&
                                      item.tanggalPosting!.isNotEmpty)
                                  ? item.tanggalPosting!
                                  : 'Info #${item.id}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.done_all_rounded,
                              size: 14,
                              color: AppColors.gold,
                            ),
                          ],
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
}

class _BubbleTailPainter extends CustomPainter {
  final Color color;

  const _BubbleTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, 0)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.35,
        size.width,
        size.height,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ChatWallpaperPainter extends CustomPainter {
  const _ChatWallpaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = AppColors.navy.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const double step = 44;
    for (double y = 16; y < size.height; y += step) {
      final offsetX = ((y ~/ step).isEven) ? 0.0 : step / 2;
      for (double x = 16 + offsetX; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 2.2, dotPaint);
        if (((x + y) ~/ step) % 3 == 0) {
          canvas.drawCircle(Offset(x + 14, y + 14), 6.5, ringPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
