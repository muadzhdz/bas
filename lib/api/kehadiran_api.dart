import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/kehadiran_model.dart';

class KehadiranApi {
  static const String baseUrl = ApiConfig.kehadiranEndpoint;

  final http.Client _client;

  KehadiranApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<KehadiranModel>> fetchKehadiranByUserId(String userId) async {
    final cleanId = userId.trim();
    final url = cleanId.isNotEmpty ? '$baseUrl?userid=$cleanId' : baseUrl;

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(KehadiranModel.fromJson)
              .toList();
        }
      }

      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> submitKehadiran(KehadiranModel item) async {
    try {
      final payload = item.toJson();
      payload.remove('id');

      final response = await _client
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(ApiConfig.defaultTimeout);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
