import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/setting_model.dart';

class SettingApi {
  static const String baseUrl =
      'https://6adab9277512f497b30020ef.mockapi.io/setting';

  final http.Client _client;

  SettingApi({http.Client? client}) : _client = client ?? http.Client();

  Future<SettingModel?> fetchActiveSetting() async {
    try {
      final response = await _client
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          // Prioritaskan setting dengan status aktif.
          final items = data
              .whereType<Map<String, dynamic>>()
              .map(SettingModel.fromJson)
              .toList();
          if (items.isEmpty) return null;
          return items.firstWhere(
            (item) => item.isActive,
            orElse: () => items.first,
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
