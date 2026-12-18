import 'dart:convert';

import 'package:bas/api/news_api.dart';
import 'package:bas/models/news_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('NewsModel and NewsApi Unit Tests', () {
    test('NewsModel.fromJson parses raw JSON correctly', () {
      final jsonMap = {
        'judul_berita': 'Seminar Nasional AI',
        'isi_berita': 'Seminar ini membahas masa depan kecerdasan buatan.',
        'tgl_posting_berita': '2026-11-01',
        'berita_dari': 'Humas Kampus',
      };

      final model = NewsModel.fromJson(jsonMap);

      expect(model.judul, equals('Seminar Nasional AI'));
      expect(
        model.isi,
        equals('Seminar ini membahas masa depan kecerdasan buatan.'),
      );
      expect(model.tanggalPosting, equals('2026-11-01'));
      expect(model.sumber, equals('Humas Kampus'));

      final jsonOut = model.toJson();
      expect(jsonOut['judul_berita'], equals('Seminar Nasional AI'));
      expect(jsonOut['berita_dari'], equals('Humas Kampus'));
    });

    test('fetchNews returns parsed articles offline', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {'judul_berita': 'Berita Kampus', 'isi_berita': 'Isi berita'},
          ]),
          200,
        ),
      );

      final api = NewsApi(client: mockClient);
      final list = await api.fetchNews();

      expect(list.length, 1);
      expect(list.first.judul, equals('Berita Kampus'));
    });
  });
}
