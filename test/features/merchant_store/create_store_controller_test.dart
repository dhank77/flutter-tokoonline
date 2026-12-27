import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_antigravity_starter_pack/core/network/dio_provider.dart';
import 'package:flutter_antigravity_starter_pack/core/storage/token_storage.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/application/create_store_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/application/create_store_state.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/merchant_store_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  Dio buildFakeDio(FakeHttpAdapter adapter) =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;

  group('validateSubdomainFormat', () {
    test('menolak format tidak valid dan reserved words', () {
      expect(validateSubdomainFormat('ab'), isNotNull);
      expect(validateSubdomainFormat('-toko'), isNotNull);
      expect(validateSubdomainFormat('toko-'), isNotNull);
      expect(validateSubdomainFormat('toko_1'), isNotNull);
      expect(validateSubdomainFormat('admin'), isNotNull);
      expect(validateSubdomainFormat('www'), isNotNull);
    });

    test('menerima format subdomain valid', () {
      expect(validateSubdomainFormat('toko-berkah'), isNull);
      expect(validateSubdomainFormat('kopi99'), isNull);
    });
  });

  group('CreateStoreController', () {
    test('cek subdomain real-time memperbarui status available', () async {
      final adapter = FakeHttpAdapter((options) {
        if (options.path == '/api/v1/merchant/store/check-subdomain') {
          final slug = options.queryParameters['slug'] as String;
          return FakeResponse(200, {
            'data': {'slug': slug, 'available': slug == 'toko-berkah'},
          });
        }
        return const FakeResponse(404);
      });

      final container = ProviderContainer.test(
        overrides: [dioProvider.overrideWithValue(buildFakeDio(adapter))],
      );

      final sub = container.listen(
        createStoreControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      container
          .read(createStoreControllerProvider.notifier)
          .onSubdomainChanged(
            'toko-berkah',
            debounceDuration: const Duration(milliseconds: 10),
          );

      expect(
        container.read(createStoreControllerProvider).subdomainStatus,
        SubdomainStatus.checking,
      );

      await Future<void>.delayed(const Duration(milliseconds: 100));
      await settle();

      expect(
        container.read(createStoreControllerProvider).subdomainStatus,
        SubdomainStatus.available,
      );
    });

    test('submit membuat toko dan menempelkannya ke AuthController', () async {
      final storage = InMemoryTokenStorage(accessToken: 'token-1');
      final adapter = FakeHttpAdapter((options) {
        if (options.path == '/api/v1/auth/me') {
          return const FakeResponse(200, {
            'id': 5,
            'name': 'Rina',
            'email': 'rina@example.com',
          });
        }
        if (options.path == '/api/v1/merchant/store') {
          return const FakeResponse(201, {
            'data': {
              'id': 77,
              'name': 'Kue Rina',
              'slug': 'kue-rina',
              'subdomain_url': 'https://kue-rina.domain.id',
              'whatsapp': '081234567890',
              'subscription_status': 'trial',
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

      final sub = container.listen(
        createStoreControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await container.read(authControllerProvider.future);

      final created = await container
          .read(createStoreControllerProvider.notifier)
          .submit(name: 'Kue Rina', slug: 'kue-rina', whatsapp: '081234567890');

      expect(created?.slug, 'kue-rina');
      expect(container.read(authControllerProvider).value?.store?.id, 77);
    });
  });
}
