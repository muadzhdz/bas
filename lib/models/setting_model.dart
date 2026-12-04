class SettingModel {
  final String id;
  final String thnAkademik;
  final String semester;
  final int status;

  const SettingModel({
    required this.id,
    required this.thnAkademik,
    required this.semester,
    required this.status,
  });

  bool get isActive => status == 1;

  bool get isGenap => semester.toLowerCase().trim() == 'genap';

  String get semesterNow => isGenap ? 'genap' : 'ganjil';

  /// Angka semester untuk filter endpoint yang memakai field `semester` numerik.
  /// Genap = 2,4,6,8; Ganjil = 1,3,5,7. Jika setting tidak spesifik, default genap=4.
  String get semesterAngkaDefault => isGenap ? '4' : '3';

  factory SettingModel.fromJson(Map<String, dynamic> json) {
    return SettingModel(
      id: json['id']?.toString() ?? '',
      thnAkademik: json['thn_akademik']?.toString().trim() ?? '',
      semester: json['semester']?.toString().trim().toLowerCase() ?? 'genap',
      status: json['status'] is int
          ? json['status'] as int
          : int.tryParse(json['status']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'thn_akademik': thnAkademik,
      'semester': semester,
      'status': status,
    };
  }
}
