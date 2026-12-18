import 'package:flutter/material.dart';

import '../api/news_api.dart';
import '../models/news_model.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_components.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const Color _paperDesk = AppColors.canvas;
  static const Color _newsprint = AppColors.white;
  static const Color _paperSurface = AppColors.offWhite;
  static const Color _paperBorder = AppColors.border;
  static const Color _inkBlack = AppColors.navyDark;
  static const Color _inkSubtle = AppColors.muted;

  final NewsApi _newsApi = NewsApi();
  late Future<List<NewsModel>> _newsFuture;
  String _selectedSource = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  void _loadNews() {
    setState(() {
      _newsFuture = _fetchSortedNews();
    });
  }

  Future<List<NewsModel>> _fetchSortedNews() async {
    final list = await _newsApi.fetchNews();
    final sorted = List<NewsModel>.from(list)
      ..sort((a, b) => b.tanggalPosting.compareTo(a.tanggalPosting));
    return sorted;
  }

  Future<void> _handleRefresh() async {
    _loadNews();
    await _newsFuture;
  }

  void _showArticleReader(BuildContext context, NewsModel item) {
    final isi = item.isi.trim();
    final chars = isi.characters;
    final firstChar = chars.isNotEmpty ? chars.first.toUpperCase() : '';
    final restText = chars.length > 1 ? chars.skip(1).toString() : '';
    double fontSize = 15;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.84,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: _newsprint,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.navy, width: 3)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _paperBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Mini Masthead Artikel + Kontrol Ukuran Teks
                  Row(
                    children: [
                      const Text(
                        'WARTA BOASH',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: AppColors.navy,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          if (fontSize > 13) {
                            setModalState(() => fontSize -= 1);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _paperSurface,
                            border: Border.all(color: _paperBorder),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'A-',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () {
                          if (fontSize < 20) {
                            setModalState(() => fontSize += 1);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _paperSurface,
                            border: Border.all(color: _paperBorder),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'A+',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(height: 1.8, color: AppColors.navy),
                  const SizedBox(height: 1.5),
                  Container(height: 0.6, color: AppColors.navy),
                  const SizedBox(height: 18),

                  // Judul Artikel Serif Besar
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _inkBlack,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.edit_note_rounded,
                        size: 15,
                        color: AppColors.navy,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Oleh ${item.sumber.isNotEmpty ? item.sumber : 'Redaksi Kampus'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _inkSubtle,
                          ),
                        ),
                      ),
                      if (item.tanggalPosting.isNotEmpty)
                        Text(
                          item.tanggalPosting,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'serif',
                            color: AppColors.navy,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: _paperBorder, height: 1),
                  const SizedBox(height: 18),

                  // Isi Berita dengan Drop Cap Klasik
                  if (firstChar.isNotEmpty)
                    RichText(
                      textAlign: TextAlign.justify,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: firstChar,
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: fontSize + 19,
                              fontWeight: FontWeight.w900,
                              color: AppColors.navy,
                              height: 1.0,
                            ),
                          ),
                          TextSpan(
                            text: restText,
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: fontSize,
                              height: 1.75,
                              color: _inkBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Text(
                      '◆  ◆  ◆',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 4,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AppleButton(
                    label: 'Kembali ke Halaman Koran',
                    style: AppleButtonStyle.filled,
                    capsule: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paperDesk,
      appBar: const AppleGlassAppBar(title: 'Berita', showBack: false),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: _handleRefresh,
        child: FutureBuilder<List<NewsModel>>(
          future: _newsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.navy),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 60),
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal memuat surat kabar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Periksa koneksi internet Anda dan coba lagi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedButton(
                      onPressed: _loadNews,
                      child: const Text('Coba Lagi'),
                    ),
                  ),
                ],
              );
            }

            final allItems = snapshot.data ?? [];
            if (allItems.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 60),
                  const Icon(
                    Icons.newspaper_outlined,
                    size: 48,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum ada edisi berita terbaru',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton(
                      onPressed: _loadNews,
                      child: const Text('Refresh'),
                    ),
                  ),
                ],
              );
            }

            final sources = <String>{
              'Semua',
              ...allItems
                  .map((e) => e.sumber.trim())
                  .where((s) => s.isNotEmpty),
            }.toList();

            final activeSource = sources.contains(_selectedSource)
                ? _selectedSource
                : 'Semua';
            final items = activeSource == 'Semua'
                ? allItems
                : allItems
                      .where((e) => e.sumber.trim() == activeSource)
                      .toList();

            final leadStory = items.first;
            final secondaryStories = items.length > 1
                ? items.sublist(1)
                : <NewsModel>[];

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              children: [
                if (sources.length > 2) ...[
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: sources.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final src = sources[index];
                        final selected = src == activeSource;
                        return ApplePressable(
                          onTap: () => setState(() => _selectedSource = src),
                          child: AnimatedContainer(
                            duration: AppMotion.fast,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.navy : _newsprint,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: selected ? AppColors.navy : _paperBorder,
                              ),
                            ),
                            child: Text(
                              src,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected
                                    ? AppColors.white
                                    : AppColors.navy,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                // Lembar Kertas Surat Kabar Utama (Modern White Broadsheet)
                Container(
                  decoration: BoxDecoration(
                    color: _newsprint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _paperBorder),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMasthead(
                        latestDate: leadStory.tanggalPosting,
                        articleCount: items.length,
                      ),
                      const SizedBox(height: 16),
                      _buildLeadStory(leadStory),
                      if (secondaryStories.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _buildSectionHeader('KABAR KAMPUS LAINNYA'),
                        const SizedBox(height: 14),
                        _buildNewspaperColumns(secondaryStories),
                      ],
                      const SizedBox(height: 18),
                      Container(height: 1.5, color: AppColors.navy),
                      const SizedBox(height: 6),
                      const Center(
                        child: Text(
                          'WARTA BOASH • SURAT KABAR DIGITAL AKADEMIK',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: _inkSubtle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMasthead({
    required String latestDate,
    required int articleCount,
  }) {
    return Column(
      children: [
        Container(height: 3, color: AppColors.navy),
        const SizedBox(height: 2),
        Container(height: 0.8, color: AppColors.navy),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'EDISI KAMPUS',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: _inkSubtle,
              ),
            ),
            Text(
              '$articleCount BERITA TERBIT',
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'WARTA BOASH',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.2,
            color: AppColors.navy,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'SURAT KABAR AKADEMIK & PORTAL BERITA UNIVERSITAS',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: _inkSubtle,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
          decoration: const BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: AppColors.navy, width: 1.0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                latestDate.isNotEmpty ? 'Terbit: $latestDate' : 'Edisi Terbaru',
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: _inkBlack,
                ),
              ),
              const Text(
                'BOGOR • JAWA BARAT',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeadStory(NewsModel item) {
    final isi = item.isi.trim();
    final chars = isi.characters;
    final firstChar = chars.isNotEmpty ? chars.first.toUpperCase() : '';
    final restText = chars.length > 1 ? chars.skip(1).toString() : '';

    return InkWell(
      onTap: () => _showArticleReader(context, item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'HEADLINE',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  (item.sumber.isNotEmpty ? item.sumber : 'HUMAS KAMPUS')
                      .toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.judul,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: _inkBlack,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Oleh ${item.sumber.isNotEmpty ? item.sumber : 'Redaksi'}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: _inkSubtle,
                ),
              ),
              if (item.tanggalPosting.isNotEmpty) ...[
                const Text('  •  ', style: TextStyle(color: _inkSubtle)),
                Text(
                  item.tanggalPosting,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: _paperSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _paperBorder),
            ),
            child: RichText(
              textAlign: TextAlign.justify,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                children: [
                  if (firstChar.isNotEmpty)
                    TextSpan(
                      text: firstChar,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                        height: 1.0,
                      ),
                    ),
                  TextSpan(
                    text: restText,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 13.5,
                      height: 1.6,
                      color: _inkBlack,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Baca Berita Utama →',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Expanded(child: Container(height: 1.2, color: AppColors.navy)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: AppColors.navy,
            ),
          ),
        ),
        Expanded(child: Container(height: 1.2, color: AppColors.navy)),
      ],
    );
  }

  Widget _buildNewspaperColumns(List<NewsModel> stories) {
    final List<Widget> rows = [];

    for (int i = 0; i < stories.length; i += 2) {
      final left = stories[i];
      final right = (i + 1 < stories.length) ? stories[i + 1] : null;

      if (i > 0) {
        rows.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: _paperBorder, height: 1),
          ),
        );
      }

      if (right == null) {
        rows.add(_buildColumnStory(left, isFullWidth: true));
      } else {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildColumnStory(left)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: VerticalDivider(
                    color: _paperBorder,
                    thickness: 1,
                    width: 1,
                  ),
                ),
                Expanded(child: _buildColumnStory(right)),
              ],
            ),
          ),
        );
      }
    }

    return Column(children: rows);
  }

  Widget _buildColumnStory(NewsModel item, {bool isFullWidth = false}) {
    return InkWell(
      onTap: () => _showArticleReader(context, item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (item.sumber.isNotEmpty ? item.sumber : 'WARTA KAMPUS')
                .toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.judul,
            maxLines: isFullWidth ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: _inkBlack,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          if (item.tanggalPosting.isNotEmpty)
            Text(
              item.tanggalPosting,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          const SizedBox(height: 6),
          Text(
            item.isi,
            maxLines: isFullWidth ? 3 : 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 12,
              height: 1.5,
              color: _inkSubtle,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Baca →',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}
