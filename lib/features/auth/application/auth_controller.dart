import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/core/session/session_expiry.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/auth_repository.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/models/auth_user.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

/// State sesi autentikasi pemilik toko.
///
/// - `AsyncData(null)`: guest / belum login (tetap bisa pakai Mode Pembeli).
/// - `AsyncData(user)`: sudah login; cek `user.store != null` untuk status toko.
/// - `AsyncLoading`: sedang memulihkan sesi atau memproses login/register.
///
/// Provider non-autoDispose: hidup sepanjang aplikasi berjalan.
/// Mendengarkan [sessionExpiryProvider] agar saat 401 terjadi di layer Dio,
/// state otomatis kembali ke `null` dan GoRouter mengarahkan ke `/login`.
class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    ref.listen(sessionExpiryProvider, (_, _) {
      state = const AsyncData(null);
    });
    return ref.watch(authRepositoryProvider).restoreSession();
  }

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .login(email: email.trim(), password: password),
    );
    if (!ref.mounted) return false;
    state = next;
    return next.hasValue && !next.hasError;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .register(
            name: name.trim(),
            email: email.trim(),
            password: password,
            passwordConfirmation: passwordConfirmation,
          ),
    );
    if (!ref.mounted) return false;
    state = next;
    return next.hasValue && !next.hasError;
  }

  Future<bool> loginWithGoogle({required String idToken}) async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).loginWithGoogle(idToken: idToken),
    );
    if (!ref.mounted) return false;
    state = next;
    return next.hasValue && !next.hasError;
  }

  Future<void> forgotPassword({required String email}) =>
      ref.read(authRepositoryProvider).forgotPassword(email: email.trim());

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    if (!ref.mounted) return;
    state = const AsyncData(null);
  }

  /// Dipanggil setelah onboarding buat toko berhasil agar state user langsung
  /// memiliki data toko tanpa perlu fetch ulang.
  void attachStore(MerchantStore store) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(store: store));
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);
