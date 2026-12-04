import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/bimbingan_model.dart';

class BimbinganApi {
  static const String baseUrl =
      'https://6adab9277512f497b30020ef.mockapi.io/bimbingan_data';

  final http.Client _client;

  BimbinganApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<BimbinganModel>> fetchBimbinganListByNpm(String npm) async {
    final cleanNpm = npm.trim();
    final url = cleanNpm.isNotEmpty ? '$baseUrl?npm=$cleanNpm' : baseUrl;

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          final parsed = data
              .whereType<Map<String, dynamic>>()
              .map(BimbinganModel.fromJson)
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

  Future<BimbinganModel?> fetchBimbinganByNpm(String npm) async {
    final list = await fetchBimbinganListByNpm(npm);
    return list.isNotEmpty ? list.first : null;
  }
}
