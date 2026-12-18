/// Konfigurasi terpusat endpoint API dan timeout jaringan BAS.
///
/// Nilai dapat di-override saat build/run menggunakan `--dart-define`:
/// ```sh
/// flutter run --dart-define=API_BAS_URL=http://10.0.2.2:8085
/// ```
class ApiConfig {
  ApiConfig._();

  static const Duration defaultTimeout = Duration(seconds: 15);

  /// Base URL backend Go (`api-bas`). Default mengarah ke emulator Android host.
  static const String apiBasBaseUrl = String.fromEnvironment(
    'API_BAS_URL',
    defaultValue: 'http://10.0.2.2:8085',
  );

  /// Base URL MockAPI utama (digunakan selama masa transisi migrasi ke api-bas).
  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCK_API_URL',
    defaultValue: 'https://6adab9277512f497b30020ef.mockapi.io',
  );

  /// Base URL MockAPI khusus resource `mahasiswa`.
  static const String mahasiswaMockApiBaseUrl = String.fromEnvironment(
    'MAHASISWA_MOCK_API_URL',
    defaultValue: 'https://6aed363dfc3b911e6fd60ab2.mockapi.io',
  );

  static const String userEndpoint = '$mockApiBaseUrl/user';
  static const String mahasiswaEndpoint = '$mahasiswaMockApiBaseUrl/mahasiswa';
  static const String settingEndpoint = '$mockApiBaseUrl/setting';
  static const String kontrakMkEndpoint = '$mockApiBaseUrl/kontrak_mk';
  static const String matkulPaketEndpoint = '$mockApiBaseUrl/matkul_paket';
  static const String nilaiEndpoint = '$mockApiBaseUrl/nilai';
  static const String kehadiranEndpoint = '$mockApiBaseUrl/kehadiran';
  static const String bimbinganEndpoint = '$mockApiBaseUrl/bimbingan_data';
  static const String financeEndpoint = '$mockApiBaseUrl/fin_mhs_payment';
  static const String infoEndpoint = '$mockApiBaseUrl/informasi';
  static const String newsEndpoint = '$mockApiBaseUrl/berita';
  static const String sertifikatEndpoint = '$mockApiBaseUrl/sertifikat';
  static const String programStudiEndpoint = '$apiBasBaseUrl/program_studi';
}
