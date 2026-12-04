class InfoModel {
  final String id;
  final int kodeProdi;
  final String judul;
  final String isi;
  final String? tanggalPosting;
  final String sumber;

  const InfoModel({
    required this.id,
    required this.kodeProdi,
    required this.judul,
    required this.isi,
    this.tanggalPosting,
    required this.sumber,
  });

  static bool _isInvalidValue(String value, String fieldKey) {
    final lower = value.toLowerCase();
    return value.isEmpty ||
        lower == 'null' ||
        lower == fieldKey ||
        value.contains('NaN');
  }

  factory InfoModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id_informasi'] ?? '').toString().trim();
    final rawJudul = (json['judul_informasi'] ?? '').toString().trim();
    final rawIsi = (json['isi_informasi'] ?? '').toString().trim();
    final rawSumber = (json['informasi_dari'] ?? '').toString().trim();
    final rawTanggal = json['tgl_posting_informasi']?.toString().trim();

    final sanitizedJudul = _isInvalidValue(rawJudul, 'judul_informasi')
        ? 'Informasi Program Studi'
        : rawJudul;
    final sanitizedIsi = _isInvalidValue(rawIsi, 'isi_informasi')
        ? '-'
        : rawIsi;
    final sanitizedSumber = _isInvalidValue(rawSumber, 'informasi_dari')
        ? 'Program Studi'
        : rawSumber;
    final sanitizedTanggal =
        rawTanggal == null ||
            _isInvalidValue(rawTanggal, 'tgl_posting_informasi')
        ? null
        : rawTanggal;

    return InfoModel(
      id: id,
      kodeProdi: int.tryParse((json['kd_progstudi'] ?? '0').toString()) ?? 0,
      judul: sanitizedJudul,
      isi: sanitizedIsi,
      tanggalPosting: sanitizedTanggal,
      sumber: sanitizedSumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_informasi': id,
      'kd_progstudi': kodeProdi,
      'judul_informasi': judul,
      'isi_informasi': isi,
      'tgl_posting_informasi': tanggalPosting,
      'informasi_dari': sumber,
    };
  }
}
