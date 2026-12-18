class FinanceModel {
  final int id;
  final String npm;
  final String tahunAkademik;
  final String semester;
  final String tanggalBayar;
  final int nominal;
  final String keterangan;
  final String? regId;
  final String userEntry;
  final String tanggalEntry;
  final bool isDeleted;

  const FinanceModel({
    required this.id,
    required this.npm,
    required this.tahunAkademik,
    required this.semester,
    required this.tanggalBayar,
    required this.nominal,
    required this.keterangan,
    this.regId,
    this.userEntry = '',
    this.tanggalEntry = '',
    this.isDeleted = false,
  });

  factory FinanceModel.fromJson(Map<String, dynamic> json) {
    final rawNominal = (json['npayment'] ?? '0').toString().trim();
    final parsedDouble = double.tryParse(rawNominal.replaceAll(',', ''));
    final parsedNominal = parsedDouble != null
        ? parsedDouble.round()
        : int.tryParse(rawNominal.replaceAll(RegExp(r'[^0-9-]'), '')) ?? 0;
    final rawRegId = json['reg_id']?.toString().trim();
    final cleanRegId =
        rawRegId == null || rawRegId.isEmpty || rawRegId.toLowerCase() == 'null'
        ? null
        : rawRegId;

    return FinanceModel(
      id: int.tryParse((json['nid'] ?? '0').toString()) ?? 0,
      npm: (json['npm'] ?? '').toString().trim(),
      tahunAkademik: (json['thn_akademik'] ?? '').toString().trim(),
      semester: (json['semester'] ?? '').toString().trim(),
      tanggalBayar: (json['dpayment'] ?? '').toString().trim(),
      nominal: parsedNominal,
      keterangan: (json['cketerangan'] ?? '').toString().trim(),
      regId: cleanRegId,
      userEntry: (json['cuser_entry'] ?? '').toString().trim(),
      tanggalEntry: (json['dentry'] ?? '').toString().trim(),
      isDeleted: (json['bdeleted'] ?? '0').toString().trim() == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nid': id,
      'npm': npm,
      'thn_akademik': tahunAkademik,
      'semester': semester,
      'dpayment': tanggalBayar,
      'npayment': nominal.toString(),
      'cketerangan': keterangan,
      'reg_id': regId,
      'cuser_entry': userEntry,
      'dentry': tanggalEntry,
      'bdeleted': isDeleted ? '1' : '0',
    };
  }

  String get normalizedSemester => semester.toLowerCase().trim();

  String get semesterLabel {
    switch (normalizedSemester) {
      case 'ganjil':
        return 'Ganjil';
      case 'genap':
        return 'Genap';
      default:
        return semester.isEmpty ? '-' : semester;
    }
  }

  String get nomorKwitansi => 'KW-${id > 0 ? id : '0000'}';

  String get formattedNominal {
    final isNegative = nominal < 0;
    final str = nominal.abs().toString();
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

  String get terbilang => '${toTerbilang(nominal)} Rupiah';

  static String toTerbilang(int angka) {
    if (angka == 0) return 'Nol';
    if (angka < 0) return 'Minus ${toTerbilang(-angka)}';
    return _terbilangRec(angka).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _terbilangRec(int n) {
    const satuan = [
      '',
      'Satu',
      'Dua',
      'Tiga',
      'Empat',
      'Lima',
      'Enam',
      'Tujuh',
      'Delapan',
      'Sembilan',
      'Sepuluh',
      'Sebelas',
    ];

    if (n < 12) return satuan[n];
    if (n < 20) return '${_terbilangRec(n - 10)} Belas';
    if (n < 100) {
      final puluh = '${_terbilangRec(n ~/ 10)} Puluh';
      final sisa = n % 10;
      return sisa > 0 ? '$puluh ${_terbilangRec(sisa)}' : puluh;
    }
    if (n < 200) {
      final sisa = n - 100;
      return sisa > 0 ? 'Seratus ${_terbilangRec(sisa)}' : 'Seratus';
    }
    if (n < 1000) {
      final ratus = '${_terbilangRec(n ~/ 100)} Ratus';
      final sisa = n % 100;
      return sisa > 0 ? '$ratus ${_terbilangRec(sisa)}' : ratus;
    }
    if (n < 2000) {
      final sisa = n - 1000;
      return sisa > 0 ? 'Seribu ${_terbilangRec(sisa)}' : 'Seribu';
    }
    if (n < 1000000) {
      final ribu = '${_terbilangRec(n ~/ 1000)} Ribu';
      final sisa = n % 1000;
      return sisa > 0 ? '$ribu ${_terbilangRec(sisa)}' : ribu;
    }
    if (n < 1000000000) {
      final juta = '${_terbilangRec(n ~/ 1000000)} Juta';
      final sisa = n % 1000000;
      return sisa > 0 ? '$juta ${_terbilangRec(sisa)}' : juta;
    }
    final miliar = '${_terbilangRec(n ~/ 1000000000)} Miliar';
    final sisa = n % 1000000000;
    return sisa > 0 ? '$miliar ${_terbilangRec(sisa)}' : miliar;
  }
}
