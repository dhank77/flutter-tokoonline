import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/models/auth_user.dart';

/// Fungsi murni penentu redirect GoRouter — deterministik dan mudah diuji
/// tanpa perlu memompa seluruh widget tree.
///
/// Aturan Dual-Mode:
/// - Rute Mode Pembeli (`/buyer*`) dan `/settings` selalu bisa diakses guest.
/// - Rute Mode Pemilik (`/merchant*`) wajib login:
///   - Belum login → `/login`.
///   - Sudah login, belum punya toko → `/merchant/onboarding`.
///   - Sudah login, sudah punya toko, sedang di `/merchant/onboarding` → `/merchant`.
/// - Jika sudah login dan berada di `/login` atau `/register`:
///   - Punya toko → `/merchant`, belum punya toko → `/merchant/onboarding`.
String? evaluateRouteRedirect({
  required String location,
  required bool isAuthLoading,
  required AuthUser? user,
}) {
  if (isAuthLoading) return null;

  final isMerchantRoute = location.startsWith('/merchant');
  final isOnboardingRoute = location == AppRoutes.merchantOnboarding;
  final isAuthEntryRoute =
      location == AppRoutes.login || location == AppRoutes.register;

  if (user == null) {
    if (isMerchantRoute) return AppRoutes.login;
    return null;
  }

  final hasStore = user.store != null;

  if (isAuthEntryRoute) {
    return hasStore
        ? AppRoutes.merchantDashboard
        : AppRoutes.merchantOnboarding;
  }

  if (isMerchantRoute && !hasStore && !isOnboardingRoute) {
    return AppRoutes.merchantOnboarding;
  }

  if (isOnboardingRoute && hasStore) {
    return AppRoutes.merchantDashboard;
  }

  return null;
}
