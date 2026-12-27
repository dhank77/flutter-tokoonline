import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/core/network/api_guard.dart';
import 'package:flutter_antigravity_starter_pack/core/network/auth_interceptor.dart';
import 'package:flutter_antigravity_starter_pack/core/network/dio_provider.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/models/auth_user.dart';

/// Client HTTP untuk endpoint autentikasi central Laravel (`/api/v1/auth/*`).
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  static final _publicOptions = Options(extra: const {skipAuthKey: true});

  Future<AuthSession> login({
    required String email,
    required String password,
  }) => guardApi(() async {
    final response = await _dio.post<Object?>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
      options: _publicOptions,
    );
    return AuthSession.fromJson(_unwrapData(response.data));
  });

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => guardApi(() async {
    final response = await _dio.post<Object?>(
      '/api/v1/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      options: _publicOptions,
    );
    return AuthSession.fromJson(_unwrapData(response.data));
  });

  Future<AuthSession> loginWithGoogle({required String idToken}) =>
      guardApi(() async {
        final response = await _dio.post<Object?>(
          '/api/v1/auth/google',
          data: {'id_token': idToken},
          options: _publicOptions,
        );
        return AuthSession.fromJson(_unwrapData(response.data));
      });

  Future<void> forgotPassword({required String email}) => guardApi(() async {
    await _dio.post<Object?>(
      '/api/v1/auth/forgot-password',
      data: {'email': email},
      options: _publicOptions,
    );
  });

  Future<AuthUser> me() => guardApi(() async {
    final response = await _dio.get<Object?>('/api/v1/auth/me');
    final json = _unwrapData(response.data);
    final userJson = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;
    return AuthUser.fromJson(userJson);
  });

  Future<void> logout() => guardApi(() async {
    await _dio.post<Object?>('/api/v1/auth/logout');
  });

  /// Mendukung respons Laravel baik langsung objek maupun terbungkus `{ "data": ... }`.
  Map<String, dynamic> _unwrapData(Object? raw) {
    final obj = asJsonObject(raw);
    final inner = obj['data'];
    return inner is Map<String, dynamic> ? inner : obj;
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioProvider)),
);
