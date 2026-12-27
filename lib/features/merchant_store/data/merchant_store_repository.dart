import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/merchant_store_api.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

/// Daftar kata cadangan platform yang tidak boleh dipakai sebagai subdomain.
const reservedSubdomains = <String>{
  'www',
  'api',
  'mail',
  'admin',
  'dashboard',
  'login',
  'register',
  'billing',
  'support',
  'help',
  'blog',
  'app',
  'static',
  'cdn',
  'ftp',
  'ns1',
  'ns2',
  'toko',
  'store',
  'checkout',
  'payment',
  'verifikasi',
  'verify',
};

final _subdomainRegex = RegExp(r'^[a-z0-9](?:[a-z0-9-]{1,28}[a-z0-9])?$');

/// Validasi format subdomain di sisi klien sebelum mengirim request ke server.
/// Mengembalikan pesan error bila tidak valid, atau `null` bila format valid.
String? validateSubdomainFormat(String raw) {
  final slug = raw.trim().toLowerCase();
  if (slug.isEmpty) return 'Subdomain wajib diisi.';
  if (slug.length < 3 || slug.length > 30) {
    return 'Subdomain harus 3–30 karakter.';
  }
  if (slug.startsWith('-') || slug.endsWith('-')) {
    return 'Subdomain tidak boleh diawali atau diakhiri tanda hubung (-).';
  }
  if (!_subdomainRegex.hasMatch(slug)) {
    return 'Gunakan huruf kecil (a–z), angka (0–9), dan tanda hubung (-).';
  }
  if (reservedSubdomains.contains(slug)) {
    return 'Subdomain "$slug" dicadangkan oleh sistem.';
  }
  return null;
}

class MerchantStoreRepository {
  MerchantStoreRepository(this._api);

  final MerchantStoreApi _api;

  Future<SubdomainCheckResult> checkSubdomain(String slug) =>
      _api.checkSubdomain(slug.trim().toLowerCase());

  Future<MerchantStore> createStore({
    required String name,
    required String slug,
    required String whatsapp,
    String? address,
    String? description,
  }) => _api.createStore(
    name: name.trim(),
    slug: slug.trim().toLowerCase(),
    whatsapp: whatsapp.trim(),
    address: address?.trim(),
    description: description?.trim(),
  );

  Future<MerchantStore?> fetchMyStore() => _api.fetchMyStore();
}

final merchantStoreRepositoryProvider = Provider<MerchantStoreRepository>(
  (ref) => MerchantStoreRepository(ref.watch(merchantStoreApiProvider)),
);
