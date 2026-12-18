import 'dart:convert';

import 'package:bas/api/info_api.dart';
import 'package:bas/models/info_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('InfoModel and InfoApi Unit Tests', () {
    test('InfoModel.fromJson parses raw JSON correctly', () {
      final jsonMap = {
        'id_informasi': '42',
        'kd_progstudi': 97,
        'judul_informasi': 'Pemberitahuan KRS',
        'isi_informasi': 'Pengisian KRS dibuka sampai akhir pekan.',
        'tgl_posting_informasi': '2026-11-05',
        'informasi_dari': 'BAAK',
      };

      final model = InfoModel.fromJson(jsonMap);

      expect(model.id, equals('42'));
      expect(model.kodeProdi, equals(97));
      expect(model.judul, equals('Pemberitahuan KRS'));
      expect(model.isi, equals('Pengisian KRS dibuka sampai akhir pekan.'));
      expect(model.tanggalPosting, equals('2026-11-05'));
      expect(model.sumber, equals('BAAK'));

      final jsonOut = model.toJson();
      expect(jsonOut['id_informasi'], equals('42'));
      expect(jsonOut['kd_progstudi'], equals(97));
    });

    test('InfoModel.fromJson sanitizes NaN without inventing fake content', () {
      final jsonMap = {
        'id_informasi': '1',
        'kd_progstudi': 2,
        'judul_informasi': 'Informasi Seputar Kampus',
        'isi_informasi': 'isi informasi',
        'tgl_posting_informasi': null,
        'informasi_dari': 'informasi_dari NaN',
      };

      final model = InfoModel.fromJson(jsonMap);
      expect(model.kodeProdi, equals(2));
      expect(model.judul, equals('Informasi Seputar Kampus'));
      expect(model.isi, equals('isi informasi'));
      expect(model.sumber, equals('Program Studi'));
      expect(model.tanggalPosting, isNull);
    });

    test('fetchInfoByProdi filters by matching prodi code offline', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'id_informasi': '1',
              'kd_progstudi': 2,
              'judul_informasi': 'Info TRM',
            },
            {
              'id_informasi': '2',
              'kd_progstudi': 3,
              'judul_informasi': 'Info Lain',
            },
          ]),
          200,
        ),
      );

      final api = InfoApi(client: mockClient);
      final list = await api.fetchInfoByProdi('2');

      expect(list.length, 1);
      expect(list.first.kodeProdi, equals(2));
      expect(list.first.judul, equals('Info TRM'));
    });

    test('fetchInfo returns all items offline', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'id_informasi': '1',
              'kd_progstudi': 2,
              'judul_informasi': 'Info A',
            },
          ]),
          200,
        ),
      );

      final api = InfoApi(client: mockClient);
      final list = await api.fetchInfo();

      expect(list.length, 1);
      expect(list.first.judul, equals('Info A'));
    });
  });
}
