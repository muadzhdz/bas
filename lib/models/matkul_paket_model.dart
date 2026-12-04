class MatkulPaketModel {
  final String id;
  final String npm;
  final String kdMatkul;
  final String kdKelas;
  final String thnAkademik;
  final String semester;
  final String thnAkademikNow;
  final String semesterNow;

  const MatkulPaketModel({
    required this.id,
    required this.npm,
    required this.kdMatkul,
    required this.kdKelas,
    required this.thnAkademik,
    required this.semester,
    required this.thnAkademikNow,
    required this.semesterNow,
  });

  factory MatkulPaketModel.fromJson(Map<String, dynamic> json) {
    return MatkulPaketModel(
      id: json['id']?.toString() ?? '',
      npm: json['npm']?.toString().trim() ?? '',
      kdMatkul: json['kd_matkul']?.toString().trim() ?? '',
      kdKelas: json['kd_kelas']?.toString().trim() ?? 'A',
      thnAkademik: json['thn_akademik']?.toString().trim() ?? '',
      semester: json['semester']?.toString().trim() ?? '',
      thnAkademikNow: json['thn_akademik_now']?.toString().trim() ?? '',
      semesterNow: json['semester_now']?.toString().trim().toLowerCase() ?? '',
    );
  }
}
