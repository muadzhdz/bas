import 'dart:convert';

import 'package:bas/api/finance_api.dart';
import 'package:bas/models/finance_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('FinanceModel and FinanceApi Unit Tests', () {
    test('FinanceModel.fromJson parses raw JSON and formats currency', () {
      final jsonMap = {
        'nid': 52700,
        'npm': '12523030',
        'thn_akademik': '2023/2024',
        'semester': 'ganjil',
        'dpayment': '2023-06-30',
        'npayment': '300000',
        'cketerangan': 'Biaya Pendaftaran Mahasiswa Baru',
        'reg_id': 'RG237039',
      };

      final model = FinanceModel.fromJson(jsonMap);

      expect(model.id, equals(52700));
      expect(model.npm, equals('12523030'));
      expect(model.tahunAkademik, equals('2023/2024'));
      expect(model.semester, equals('ganjil'));
      expect(model.tanggalBayar, equals('2023-06-30'));
      expect(model.nominal, equals(300000));
      expect(model.keterangan, equals('Biaya Pendaftaran Mahasiswa Baru'));
      expect(model.regId, equals('RG237039'));
      expect(model.formattedNominal, equals('Rp 300.000'));
      expect(model.nomorKwitansi, equals('KW-52700'));
      expect(model.semesterLabel, equals('Ganjil'));
      expect(model.terbilang, equals('Tiga Ratus Ribu Rupiah'));
      expect(model.isDeleted, isFalse);
    });

    test('FinanceModel.toTerbilang converts amounts accurately', () {
      expect(FinanceModel.toTerbilang(0), equals('Nol'));
      expect(
        FinanceModel.toTerbilang(1625000),
        equals('Satu Juta Enam Ratus Dua Puluh Lima Ribu'),
      );
      expect(
        FinanceModel.toTerbilang(4500000),
        equals('Empat Juta Lima Ratus Ribu'),
      );
    });

    test('FinanceModel handles decimal npayment and negative amounts', () {
      final decimalModel = FinanceModel.fromJson({
        'nid': 1,
        'npm': '12523030',
        'npayment': '300000.0',
      });
      expect(decimalModel.nominal, equals(300000));
      expect(decimalModel.formattedNominal, equals('Rp 300.000'));

      final negativeModel = FinanceModel.fromJson({
        'nid': 2,
        'npm': '12523030',
        'npayment': -100000,
      });
      expect(negativeModel.nominal, equals(-100000));
      expect(negativeModel.formattedNominal, equals('-Rp 100.000'));
    });

    test('fetchPaymentsByNpm filters deleted and unmatched NPMs', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          json.encode([
            {
              'nid': 1,
              'npm': '12523030',
              'npayment': '300000.0',
              'bdeleted': '0',
            },
            {
              'nid': 2,
              'npm': '12523030',
              'npayment': '100000',
              'bdeleted': '1',
            },
            {
              'nid': 3,
              'npm': '99999999',
              'npayment': '200000',
              'bdeleted': '0',
            },
          ]),
          200,
        ),
      );

      final api = FinanceApi(client: mockClient);
      final list = await api.fetchPaymentsByNpm('12523030');

      expect(list.length, 1);
      expect(list.first.nominal, 300000);
      expect(list.first.formattedNominal, 'Rp 300.000');
    });
  });
}
