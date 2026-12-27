import 'package:freezed_annotation/freezed_annotation.dart';

part 'merchant_store.freezed.dart';
part 'merchant_store.g.dart';

/// Status langganan toko sesuai state machine backend Laravel.
enum SubscriptionStatus {
  @JsonValue('trial')
  trial,
  @JsonValue('active')
  active,
  @JsonValue('grace')
  grace,
  @JsonValue('suspended')
  suspended,
}

/// Model toko milik pemilik (1 toko = 1 tenant = 1 subdomain).
@freezed
abstract class MerchantStore with _$MerchantStore {
  const factory MerchantStore({
    required int id,
    required String name,
    required String slug,
    @JsonKey(name: 'subdomain_url') String? subdomainUrl,
    String? whatsapp,
    String? address,
    String? description,
    @JsonKey(name: 'logo_url') String? logoUrl,
    @JsonKey(name: 'subscription_status')
    @Default(SubscriptionStatus.trial)
    SubscriptionStatus subscriptionStatus,
    @JsonKey(name: 'trial_ends_at') DateTime? trialEndsAt,
  }) = _MerchantStore;

  factory MerchantStore.fromJson(Map<String, dynamic> json) =>
      _$MerchantStoreFromJson(json);
}

/// Hasil pengecekan ketersediaan subdomain secara real-time.
@freezed
abstract class SubdomainCheckResult with _$SubdomainCheckResult {
  const factory SubdomainCheckResult({
    required String slug,
    required bool available,
    String? message,
  }) = _SubdomainCheckResult;

  factory SubdomainCheckResult.fromJson(Map<String, dynamic> json) =>
      _$SubdomainCheckResultFromJson(json);
}
