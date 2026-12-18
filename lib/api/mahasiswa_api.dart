import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/mahasiswa_model.dart';

class MahasiswaApi {
  static const String baseUrl = ApiConfig.mahasiswaEndpoint;

  final http.Client _client;

  MahasiswaApi({http.Client? client}) : _client = client ?? http.Client();

  Future<MahasiswaModel?> fetchMahasiswaByNpm(String npm) async {
    final cleanNpm = npm.trim();
    final url = cleanNpm.isNotEmpty ? '$baseUrl?npm=$cleanNpm' : baseUrl;

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          final parsed = data
              .whereType<Map<String, dynamic>>()
              .map(MahasiswaModel.fromJson)
              .toList();
          if (parsed.isEmpty) return null;
          if (cleanNpm.isEmpty) return parsed.first;
          for (final item in parsed) {
            if (item.npm.trim() == cleanNpm) return item;
          }
          return null;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
