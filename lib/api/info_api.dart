import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/info_model.dart';

class InfoApi {
  static const String baseUrl =
      'https://6adab9277512f497b30020ef.mockapi.io/informasi';

  final http.Client _client;

  InfoApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<InfoModel>> fetchInfo() async {
    try {
      final response = await _client
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(InfoModel.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<List<InfoModel>> fetchInfoByProdi(String kodeProdi) async {
    final normalized = kodeProdi.trim();
    if (normalized.isEmpty) return [];
    final items = await fetchInfo();
    return items
        .where((item) => item.kodeProdi.toString().trim() == normalized)
        .toList();
  }
}
