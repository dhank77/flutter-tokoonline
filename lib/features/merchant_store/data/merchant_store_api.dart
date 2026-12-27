import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/core/network/api_guard.dart';
import 'package:flutter_antigravity_starter_pack/core/network/dio_provider.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

/// Client HTTP untuk endpoint pengelolaan toko milik pemilik (`/api/v1/merchant/store*`).
class MerchantStoreApi {
  MerchantStoreApi(this._dio);

  final Dio _dio;

  Future<SubdomainCheckResult> checkSubdomain(String slug) =>
      guardApi(() async {
        final response = await _dio.get<Object?>(
          '/api/v1/merchant/store/check-subdomain',
          queryParameters: {'slug': slug},
        );
        return SubdomainCheckResult.fromJson(_unwrapData(response.data));
      });

  Future<MerchantStore> createStore({
    required String name,
    required String slug,
    required String whatsapp,
    String? address,
    String? description,
  }) => guardApi(() async {
    final response = await _dio.post<Object?>(
      '/api/v1/merchant/store',
      data: {
        'name': name,
        'slug': slug,
        'whatsapp': whatsapp,
        if (address != null && address.isNotEmpty) 'address': address,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
    );
    return MerchantStore.fromJson(_unwrapData(response.data));
  });

  Future<MerchantStore?> fetchMyStore() => guardApi(() async {
    final response = await _dio.get<Object?>('/api/v1/merchant/store');
    final raw = response.data;
    if (raw == null) return null;
    final obj = asJsonObject(raw);
    final inner = obj['data'];
    if (inner == null && obj.containsKey('data')) return null;
    final data = inner is Map<String, dynamic> ? inner : obj;
    return MerchantStore.fromJson(data);
  });

  Map<String, dynamic> _unwrapData(Object? raw) {
    final obj = asJsonObject(raw);
    final inner = obj['data'];
    return inner is Map<String, dynamic> ? inner : obj;
  }
}

final merchantStoreApiProvider = Provider<MerchantStoreApi>(
  (ref) => MerchantStoreApi(ref.watch(dioProvider)),
);
