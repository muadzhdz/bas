import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/krs_model.dart';

class KrsApi {
  static const String baseUrl = ApiConfig.kontrakMkEndpoint;

  final http.Client _client;

  KrsApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<KrsModel>> fetchKrsByNpm(
    String npm, {
    String? thnAkademik,
    String? semesterNow,
  }) async {
    final cleanNpm = npm.trim();
    final query = <String, String>{};
    if (cleanNpm.isNotEmpty) query['npm'] = cleanNpm;
    if (thnAkademik != null && thnAkademik.trim().isNotEmpty) {
      query['thn_akademik'] = thnAkademik.trim();
    }
    if (semesterNow != null && semesterNow.trim().isNotEmpty) {
      query['semester_now'] = semesterNow.trim().toLowerCase();
    }

    final uri = Uri.parse(baseUrl)
        .replace(queryParameters: query.isEmpty ? null : query);

    try {
      final response = await _client.get(uri).timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(KrsModel.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<KrsModel?> submitKrs({
    required String npm,
    required String kdMatkul,
    required String kdKelas,
    required String thnAkademik,
    required String semester,
    required String semesterNow,
  }) async {
    try {
      final payload = {
        'npm': npm.trim(),
        'kd_matkul': kdMatkul.trim(),
        'kd_kelas': kdKelas.trim(),
        'thn_akademik': thnAkademik.trim(),
        'semester': semester.trim(),
        'thn_akademik_now': thnAkademik.trim(),
        'semester_now': semesterNow.trim(),
        'status': 0,
      };

      final response = await _client
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return KrsModel.fromJson(decoded);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteKrs(String id) async {
    final cleanId = id.trim();
    if (cleanId.isEmpty) return false;
    try {
      final response = await _client
          .delete(Uri.parse('$baseUrl/$cleanId'))
          .timeout(ApiConfig.defaultTimeout);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
