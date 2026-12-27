import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_antigravity_starter_pack/core/network/dio_provider.dart';
import 'package:flutter_antigravity_starter_pack/core/session/session_expiry.dart';
import 'package:flutter_antigravity_starter_pack/core/storage/token_storage.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

import '../../helpers/fakes.dart';

void main() {
  Dio buildFakeDio(FakeHttpAdapter adapter) =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;

  test('mulai sebagai guest (null) bila belum ada token tersimpan', () async {
    final storage = InMemoryTokenStorage();
    final adapter = FakeHttpAdapter((_) => const FakeResponse(200));

    final container = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        dioProvider.overrideWithValue(buildFakeDio(adapter)),
      ],
    );

    final user = await container.read(authControllerProvider.future);
    expect(user, isNull);
    expect(adapter.requests, isEmpty);
  });

  test('login menyimpan token dan mengisi state AuthUser', () async {
    final storage = InMemoryTokenStorage();
    final adapter = FakeHttpAdapter((options) {
      if (options.path == '/api/v1/auth/login') {
        return const FakeResponse(200, {
          'data': {
            'access_token': 'sanctum-token-123',
            'user': {
              'id': 1,
              'name': 'Siti',
              'email': 'siti@example.com',
              'store': null,
            },
          },
        });
      }
      return const FakeResponse(404);
    });

    final container = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        dioProvider.overrideWithValue(buildFakeDio(adapter)),
      ],
    );

    await container.read(authControllerProvider.future);
    final ok = await container
        .read(authControllerProvider.notifier)
        .login(email: 'siti@example.com', password: 'password123');

    expect(ok, isTrue);
    expect(storage.accessToken, 'sanctum-token-123');
    expect(container.read(authControllerProvider).value?.name, 'Siti');
    expect(container.read(authControllerProvider).value?.store, isNull);
  });

  test('attachStore menempelkan toko baru ke user yang sedang login', () async {
    final storage = InMemoryTokenStorage(accessToken: 'token-abc');
    final adapter = FakeHttpAdapter((options) {
      if (options.path == '/api/v1/auth/me') {
        return const FakeResponse(200, {
          'data': {'id': 2, 'name': 'Andi', 'email': 'andi@example.com'},
        });
      }
      return const FakeResponse(404);
    });

    final container = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        dioProvider.overrideWithValue(buildFakeDio(adapter)),
      ],
    );

    final user = await container.read(authControllerProvider.future);
    expect(user?.store, isNull);

    const newStore = MerchantStore(
      id: 99,
      name: 'Warung Andi',
      slug: 'warungandi',
    );
    container.read(authControllerProvider.notifier).attachStore(newStore);

    expect(container.read(authControllerProvider).value?.store, newStore);
  });

  test('sessionExpiryProvider memicu state kembali ke null', () async {
    final storage = InMemoryTokenStorage(accessToken: 'token-abc');
    final adapter = FakeHttpAdapter((_) {
      return const FakeResponse(200, {
        'id': 2,
        'name': 'Andi',
        'email': 'andi@example.com',
      });
    });

    final container = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        dioProvider.overrideWithValue(buildFakeDio(adapter)),
      ],
    );

    final user = await container.read(authControllerProvider.future);
    expect(user, isNotNull);

    container.read(sessionExpiryProvider.notifier).notifyExpired();
    expect(container.read(authControllerProvider).value, isNull);
  });

  test('logout membersihkan token dan state menjadi null', () async {
    final storage = InMemoryTokenStorage(accessToken: 'token-abc');
    final adapter = FakeHttpAdapter((options) {
      if (options.path == '/api/v1/auth/me') {
        return const FakeResponse(200, {
          'id': 2,
          'name': 'Andi',
          'email': 'andi@example.com',
        });
      }
      if (options.path == '/api/v1/auth/logout') {
        return const FakeResponse(204);
      }
      return const FakeResponse(404);
    });

    final container = ProviderContainer.test(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        dioProvider.overrideWithValue(buildFakeDio(adapter)),
      ],
    );

    await container.read(authControllerProvider.future);
    await container.read(authControllerProvider.notifier).logout();

    expect(storage.accessToken, isNull);
    expect(container.read(authControllerProvider).value, isNull);
  });
}
