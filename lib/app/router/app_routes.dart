/// Semua path route di satu tempat — UI tidak boleh menulis string path
/// sendiri. Pakai `context.go(AppRoutes.settings)` / `context.push(...)`.
abstract final class AppRoutes {
  // Mode Pembeli (default, tanpa login)
  static const buyerExplore = '/buyer';
  static const buyerOrders = '/buyer/orders';
  static const buyerAccount = '/buyer/account';

  // Autentikasi pemilik toko
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Onboarding & Mode Pemilik Toko (wajib login)
  static const merchantOnboarding = '/merchant/onboarding';
  static const merchantDashboard = '/merchant';
  static const merchantProducts = '/merchant/products';
  static const merchantOrders = '/merchant/orders';
  static const merchantStore = '/merchant/store';

  // Umum
  static const settings = '/settings';

  // Alias kompatibilitas untuk route root
  static const home = buyerExplore;

  // <generator:paths> — scripts/new_feature.sh menambahkan path di atas baris ini.
}
