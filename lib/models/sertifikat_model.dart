import 'dart:convert';
import 'dart:typed_data';

class SertifikatModel {
  final String id;
  final String npm;
  final String nama;
  final String jenis;
  final String kategori;
  final String penyelenggara;
  final String tingkat;
  final String nomor;
  final String file;
  final int tanggalSertifikat;
  final int tanggalUpload;
  final String statusVerifikasi;
  final String catatanVerifikasi;
  final String diverifikasiOleh;
  final int? tanggalVerifikasi;

  const SertifikatModel({
    required this.id,
    required this.npm,
    required this.nama,
    required this.jenis,
    required this.kategori,
    required this.penyelenggara,
    required this.tingkat,
    required this.nomor,
    required this.file,
    required this.tanggalSertifikat,
    required this.tanggalUpload,
    required this.statusVerifikasi,
    required this.catatanVerifikasi,
    required this.diverifikasiOleh,
    this.tanggalVerifikasi,
  });

  factory SertifikatModel.fromJson(Map<String, dynamic> json) {
    return SertifikatModel(
      id: (json['id_sertifikat'] ?? '').toString().trim(),
      npm: (json['npm'] ?? '').toString().trim(),
      nama: (json['nama_sertifikat'] ?? '').toString().trim(),
      jenis: (json['jenis_sertifikat'] ?? '').toString().trim(),
      kategori: (json['kategori_sertifikat'] ?? '').toString().trim(),
      penyelenggara: (json['penyelenggara'] ?? '').toString().trim(),
      tingkat: (json['tingkat_kegiatan'] ?? '').toString().trim(),
      nomor: (json['nomor_sertifikat'] ?? '').toString().trim(),
      file: (json['file_sertifikat'] ?? '').toString().trim(),
      tanggalSertifikat:
          int.tryParse((json['tanggal_sertifikat'] ?? '0').toString()) ?? 0,
      tanggalUpload:
          int.tryParse((json['tanggal_upload'] ?? '0').toString()) ?? 0,
      statusVerifikasi: (json['status_verifikasi'] ?? '').toString().trim(),
      catatanVerifikasi: (json['catatan_verifikasi'] ?? '').toString().trim(),
      diverifikasiOleh: (json['diverifikasi_oleh'] ?? '').toString().trim(),
      tanggalVerifikasi: json['tanggal_verifikasi'] != null
          ? int.tryParse(json['tanggal_verifikasi'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sertifikat': id,
      'npm': npm,
      'nama_sertifikat': nama,
      'jenis_sertifikat': jenis,
      'kategori_sertifikat': kategori,
      'penyelenggara': penyelenggara,
      'tingkat_kegiatan': tingkat,
      'nomor_sertifikat': nomor,
      'file_sertifikat': file,
      'tanggal_sertifikat': tanggalSertifikat,
      'tanggal_upload': tanggalUpload,
      'status_verifikasi': statusVerifikasi,
      'catatan_verifikasi': catatanVerifikasi,
      'diverifikasi_oleh': diverifikasiOleh,
      'tanggal_verifikasi': tanggalVerifikasi,
    };
  }

  bool get isVerified {
    final lower = statusVerifikasi.toLowerCase().trim();
    return lower == '1' ||
        lower.contains('terverifikasi') ||
        lower.contains('verified') ||
        lower.contains('disetujui');
  }

  bool get isRejected {
    final lower = statusVerifikasi.toLowerCase().trim();
    return lower.contains('ditolak') || lower.contains('rejected');
  }

  bool get isPending {
    if (isVerified || isRejected) return false;
    final lower = statusVerifikasi.toLowerCase().trim();
    return lower == '0' ||
        lower.contains('menunggu') ||
        lower.contains('pending') ||
        lower.isEmpty ||
        lower.startsWith('status_verifikasi');
  }

  String get statusLabel {
    if (isVerified) return 'Terverifikasi';
    if (isRejected) return 'Ditolak';
    if (isPending) return 'Menunggu Verifikasi';
    return statusVerifikasi;
  }

  Uint8List? get decodedBase64Image {
    final raw = file.trim();
    if (!raw.startsWith('data:image/')) return null;
    final commaIdx = raw.indexOf(',');
    if (commaIdx < 0 || commaIdx + 1 >= raw.length) return null;
    try {
      return base64Decode(raw.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  bool get isNetworkImageUrl {
    final raw = file.trim();
    if (!(raw.startsWith('http://') || raw.startsWith('https://'))) {
      return false;
    }
    final lower = raw.toLowerCase();
    if (lower.contains('localhost') || lower.contains('127.0.0.1')) {
      return false;
    }
    if (lower.contains('drive.google.com/file/')) {
      return false;
    }
    return true;
  }

  String get formattedDate {
    if (tanggalSertifikat <= 0) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(tanggalSertifikat * 1000);
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String get formattedUploadDate {
    if (tanggalUpload <= 0) return formattedDate;
    final date = DateTime.fromMillisecondsSinceEpoch(tanggalUpload * 1000);
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
