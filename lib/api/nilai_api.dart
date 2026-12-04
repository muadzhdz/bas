import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/nilai_model.dart';

class NilaiApi {
  static const String baseUrl =
      'https://6adab9277512f497b30020ef.mockapi.io/nilai';

  final http.Client _client;

  NilaiApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<NilaiModel>> fetchNilaiByNpm(String npm) async {
    final cleanNpm = npm.trim();
    final url = cleanNpm.isNotEmpty ? '$baseUrl?npm=$cleanNpm' : baseUrl;

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List) {
          final parsed = data
              .whereType<Map<String, dynamic>>()
              .map(NilaiModel.fromJson)
              .toList();
          if (cleanNpm.isEmpty) return parsed;
          return parsed.where((item) => item.npm.trim() == cleanNpm).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<KhsSummary> fetchKhsSummary(String npm) async {
    final list = await fetchNilaiByNpm(npm);
    return KhsSummary(list);
  }
}
