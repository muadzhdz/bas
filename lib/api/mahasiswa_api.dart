import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/mahasiswa_model.dart';

class MahasiswaApi {
  static const String baseUrl =
      'https://6aed363dfc3b911e6fd60ab2.mockapi.io/mahasiswa';

  final http.Client _client;

  MahasiswaApi({http.Client? client}) : _client = client ?? http.Client();

  Future<MahasiswaModel?> fetchMahasiswaByNpm(String npm) async {
    final cleanNpm = npm.trim();
    final url = cleanNpm.isNotEmpty ? '$baseUrl?npm=$cleanNpm' : baseUrl;

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return MahasiswaModel.fromJson(data.first as Map<String, dynamic>);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
