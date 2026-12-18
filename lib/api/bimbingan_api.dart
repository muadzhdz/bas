import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/bimbingan_model.dart';

class BimbinganApi {
  static const String baseUrl = ApiConfig.bimbinganEndpoint;

  final http.Client _client;

  BimbinganApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<BimbinganModel>> fetchBimbinganListByNpm(String npm) async {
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
