import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/matkul_paket_model.dart';

class MatkulPaketApi {
  static const String baseUrl =
      'https://6adab9277512f497b30020ef.mockapi.io/matkul_paket';

  final http.Client _client;

  MatkulPaketApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<MatkulPaketModel>> fetchMatkulPaket({
    String? thnAkademik,
    String? semesterNow,
  }) async {
    final query = <String, String>{};
    if (thnAkademik != null && thnAkademik.trim().isNotEmpty) {
      query['thn_akademik'] = thnAkademik.trim();
    }
    if (semesterNow != null && semesterNow.trim().isNotEmpty) {
      query['semester_now'] = semesterNow.trim().toLowerCase();
    }

    final uri = Uri.parse(baseUrl)
        .replace(queryParameters: query.isEmpty ? null : query);

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(MatkulPaketModel.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
