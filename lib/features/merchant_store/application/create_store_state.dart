import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_store_state.freezed.dart';

/// Status pengecekan subdomain secara real-time di form onboarding toko.
enum SubdomainStatus {
  idle,
  invalidFormat,
  checking,
  available,
  unavailable,
  error,
}

@freezed
abstract class CreateStoreState with _$CreateStoreState {
  const factory CreateStoreState({
    @Default('') String slug,
    @Default(SubdomainStatus.idle) SubdomainStatus subdomainStatus,
    String? subdomainMessage,
    @Default(false) bool isSubmitting,
    String? submitError,
  }) = _CreateStoreState;
}
