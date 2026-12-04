import 'package:flutter/material.dart';

class KrsModel {
  final String id;
  final String npm;
  final String kdMatkul;
  final String kdKelas;
  final String thnAkademik;
  final String semester;
  final String thnAkademikNow;
  final String semesterNow;
  final int status;

  KrsModel({
    required this.id,
    required this.npm,
    required this.kdMatkul,
    required this.kdKelas,
    required this.thnAkademik,
    required this.semester,
    required this.thnAkademikNow,
    required this.semesterNow,
    required this.status,
  });

  bool get isApproved => status == 1;
  bool get isPending => status == 0;
  bool get isRejected => status == 2;

  String get statusLabel {
    switch (status) {
      case 1:
        return 'Disetujui Dosen Wali';
      case 0:
        return 'Menunggu Persetujuan';
      case 2:
        return 'Ditolak Dosen Wali';
      default:
        return 'Status Tidak Diketahui';
    }
  }

  Color get statusColor {
    switch (status) {
      case 1:
        return const Color(0xFF16A34A);
      case 0:
        return const Color(0xFFD97706);
      case 2:
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF64748B);
    }
  }

  Color get statusBgColor {
    switch (status) {
      case 1:
        return const Color(0xFFDCFCE7);
      case 0:
        return const Color(0xFFFEF3C7);
      case 2:
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color get statusBorderColor {
    switch (status) {
      case 1:
        return const Color(0xFF86EFAC);
      case 0:
        return const Color(0xFFFDE68A);
      case 2:
        return const Color(0xFFFCA5A5);
      default:
        return const Color(0xFFCBD5E1);
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 1:
        return Icons.verified_rounded;
      case 0:
        return Icons.hourglass_top_rounded;
      case 2:
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  // Data nama/SKS/jadwal/dosen tidak tersedia dari kontrak_mk API.
  // Tampilkan nilai apa adanya dari API; hindari hardcoded mapping.
  String get namaMatkul => kdMatkul;

  int? get sks => null;

  String get jadwal => '-';

  String get dosen => '-';

  factory KrsModel.fromJson(Map<String, dynamic> json) {
    return KrsModel(
      id: json['id']?.toString() ?? '',
      npm: json['npm']?.toString() ?? '',
      kdMatkul: json['kd_matkul']?.toString() ?? '',
      kdKelas: json['kd_kelas']?.toString() ?? 'A',
      thnAkademik: json['thn_akademik']?.toString() ?? '2023/2024',
      semester: json['semester']?.toString() ?? '1',
      thnAkademikNow: json['thn_akademik_now']?.toString() ?? '2023/2024',
      semesterNow: json['semester_now']?.toString() ?? 'ganjil',
      status: json['status'] is int
          ? json['status']
          : int.tryParse(json['status']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'npm': npm,
      'kd_matkul': kdMatkul,
      'kd_kelas': kdKelas,
      'thn_akademik': thnAkademik,
      'semester': semester,
      'thn_akademik_now': thnAkademikNow,
      'semester_now': semesterNow,
      'status': status,
    };
  }
}
