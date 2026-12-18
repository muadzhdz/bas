import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../api/sertifikat_api.dart';
import '../models/mahasiswa_model.dart';
import '../models/sertifikat_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';
import '../ui/apple_toast.dart';
import '../widgets/gender_avatar.dart';
import '../widgets/shimmer_loading.dart';

class SertifikatScreen extends StatefulWidget {
  final UserModel? user;

  const SertifikatScreen({super.key, this.user});

  @override
  State<SertifikatScreen> createState() => _SertifikatScreenState();
}

class _SertifikatScreenState extends State<SertifikatScreen> {
  final SertifikatApi _sertifikatApi = SertifikatApi();

  bool _isLoading = true;
  String? _errorMessage;
  List<SertifikatModel> _items = [];
  MahasiswaModel? _mahasiswa;

  bool _isGridView = false;
  String _selectedHighlight = 'Semua';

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
      final list = npm.isEmpty
          ? <SertifikatModel>[]
          : await _sertifikatApi.fetchSertifikatByNpm(npm);

      if (!mounted) return;
      setState(() {
        _mahasiswa = cachedMhs;
        _items = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat sertifikat. Periksa koneksi internet Anda dan coba lagi.';
        _isLoading = false;
      });
    }
  }

  List<String> get _highlightCategories {
    final tags = <String>{};
    for (final item in _items) {
      final kat = item.kategori.trim();
      if (kat.isNotEmpty && !kat.toLowerCase().startsWith('kategori_')) {
        tags.add(kat);
      }
      final tkt = item.tingkat.trim();
      if (tkt.isNotEmpty && !tkt.toLowerCase().startsWith('tingkat_')) {
        tags.add(tkt);
      }
    }
    return ['Semua', ...tags.take(8)];
  }

  List<SertifikatModel> get _filteredItems {
    if (_selectedHighlight == 'Semua') return _items;
    final target = _selectedHighlight.toLowerCase();
    return _items.where((item) {
      return item.kategori.toLowerCase().trim() == target ||
          item.tingkat.toLowerCase().trim() == target;
    }).toList();
  }

  Future<void> _openCreatePostComposer() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => _CreateSertifikatPostScreen(
          user: widget.user,
          mahasiswa: _mahasiswa,
          sertifikatApi: _sertifikatApi,
        ),
      ),
    );
    if (created == true && mounted) {
      _loadData();
    }
  }

  void _showPostDetail(BuildContext context, SertifikatModel item) {
    final studentName = _displayName;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Header Post
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      GenderAvatar(
                        isFemale: _mahasiswa?.isPerempuan ?? true,
                        size: 36,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              studentName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              item.penyelenggara.isNotEmpty
                                  ? item.penyelenggara
                                  : 'Penyelenggara Kegiatan',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StatusChip(item: item),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Media Sertifikat (ketuk untuk zoom lightbox)
                GestureDetector(
                  onTap: () => _openMediaLightbox(context, item),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 4 / 3,
                        child: _CertificateMediaPreview(item: item),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navyDark.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.zoom_out_map_rounded,
                                size: 13,
                                color: AppColors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Perbesar',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama.isNotEmpty ? item.nama : '-',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 12),
                      _detailRow(
                        'Nomor Sertifikat',
                        item.nomor.isNotEmpty ? item.nomor : '-',
                      ),
                      _detailRow(
                        'Penyelenggara',
                        item.penyelenggara.isNotEmpty
                            ? item.penyelenggara
                            : '-',
                      ),
                      _detailRow(
                        'Jenis Kegiatan',
                        item.jenis.isNotEmpty ? item.jenis : '-',
                      ),
                      _detailRow(
                        'Kategori',
                        item.kategori.isNotEmpty ? item.kategori : '-',
                      ),
                      _detailRow(
                        'Tingkat Kegiatan',
                        item.tingkat.isNotEmpty ? item.tingkat : '-',
                      ),
                      _detailRow('Tanggal Sertifikat', item.formattedDate),
                      _detailRow('Status Verifikasi', item.statusLabel),
                      if (item.file.isNotEmpty &&
                          !item.file.startsWith('data:image/'))
                        _detailRow('Berkas / Tautan', item.file),
                      if (item.catatanVerifikasi.isNotEmpty &&
                          item.catatanVerifikasi != '-')
                        _detailRow(
                          'Catatan Verifikasi',
                          item.catatanVerifikasi,
                        ),
                      if (item.diverifikasiOleh.isNotEmpty &&
                          item.diverifikasiOleh != '-')
                        _detailRow('Diverifikasi Oleh', item.diverifikasiOleh),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.navy,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Tutup',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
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
    );
  }

  void _openMediaLightbox(BuildContext context, SertifikatModel item) {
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
                maxScale: 3.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _CertificateMediaPreview(item: item),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _displayName {
    if (widget.user?.nama.trim().isNotEmpty == true) {
      return widget.user!.nama.trim();
    }
    if (_mahasiswa?.nama.trim().isNotEmpty == true) {
      return _mahasiswa!.nama.trim();
    }
    return 'Mahasiswa';
  }

  String get _displayNpm => widget.user?.userid.toString().trim() ?? '-';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppleGlassAppBar(
        title: 'sertifikat_${_displayNpm.isEmpty ? "mhs" : _displayNpm}',
        actions: [
          AppleBarAction(
            icon: Icons.add_box_outlined,
            tooltip: 'Postingan Baru',
            onTap: _openCreatePostComposer,
          ),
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
      return const ShimmerListPlaceholder(itemCount: 3, cardHeight: 160);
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
                'Gagal memuat sertifikat',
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

    final verifiedCount = _items.where((i) => i.isVerified).length;
    final pendingCount = _items.where((i) => i.isPending).length;
    final highlights = _highlightCategories;
    final visibleItems = _filteredItems;

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Instagram Profile Header
          SliverToBoxAdapter(
            child: _buildInstagramProfileHeader(
              total: _items.length,
              verified: verifiedCount,
              pending: pendingCount,
            ),
          ),

          // 2. Instagram Story Highlights (Filter Kategori/Tingkat)
          if (highlights.length > 1)
            SliverToBoxAdapter(child: _buildHighlightsBar(highlights)),

          // 3. Instagram Tab Switcher (Feed / Grid 3-Kolom)
          SliverToBoxAdapter(child: _buildViewModeTabs()),

          // 4. Konten Postingan Sertifikat (Feed atau Grid)
          if (visibleItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ink, width: 1.8),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_outlined,
                        size: 34,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Belum Ada Postingan Sertifikat',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bagikan sertifikat prestasi, pelatihan, atau seminar Anda di portofolio ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _openCreatePostComposer,
                      icon: const Icon(Icons.add_box_outlined, size: 18),
                      label: const Text('Unggah Sertifikat Pertama'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        minimumSize: const Size(210, 44),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_isGridView)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = visibleItems[index];
                  return _InstagramGridTile(
                    item: item,
                    onTap: () => _showPostDetail(context, item),
                  );
                }, childCount: visibleItems.length),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = visibleItems[index];
                return _InstagramPostCard(
                  item: item,
                  studentName: _displayName,
                  isFemale: _mahasiswa?.isPerempuan ?? true,
                  onTapDetail: () => _showPostDetail(context, item),
                );
              }, childCount: visibleItems.length),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 36)),
        ],
      ),
    );
  }

  Widget _buildInstagramProfileHeader({
    required int total,
    required int verified,
    required int pending,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar dengan Ring Gradient khas Instagram Story (Navy -> Gold)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.navy, AppColors.gold, Color(0xFFF59E0B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: GenderAvatar(
                    isFemale: _mahasiswa?.isPerempuan ?? true,
                    size: 68,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 3 Kolom Statistik khas Profil Instagram
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _igStatColumn('$total', 'Postingan'),
                    _igStatColumn('$verified', 'Terverifikasi'),
                    _igStatColumn('$pending', 'Menunggu'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Bio Mahasiswa
          Text(
            _displayName,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _mahasiswa?.namaProdi ?? 'Portofolio Prestasi Mahasiswa',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'NPM $_displayNpm • Galeri Sertifikat & Pencapaian Akademik',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          // Tombol Aksi khas Instagram Profile (Apple buttons palet BAS)
          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppleButton(
                  label: 'Unggah Sertifikat',
                  icon: Icons.add_box_outlined,
                  style: AppleButtonStyle.filled,
                  height: 40,
                  onPressed: _openCreatePostComposer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: AppleButton(
                  label: 'Segarkan',
                  style: AppleButtonStyle.tinted,
                  height: 40,
                  onPressed: _loadData,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _igStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.muted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsBar(List<String> highlights) {
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: highlights.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final label = highlights[index];
          final isSelected = _selectedHighlight == label;
          return GestureDetector(
            onTap: () => setState(() => _selectedHighlight = label),
            child: SizedBox(
              width: 62,
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.navy : AppColors.border,
                        width: isSelected ? 2.2 : 1.3,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? AppColors.goldSoft
                            : AppColors.offWhite,
                      ),
                      child: Icon(
                        label == 'Semua'
                            ? Icons.auto_awesome_rounded
                            : Icons.workspace_premium_outlined,
                        size: 22,
                        color: isSelected ? AppColors.navy : AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected ? AppColors.navy : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildViewModeTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border, width: 0.8),
          bottom: BorderSide(color: AppColors.border, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isGridView = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: !_isGridView ? AppColors.navy : Colors.transparent,
                      width: 2.2,
                    ),
                  ),
                ),
                child: Icon(
                  Icons.view_agenda_outlined,
                  size: 22,
                  color: !_isGridView ? AppColors.navy : AppColors.muted,
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isGridView = true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _isGridView ? AppColors.navy : Colors.transparent,
                      width: 2.2,
                    ),
                  ),
                ),
                child: Icon(
                  Icons.grid_on_rounded,
                  size: 22,
                  color: _isGridView ? AppColors.navy : AppColors.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InstagramPostCard extends StatelessWidget {
  final SertifikatModel item;
  final String studentName;
  final bool isFemale;
  final VoidCallback onTapDetail;

  const _InstagramPostCard({
    required this.item,
    required this.studentName,
    required this.isFemale,
    required this.onTapDetail,
  });

  @override
  Widget build(BuildContext context) {
    final hashtags = [
      if (item.jenis.isNotEmpty) '#${item.jenis.replaceAll(' ', '')}',
      if (item.kategori.isNotEmpty) '#${item.kategori.replaceAll(' ', '')}',
      if (item.tingkat.isNotEmpty) '#${item.tingkat.replaceAll(' ', '')}',
    ].join(' ');

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Post (Avatar + Nama + Lokasi/Penyelenggara + Status)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.navy, AppColors.gold],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: GenderAvatar(isFemale: isFemale, size: 32),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              studentName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          if (item.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 14,
                              color: AppColors.navy,
                            ),
                          ],
                        ],
                      ),
                      if (item.penyelenggara.isNotEmpty)
                        Text(
                          item.penyelenggara,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                _StatusChip(item: item),
                IconButton(
                  onPressed: onTapDetail,
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: AppColors.ink,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          // Area Visual Media Post (Gambar Asli dari API atau Poster Sertifikat)
          GestureDetector(
            onTap: onTapDetail,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: _CertificateMediaPreview(item: item),
            ),
          ),

          // Action Row ala Instagram
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Row(
              children: [
                Icon(
                  item.isVerified
                      ? Icons.workspace_premium_rounded
                      : Icons.workspace_premium_outlined,
                  size: 23,
                  color: item.isVerified ? AppColors.gold : AppColors.ink,
                ),
                const SizedBox(width: 14),
                InkWell(
                  onTap: onTapDetail,
                  child: const Icon(
                    Icons.info_outline_rounded,
                    size: 22,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(width: 12),
                if (item.nomor.isNotEmpty)
                  Expanded(
                    child: Text(
                      'No. ${item.nomor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (item.tingkat.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.tingkat,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Caption + Hashtags + Timestamp ala Instagram
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: '$studentName ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: item.nama.isNotEmpty ? item.nama : '-'),
                    ],
                  ),
                ),
                if (hashtags.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    hashtags,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ],
                if (item.catatanVerifikasi.isNotEmpty &&
                    item.catatanVerifikasi != '-') ...[
                  const SizedBox(height: 4),
                  Text(
                    'Catatan: ${item.catatanVerifikasi}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  item.formattedDate,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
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

class _InstagramGridTile extends StatelessWidget {
  final SertifikatModel item;
  final VoidCallback onTap;

  const _InstagramGridTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _CertificateMediaPreview(item: item, isCompact: true),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.navyDark.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.isVerified
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
                size: 13,
                color: item.isVerified
                    ? const Color(0xFF4ADE80)
                    : AppColors.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateMediaPreview extends StatelessWidget {
  final SertifikatModel item;
  final bool isCompact;

  const _CertificateMediaPreview({required this.item, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = item.decodedBase64Image;
    if (bytes != null) {
      return Container(
        color: const Color(0xFF0F172A),
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackCertificatePoster(),
        ),
      );
    }

    if (item.isNetworkImageUrl) {
      return Container(
        color: AppColors.offWhite,
        child: Image.network(
          item.file.trim(),
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.navy,
              ),
            );
          },
          errorBuilder: (_, _, _) => _fallbackCertificatePoster(),
        ),
      );
    }

    return _fallbackCertificatePoster();
  }

  Widget _fallbackCertificatePoster() {
    if (isCompact) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.navy, AppColors.navyDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.gold,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              item.nama.isNotEmpty ? item.nama : 'Sertifikat',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navy, AppColors.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF8),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.gold,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  (item.jenis.isNotEmpty ? item.jenis : 'SERTIFIKAT')
                      .toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(width: 48, height: 1.5, color: AppColors.gold),
            const SizedBox(height: 10),
            Text(
              item.nama.isNotEmpty ? item.nama : 'Sertifikat Prestasi',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'serif',
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.penyelenggara.isNotEmpty
                  ? item.penyelenggara
                  : 'Penyelenggara Kegiatan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.nomor.isNotEmpty)
                  Text(
                    'No. ${item.nomor}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (item.nomor.isNotEmpty && item.formattedDate != '-')
                  const Text(' • ', style: TextStyle(color: AppColors.muted)),
                if (item.formattedDate != '-')
                  Text(
                    item.formattedDate,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final SertifikatModel item;

  const _StatusChip({required this.item});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    if (item.isVerified) {
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF15803D);
    } else if (item.isRejected) {
      bg = const Color(0xFFFEF2F2);
      fg = AppColors.danger;
    } else {
      bg = AppColors.goldSoft;
      fg = AppColors.navy;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        item.statusLabel,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

/// Layar Form Unggah Sertifikat bergaya Instagram "New Post" Composer.
class _CreateSertifikatPostScreen extends StatefulWidget {
  final UserModel? user;
  final MahasiswaModel? mahasiswa;
  final SertifikatApi sertifikatApi;

  const _CreateSertifikatPostScreen({
    required this.user,
    required this.mahasiswa,
    required this.sertifikatApi,
  });

  @override
  State<_CreateSertifikatPostScreen> createState() =>
      _CreateSertifikatPostScreenState();
}

class _CreateSertifikatPostScreenState
    extends State<_CreateSertifikatPostScreen> {
  final _namaController = TextEditingController();
  final _penyelenggaraController = TextEditingController();
  final _nomorController = TextEditingController();
  final _fileUrlController = TextEditingController();

  String _selectedJenis = 'Pelatihan';
  String _selectedKategori = 'Akademik';
  String _selectedTingkat = 'Nasional';
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  static const List<String> _jenisOptions = [
    'Pelatihan',
    'Kejuaraan',
    'Seminar',
    'Sertifikasi Kompetensi',
    'Penghargaan',
  ];

  static const List<String> _kategoriOptions = ['Akademik', 'Non-Akademik'];

  static const List<String> _tingkatOptions = [
    'Kampus',
    'Regional',
    'Nasional',
    'Internasional',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _penyelenggaraController.dispose();
    _nomorController.dispose();
    _fileUrlController.dispose();
    super.dispose();
  }

  String get _formattedSelectedDate =>
      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitPost() async {
    final nama = _namaController.text.trim();
    final penyelenggara = _penyelenggaraController.text.trim();
    final nomor = _nomorController.text.trim();
    final rawFile = _fileUrlController.text.trim();

    if (nama.isEmpty || penyelenggara.isEmpty || nomor.isEmpty) {
      AppleToast.show(
        context,
        title: 'Data belum lengkap',
        description:
            'Lengkapi nama sertifikat, penyelenggara, dan nomor sertifikat.',
        tone: AppleToastTone.error,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final uploadEpoch = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final certEpoch = _selectedDate.millisecondsSinceEpoch ~/ 1000;
    final npm = widget.user?.userid.toString().trim() ?? '';

    final newModel = SertifikatModel(
      id: '',
      npm: npm,
      nama: nama,
      jenis: _selectedJenis,
      kategori: _selectedKategori,
      penyelenggara: penyelenggara,
      tingkat: _selectedTingkat,
      nomor: nomor,
      file: rawFile.isNotEmpty ? rawFile : 'sertifikat_$uploadEpoch.pdf',
      tanggalSertifikat: certEpoch,
      tanggalUpload: uploadEpoch,
      statusVerifikasi: 'Menunggu Verifikasi',
      catatanVerifikasi: '-',
      diverifikasiOleh: '-',
    );

    final success = await widget.sertifikatApi.createSertifikat(newModel);
    if (!mounted) return;

    if (success) {
      AppleToast.show(
        context,
        title: 'Sertifikat dibagikan',
        description: 'Postingan berhasil ditambahkan ke portofolio Anda.',
        tone: AppleToastTone.success,
      );
      Navigator.pop(context, true);
    } else {
      setState(() => _isSubmitting = false);
      AppleToast.show(
        context,
        title: 'Gagal mengunggah',
        description: 'Terjadi kendala saat mengirim data ke server.',
        tone: AppleToastTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewUrl = _fileUrlController.text.trim();
    final hasValidUrl =
        previewUrl.startsWith('http://') || previewUrl.startsWith('https://');

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppleGlassAppBar(
        title: 'Postingan Sertifikat Baru',
        leading: AppleBarAction(
          icon: Icons.close_rounded,
          tooltip: 'Tutup',
          onTap: () {
            if (!_isSubmitting) Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submitPost,
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.gold,
                    ),
                  )
                : const Text(
                    'Bagikan',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          // Bagian Atas: Thumbnail Preview + Caption (signature layout IG New Post)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: hasValidUrl
                      ? Image.network(
                          previewUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _thumbnailPlaceholder(),
                        )
                      : _thumbnailPlaceholder(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TextField(
                    controller: _namaController,
                    maxLines: 3,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 14, color: AppColors.ink),
                    decoration: const InputDecoration(
                      hintText:
                          'Tulis judul / nama sertifikat prestasi Anda...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.muted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Option Row 1: Penyelenggara (ala "Add Location" di Instagram)
          _igOptionTextRow(
            icon: Icons.location_on_outlined,
            label: 'Penyelenggara',
            hint: 'Misal: Kemdikbud / Universitas Boash',
            controller: _penyelenggaraController,
          ),
          const Divider(height: 1, color: AppColors.border),

          // Option Row 2: Nomor Sertifikat
          _igOptionTextRow(
            icon: Icons.tag_rounded,
            label: 'Nomor Sertifikat',
            hint: 'Misal: SK/042/CERT/2026',
            controller: _nomorController,
          ),
          const Divider(height: 1, color: AppColors.border),

          // Option Row 3: Tanggal Sertifikat
          InkWell(
            onTap: _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: AppColors.navy,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tanggal Sertifikat',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    _formattedSelectedDate,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Option Row 4: Tautan Gambar / File Sertifikat (dengan Live Preview)
          _igOptionTextRow(
            icon: Icons.add_photo_alternate_outlined,
            label: 'URL Gambar / Tautan File (Opsional)',
            hint: 'https://... (otomatis tampil di pratinjau)',
            controller: _fileUrlController,
            onChanged: (_) => setState(() {}),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Kategori dengan AppleSegmentedControl
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('KATEGORI SERTIFIKAT', style: AppText.overline),
                const SizedBox(height: 8),
                AppleSegmentedControl<String>(
                  items: _kategoriOptions.map((o) => (o, o)).toList(),
                  selected: _selectedKategori,
                  onChanged: (v) => setState(() => _selectedKategori = v),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Jenis & Tingkat dengan AppleSelectTile
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AppleSelectTile(
                  label: 'JENIS KEGIATAN',
                  value: _selectedJenis,
                  icon: Icons.workspace_premium_outlined,
                  onTap: () async {
                    final picked = await showApplePickerSheet<String>(
                      context: context,
                      title: 'Pilih Jenis Kegiatan',
                      selected: _selectedJenis,
                      options: _jenisOptions.map((o) => (o, o, null)).toList(),
                    );
                    if (picked != null) setState(() => _selectedJenis = picked);
                  },
                ),
                const SizedBox(height: 10),
                AppleSelectTile(
                  label: 'TINGKAT KEGIATAN',
                  value: _selectedTingkat,
                  icon: Icons.public_rounded,
                  onTap: () async {
                    final picked = await showApplePickerSheet<String>(
                      context: context,
                      title: 'Pilih Tingkat Kegiatan',
                      selected: _selectedTingkat,
                      options: _tingkatOptions
                          .map((o) => (o, o, null))
                          .toList(),
                    );
                    if (picked != null) {
                      setState(() => _selectedTingkat = picked);
                    }
                  },
                ),
                const SizedBox(height: 20),
                AppleButton(
                  label: 'Bagikan Sertifikat',
                  style: AppleButtonStyle.filled,
                  capsule: true,
                  isLoading: _isSubmitting,
                  onPressed: _submitPost,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navy, AppColors.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.gold,
            size: 28,
          ),
          SizedBox(height: 4),
          Text(
            'Sertifikat',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _igOptionTextRow({
    required IconData icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(icon, size: 20, color: AppColors.navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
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
