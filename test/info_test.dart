import 'package:bas/api/info_api.dart';
import 'package:bas/models/info_model.dart';
import 'package:flutter_test/flutter_test.dart';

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

    test('Live fetchInfoByProdi only returns matching prodi code', () async {
      final api = InfoApi();
      final list = await api.fetchInfoByProdi('2');

      expect(list, isA<List<InfoModel>>());
      for (final item in list) {
        expect(item.kodeProdi, equals(2));
      }
    });

    test('Live fetchInfo from MockAPI returns list of info', () async {
      final api = InfoApi();
      final list = await api.fetchInfo();

      expect(list, isA<List<InfoModel>>());
      if (list.isNotEmpty) {
        expect(list.first.judul.isNotEmpty, isTrue);
      }
    });
  });
}
