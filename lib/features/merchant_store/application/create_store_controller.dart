import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/app/theme/app_tokens.dart';
import 'package:flutter_antigravity_starter_pack/core/error/app_exception.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/application/create_store_state.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/merchant_store_repository.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

/// Controller onboarding pembuatan toko dengan cek subdomain real-time
/// ber-debounce dan proteksi stale response (`_requestId`).
///
/// `autoDispose`: otomatis dibersihkan (beserta timer debounce) ketika halaman
/// onboarding ditutup.
class CreateStoreController extends Notifier<CreateStoreState> {
  Timer? _debounce;
  int _requestId = 0;

  @override
  CreateStoreState build() {
    ref.onDispose(() {
      _debounce?.cancel();
    });
    return const CreateStoreState();
  }

  /// Dipanggil setiap kali pengguna mengetik di field subdomain.
  void onSubdomainChanged(
    String raw, {
    Duration debounceDuration = AppDurations.debounce,
  }) {
    _debounce?.cancel();
    final slug = raw.trim().toLowerCase();

    if (slug.isEmpty) {
      _requestId++;
      state = state.copyWith(
        slug: '',
        subdomainStatus: SubdomainStatus.idle,
        subdomainMessage: null,
      );
      return;
    }

    final formatError = validateSubdomainFormat(slug);
    if (formatError != null) {
      _requestId++;
      state = state.copyWith(
        slug: slug,
        subdomainStatus: SubdomainStatus.invalidFormat,
        subdomainMessage: formatError,
      );
      return;
    }

    final requestId = ++_requestId;
    state = state.copyWith(
      slug: slug,
      subdomainStatus: SubdomainStatus.checking,
      subdomainMessage: 'Memeriksa ketersediaan...',
    );

    _debounce = Timer(debounceDuration, () => _checkSubdomain(slug, requestId));
  }

  Future<void> _checkSubdomain(String slug, int requestId) async {
    try {
      final result = await ref
          .read(merchantStoreRepositoryProvider)
          .checkSubdomain(slug);
      if (!ref.mounted || requestId != _requestId) return;

      state = state.copyWith(
        slug: slug,
        subdomainStatus: result.available
            ? SubdomainStatus.available
            : SubdomainStatus.unavailable,
        subdomainMessage:
            result.message ??
            (result.available
                ? 'Subdomain tersedia!'
                : 'Subdomain sudah dipakai toko lain.'),
      );
    } on AppException catch (error) {
      if (!ref.mounted || requestId != _requestId) return;
      state = state.copyWith(
        subdomainStatus: SubdomainStatus.error,
        subdomainMessage: describeError(error),
      );
    }
  }

  Future<MerchantStore?> submit({
    required String name,
    required String slug,
    required String whatsapp,
    String? address,
    String? description,
  }) async {
    final normalizedSlug = slug.trim().toLowerCase();
    final formatError = validateSubdomainFormat(normalizedSlug);
    if (formatError != null) {
      state = state.copyWith(
        slug: normalizedSlug,
        subdomainStatus: SubdomainStatus.invalidFormat,
        subdomainMessage: formatError,
      );
      return null;
    }

    state = state.copyWith(isSubmitting: true, submitError: null);
    try {
      final store = await ref
          .read(merchantStoreRepositoryProvider)
          .createStore(
            name: name,
            slug: normalizedSlug,
            whatsapp: whatsapp,
            address: address,
            description: description,
          );
      if (!ref.mounted) return null;

      ref.read(authControllerProvider.notifier).attachStore(store);
      state = state.copyWith(isSubmitting: false);
      return store;
    } on AppException catch (error) {
      if (!ref.mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        submitError: describeError(error),
      );
      return null;
    }
  }
}

final createStoreControllerProvider =
    NotifierProvider.autoDispose<CreateStoreController, CreateStoreState>(
      CreateStoreController.new,
    );
