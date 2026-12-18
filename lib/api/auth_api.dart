import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user_model.dart';

class LoginResult {
  final bool isSuccess;
  final String message;
  final UserModel? user;

  const LoginResult({
    required this.isSuccess,
    required this.message,
    this.user,
  });

  factory LoginResult.success({
    required String message,
    required UserModel user,
  }) {
    return LoginResult(isSuccess: true, message: message, user: user);
  }

  factory LoginResult.failure(String message) {
    return LoginResult(isSuccess: false, message: message, user: null);
  }
}

class AuthApi {
  static const String endpoint = ApiConfig.userEndpoint;

  final http.Client _client;

  AuthApi({http.Client? client}) : _client = client ?? http.Client();

  /// Mengubah plain text password menjadi SHA-1 hash hex string.
  String hashSha1(String input) {
    final bytes = utf8.encode(input);
    return sha1.convert(bytes).toString();
  }

  /// Proses verifikasi login dengan validasi eksak di sisi client.
  Future<LoginResult> verifyLogin({
    required String npm,
    required String rawPassword,
  }) async {
    final cleanNpm = npm.trim();
    if (cleanNpm.isEmpty) {
      return LoginResult.failure('NPM / User ID tidak boleh kosong.');
    }
    if (rawPassword.isEmpty) {
      return LoginResult.failure('Password tidak boleh kosong.');
    }

    final passwordSha1 = hashSha1(rawPassword).toLowerCase();
    final uri = Uri.parse(
      endpoint,
    ).replace(queryParameters: {'userid': cleanNpm, 'pass_sha1': passwordSha1});

    try {
      final response = await _client.get(uri).timeout(ApiConfig.defaultTimeout);

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        if (decoded is List) {
          final matches = decoded
              .whereType<Map<String, dynamic>>()
              .map(UserModel.fromJson)
              .where(
                (u) =>
                    u.userid.toString() == cleanNpm &&
                    u.passSha1.toLowerCase() == passwordSha1,
              )
              .toList();

          if (matches.isNotEmpty) {
            final user = matches.first;

            if (!user.isRoleMahasiswa) {
              return LoginResult.failure(
                'Role ID tidak diizinkan (Role saat ini: ${user.roleid}, harus 14).',
              );
            }

            if (!user.isStatusAktif) {
              return LoginResult.failure(
                'Status akun nonaktif (status: ${user.status}, aktif: ${user.aktif}). Hubungi admin.',
              );
            }

            return LoginResult.success(
              message: 'Selamat datang ${user.nama}',
              user: user,
            );
          }
        }
      }

      return LoginResult.failure('NPM atau Password salah.');
    } catch (_) {
      return LoginResult.failure('Gagal menghubungi server autentikasi.');
    }
  }
}
