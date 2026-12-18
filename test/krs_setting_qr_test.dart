import 'dart:convert';

import 'package:bas/api/krs_api.dart';
import 'package:bas/api/matkul_paket_api.dart';
import 'package:bas/api/setting_api.dart';
import 'package:bas/services/qr_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('KrsApi, SettingApi, MatkulPaketApi & QrService', () {
    test(
      'KrsApi.fetchKrsByNpm parses list and deleteKrs rejects empty id',
      () async {
        final mockClient = MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response(
              json.encode([
                {
                  'id': '10',
                  'npm': '12523030',
                  'kd_matkul': 'IF101',
                  'kd_kelas': 'A',
                  'thn_akademik': '2026/2027',
                  'semester': '1',
                  'thn_akademik_now': '2026/2027',
                  'semester_now': 'ganjil',
                  'status': 1,
                },
              ]),
              200,
            );
          }
          return http.Response('', 200);
        });

        final api = KrsApi(client: mockClient);
        final items = await api.fetchKrsByNpm('12523030');
        expect(items.length, 1);
        expect(items.first.kdMatkul, 'IF101');
        expect(items.first.isApproved, isTrue);

        expect(await api.deleteKrs('   '), isFalse);
        expect(await api.deleteKrs('10'), isTrue);
      },
    );

    test('SettingApi.fetchActiveSetting prefers active setting', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'id': '1',
              'thn_akademik': '2025/2026',
              'semester': 'genap',
              'status': 0,
            },
            {
              'id': '2',
              'thn_akademik': '2026/2027',
              'semester': 'ganjil',
              'status': 1,
            },
          ]),
          200,
        ),
      );

      final api = SettingApi(client: mockClient);
      final active = await api.fetchActiveSetting();
      expect(active, isNotNull);
      expect(active!.thnAkademik, '2026/2027');
      expect(active.isActive, isTrue);
    });

    test('MatkulPaketApi.fetchMatkulPaket parses items offline', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'id': '1',
              'kd_matkul': 'IF201',
              'kd_kelas': 'A',
              'thn_akademik': '2026/2027',
              'semester': '3',
            },
          ]),
          200,
        ),
      );

      final api = MatkulPaketApi(client: mockClient);
      final items = await api.fetchMatkulPaket(thnAkademik: '2026/2027');
      expect(items.length, 1);
      expect(items.first.kdMatkul, 'IF201');
    });

    test('QrService validates expected QR code', () {
      final qr = QrService();
      expect(qr.validateQr('ABSEN-TRM-2026'), isTrue);
      expect(qr.validateQr('  ABSEN-TRM-2026  '), isTrue);
      expect(qr.validateQr('INVALID'), isFalse);
    });
  });
}
