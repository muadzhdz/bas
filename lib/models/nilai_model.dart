class NilaiModel {
  final int id;
  final String kdMatkul;
  final String npm;
  final double uas;
  final double uts;
  final double quis;
  final double tugas;
  final double hadir;
  final double naUas;
  final double naUts;
  final double naQuis;
  final double naTugas;
  final double naHadir;
  final String hm;
  final double na;
  final double am;
  final double mutu;
  final String nip;
  final String thnAkademik;
  final String semester;
  final String dentry;

  NilaiModel({
    required this.id,
    required this.kdMatkul,
    required this.npm,
    required this.uas,
    required this.uts,
    required this.quis,
    required this.tugas,
    required this.hadir,
    required this.naUas,
    required this.naUts,
    required this.naQuis,
    required this.naTugas,
    required this.naHadir,
    required this.hm,
    required this.na,
    required this.am,
    required this.mutu,
    required this.nip,
    required this.thnAkademik,
    required this.semester,
    required this.dentry,
  });

  int get sks {
    if (am > 0) {
      return (mutu / am).round();
    }
    return 3;
  }

  // Nama matkul tidak tersedia dari API nilai; tampilkan kode apa adanya.
  String get namaMatkul => kdMatkul;

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  factory NilaiModel.fromJson(Map<String, dynamic> json) {
    return NilaiModel(
      id: _parseInt(json['id']),
      kdMatkul: json['kd_matkul']?.toString() ?? '',
      npm: json['npm']?.toString() ?? '',
      uas: _parseDouble(json['uas']),
      uts: _parseDouble(json['uts']),
      quis: _parseDouble(json['quis']),
      tugas: _parseDouble(json['tugas']),
      hadir: _parseDouble(json['hadir']),
      naUas: _parseDouble(json['na_uas']),
      naUts: _parseDouble(json['na_uts']),
      naQuis: _parseDouble(json['na_quis']),
      naTugas: _parseDouble(json['na_tugas']),
      naHadir: _parseDouble(json['na_hadir']),
      hm: json['hm']?.toString().trim() ?? '-',
      na: _parseDouble(json['na']),
      am: _parseDouble(json['am']),
      mutu: _parseDouble(json['mutu']),
      nip: json['nip']?.toString() ?? '',
      thnAkademik: json['thn_akademik']?.toString() ?? '',
      semester: json['semester']?.toString() ?? '',
      dentry: json['dentry']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kd_matkul': kdMatkul,
      'npm': npm,
      'uas': uas.toString(),
      'uts': uts.toString(),
      'quis': quis.toString(),
      'tugas': tugas.toString(),
      'hadir': hadir.toString(),
      'na_uas': naUas.toString(),
      'na_uts': naUts.toString(),
      'na_quis': naQuis.toString(),
      'na_tugas': naTugas.toString(),
      'na_hadir': naHadir.toString(),
      'hm': hm,
      'na': na.toString(),
      'am': am.toString(),
      'mutu': mutu.toString(),
      'nip': nip,
      'thn_akademik': thnAkademik,
      'semester': semester,
      'dentry': dentry,
    };
  }
}

class SemesterPerformance {
  final String semester;
  final String tahunAkademik;
  final int jumlahMatkul;
  final int sksSemester;
  final double mutuSemester;
  final double ips;
  final int sksKumulatif;
  final double mutuKumulatif;
  final double ipkKumulatif;

  const SemesterPerformance({
    required this.semester,
    required this.tahunAkademik,
    required this.jumlahMatkul,
    required this.sksSemester,
    required this.mutuSemester,
    required this.ips,
    required this.sksKumulatif,
    required this.mutuKumulatif,
    required this.ipkKumulatif,
  });

  String get ipsFormatted => ips.toStringAsFixed(2);
  String get ipkFormatted => ipkKumulatif.toStringAsFixed(2);

  String get predikatIpk {
    if (sksKumulatif == 0) return '-';
    if (ipkKumulatif >= 3.50) return 'Sangat Memuaskan';
    if (ipkKumulatif >= 3.00) return 'Memuaskan';
    if (ipkKumulatif >= 2.50) return 'Cukup';
    return 'Perlu Pembinaan';
  }
}

class KhsSummary {
  final List<NilaiModel> daftarNilai;

  KhsSummary(this.daftarNilai);

  int get totalSks => daftarNilai.fold(0, (sum, item) => sum + item.sks);

  double get totalMutu => daftarNilai.fold(0.0, (sum, item) => sum + item.mutu);

  double get ips {
    if (totalSks == 0) return 0.0;
    return totalMutu / totalSks;
  }

  double get ipk => ips;

  String get ipsFormatted => ips.toStringAsFixed(2);

  String get ipkFormatted => ipk.toStringAsFixed(2);

  String get predikat {
    if (daftarNilai.isEmpty || totalSks == 0) return '-';
    final v = ips;
    if (v >= 3.50) return 'Sangat Memuaskan';
    if (v >= 3.00) return 'Memuaskan';
    if (v >= 2.50) return 'Cukup';
    return '-';
  }

  String get thnAkademik =>
      daftarNilai.isNotEmpty ? daftarNilai.first.thnAkademik : '-';

  String get semester =>
      daftarNilai.isNotEmpty ? daftarNilai.first.semester : '-';

  static int _compareSemester(String a, String b) {
    final ia = int.tryParse(a.trim());
    final ib = int.tryParse(b.trim());
    if (ia != null && ib != null) return ia.compareTo(ib);
    return a.trim().compareTo(b.trim());
  }

  List<String> get availableSemesters {
    final semesters = daftarNilai
        .map((e) => e.semester.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    semesters.sort(_compareSemester);
    return semesters;
  }

  KhsSummary filterBySemester(String targetSemester) {
    if (targetSemester.isEmpty || targetSemester == 'Semua') {
      return this;
    }
    final filtered = daftarNilai
        .where((n) => n.semester.trim() == targetSemester.trim())
        .toList();
    return KhsSummary(filtered);
  }

  KhsSummary cumulativeUpToSemester(String targetSemester) {
    if (targetSemester.isEmpty || targetSemester == 'Semua') {
      return this;
    }
    final filtered = daftarNilai
        .where((n) => _compareSemester(n.semester, targetSemester) <= 0)
        .toList();
    return KhsSummary(filtered);
  }

  List<SemesterPerformance> get semesterPerformances {
    final semesters = availableSemesters;
    final result = <SemesterPerformance>[];
    int cumSks = 0;
    double cumMutu = 0.0;

    for (final sem in semesters) {
      final semSummary = filterBySemester(sem);
      cumSks += semSummary.totalSks;
      cumMutu += semSummary.totalMutu;
      final ipkKumulatif = cumSks > 0 ? cumMutu / cumSks : 0.0;

      result.add(
        SemesterPerformance(
          semester: sem,
          tahunAkademik: semSummary.thnAkademik,
          jumlahMatkul: semSummary.daftarNilai.length,
          sksSemester: semSummary.totalSks,
          mutuSemester: semSummary.totalMutu,
          ips: semSummary.ips,
          sksKumulatif: cumSks,
          mutuKumulatif: cumMutu,
          ipkKumulatif: ipkKumulatif,
        ),
      );
    }

    return result;
  }
}
