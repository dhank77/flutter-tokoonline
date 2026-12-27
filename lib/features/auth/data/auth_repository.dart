import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/core/error/app_exception.dart';
import 'package:flutter_antigravity_starter_pack/core/storage/token_storage.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/auth_api.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/models/auth_user.dart';

/// Repository autentikasi: mengoordinasikan [AuthApi] dan [TokenStorage].
class AuthRepository {
  AuthRepository({required AuthApi api, required TokenStorage tokenStorage})
    : _api = api,
      _tokenStorage = tokenStorage;

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  /// Mengembalikan user yang sedang login bila token masih valid, atau `null`
  /// bila pengguna masih guest / belum login.
  Future<AuthUser?> restoreSession() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;

    try {
      return await _api.me();
    } on UnauthorizedException {
      await _tokenStorage.clear();
      return null;
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final session = await _api.login(email: email, password: password);
    await _persistSession(session);
    return session.user;
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final session = await _api.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _persistSession(session);
    return session.user;
  }

  Future<AuthUser> loginWithGoogle({required String idToken}) async {
    final session = await _api.loginWithGoogle(idToken: idToken);
    await _persistSession(session);
    return session.user;
  }

  Future<void> forgotPassword({required String email}) =>
      _api.forgotPassword(email: email);

  /// Logout tetap membersihkan token lokal meski request ke server gagal
  /// (mis. jaringan putus atau token sudah kedaluwarsa).
  Future<void> logout() async {
    try {
      await _api.logout();
    } on AppException {
      // Abaikan kegagalan server saat logout — sesi lokal tetap harus bersih.
    } finally {
      await _tokenStorage.clear();
    }
  }

  Future<void> _persistSession(AuthSession session) => _tokenStorage.saveTokens(
    accessToken: session.accessToken,
    refreshToken: session.refreshToken ?? '',
  );
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    api: ref.watch(authApiProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  ),
);
