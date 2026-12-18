import 'dart:convert';

import 'package:bas/api/nilai_api.dart';
import 'package:bas/models/nilai_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('NilaiModel and NilaiApi Unit Tests', () {
    test('NilaiModel.fromJson correctly parses raw JSON and computes SKS', () {
      final jsonMatkul1 = {
        'id': 162801,
        'kd_matkul': 'GC327',
        'npm': '12523030',
        'uas': '70',
        'uts': '75',
        'quis': '72',
        'tugas': '80',
        'hadir': '100',
        'na_uas': '17.5',
        'na_uts': '15',
        'na_quis': '10.8',
        'na_tugas': '16',
        'na_hadir': '20',
        'hm': 'B+',
        'na': '79.3',
        'am': '3.5',
        'mutu': '10.5',
        'nip': 'LU0512',
        'thn_akademik': '2023/2024',
        'semester': '1',
        'dentry': '2023-09-12 08:15:42',
      };

      final nilai = NilaiModel.fromJson(jsonMatkul1);

      expect(nilai.id, 162801);
      expect(nilai.kdMatkul, 'GC327');
      expect(nilai.npm, '12523030');
      expect(nilai.uas, 70.0);
      expect(nilai.uts, 75.0);
      expect(nilai.quis, 72.0);
      expect(nilai.tugas, 80.0);
      expect(nilai.hadir, 100.0);
      expect(nilai.hm, 'B+');
      expect(nilai.na, 79.3);
      expect(nilai.am, 3.5);
      expect(nilai.mutu, 10.5);
      expect(nilai.sks, 3); // 10.5 / 3.5 = 3 SKS
    });

    test('KhsSummary accurately calculates total SKS and IPS 3.25', () {
      final item1 = NilaiModel(
        id: 162801,
        kdMatkul: 'GC327',
        npm: '12523030',
        uas: 70,
        uts: 75,
        quis: 72,
        tugas: 80,
        hadir: 100,
        naUas: 17.5,
        naUts: 15,
        naQuis: 10.8,
        naTugas: 16,
        naHadir: 20,
        hm: 'B+',
        na: 79.3,
        am: 3.5,
        mutu: 10.5,
        nip: 'LU0512',
        thnAkademik: '2023/2024',
        semester: '1',
        dentry: '2023-09-12 08:15:42',
      );

      final item2 = NilaiModel(
        id: 162869,
        kdMatkul: 'GC302',
        npm: '12523030',
        uas: 68,
        uts: 72,
        quis: 65,
        tugas: 74,
        hadir: 86.67,
        naUas: 17,
        naUts: 14.4,
        naQuis: 9.75,
        naTugas: 14.8,
        naHadir: 17.334,
        hm: 'B',
        na: 73.284,
        am: 3.0,
        mutu: 9.0,
        nip: 'AT2047',
        thnAkademik: '2023/2024',
        semester: '1',
        dentry: '2023-09-12 13:40:08',
      );

      final summary = KhsSummary([item1, item2]);

      expect(summary.totalSks, 6);
      expect(summary.totalMutu, 19.5);
      expect(summary.ips, 3.25);
      expect(summary.ipsFormatted, '3.25');
    });

    test('KhsSummary computes progressive IPK per semester accurately', () {
      NilaiModel mk({
        required int id,
        required String kd,
        required String sem,
        required double am,
        required double mutu,
      }) => NilaiModel(
        id: id,
        kdMatkul: kd,
        npm: '12523030',
        uas: 80,
        uts: 80,
        quis: 80,
        tugas: 80,
        hadir: 100,
        naUas: 20,
        naUts: 20,
        naQuis: 10,
        naTugas: 15,
        naHadir: 15,
        hm: 'A',
        na: 80,
        am: am,
        mutu: mutu,
        nip: 'D01',
        thnAkademik: '2023/2024',
        semester: sem,
        dentry: '2024-01-01',
      );

      final summary = KhsSummary([
        mk(id: 1, kd: 'MK1', sem: '1', am: 3.0, mutu: 9.0), // 3 SKS, IPS 3.00
        mk(id: 2, kd: 'MK2', sem: '2', am: 4.0, mutu: 12.0), // 3 SKS, IPS 4.00
        mk(id: 3, kd: 'MK3', sem: '10', am: 3.5, mutu: 7.0), // 2 SKS, IPS 3.50
      ]);

      expect(summary.availableSemesters, ['1', '2', '10']);

      final perfs = summary.semesterPerformances;
      expect(perfs.length, 3);
      expect(perfs[0].ipsFormatted, '3.00');
      expect(perfs[0].ipkFormatted, '3.00');
      expect(perfs[1].ipsFormatted, '4.00');
      expect(perfs[1].ipkFormatted, '3.50'); // (9+12)/6 = 3.50
      expect(perfs[2].ipsFormatted, '3.50');
      expect(perfs[2].ipkFormatted, '3.50'); // (9+12+7)/8 = 3.50

      final cumSem2 = summary.cumulativeUpToSemester('2');
      expect(cumSem2.totalSks, 6);
      expect(cumSem2.ipkFormatted, '3.50');
    });

    test('fetchKhsSummary computes GPA offline from mock response', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'id': 1,
              'kd_matkul': 'MK1',
              'npm': '12523030',
              'hm': 'A',
              'am': 4.0,
              'mutu': 12.0,
              'thn_akademik': '2023/2024',
              'semester': '1',
            },
            {
              'id': 2,
              'kd_matkul': 'MK2',
              'npm': '12523030',
              'hm': 'B-',
              'am': 2.5,
              'mutu': 7.5,
              'thn_akademik': '2023/2024',
              'semester': '1',
            },
          ]),
          200,
        ),
      );

      final api = NilaiApi(client: mockClient);
      final summary = await api.fetchKhsSummary('12523030');

      expect(summary.daftarNilai.length, 2);
      expect(summary.totalSks, 6);
      expect(summary.ipsFormatted, '3.25');
    });
  });
}
