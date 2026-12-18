import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/news_model.dart';

class NewsApi {
  static const String baseUrl = ApiConfig.newsEndpoint;

  final http.Client _client;

  NewsApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<NewsModel>> fetchNews() async {
    try {
      final response = await _client
          .get(Uri.parse(baseUrl))
          .timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(NewsModel.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
