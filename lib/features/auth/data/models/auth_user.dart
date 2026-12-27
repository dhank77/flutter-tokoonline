import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

/// Pengguna yang terautentikasi (pemilik toko di database central Laravel).
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required int id,
    required String name,
    required String email,
    MerchantStore? store,
  }) = _AuthUser;

  factory AuthUser.fromJson(Map<String, dynamic> json) =>
      _$AuthUserFromJson(json);
}

/// Respons login/register dari backend Laravel Sanctum.
@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token') String? refreshToken,
    required AuthUser user,
  }) = _AuthSession;

  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);
}
