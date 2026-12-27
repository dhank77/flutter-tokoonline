import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/app/router/route_guards.dart';
import 'package:flutter_antigravity_starter_pack/app/shell/buyer_shell_page.dart';
import 'package:flutter_antigravity_starter_pack/app/shell/merchant_shell_page.dart';
import 'package:flutter_antigravity_starter_pack/core/widgets/state_views.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/presentation/forgot_password_page.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/presentation/login_page.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/presentation/register_page.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/presentation/create_store_page.dart';
import 'package:flutter_antigravity_starter_pack/features/settings/presentation/settings_page.dart';

// <generator:imports> — scripts/new_feature.sh menambahkan import di atas baris ini.

/// GoRouter dibuat SEKALI untuk seluruh umur aplikasi dan hanya melakukan
/// evaluasi ulang redirect saat [authControllerProvider] berubah.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refreshNotifier.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.buyerExplore,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      return evaluateRouteRedirect(
        location: state.matchedLocation,
        isAuthLoading: authState.isLoading,
        user: authState.value,
      );
    },
    routes: [
      // --- Mode Pembeli (3 tab, default guest) -----------------------------
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            BuyerShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerExplore,
                builder: (context, state) =>
                    const BuyerExplorePlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerOrders,
                builder: (context, state) => const BuyerOrdersPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerAccount,
                builder: (context, state) => const BuyerAccountPage(),
              ),
            ],
          ),
        ],
      ),

      // --- Autentikasi Pemilik Toko ----------------------------------------
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // --- Onboarding Buat Toko --------------------------------------------
      GoRoute(
        path: AppRoutes.merchantOnboarding,
        builder: (context, state) => const CreateStorePage(),
      ),

      // --- Mode Pemilik Toko (4 tab, wajib login & punya toko) -------------
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MerchantShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.merchantDashboard,
                builder: (context, state) =>
                    const MerchantDashboardPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.merchantProducts,
                builder: (context, state) =>
                    const MerchantProductsPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.merchantOrders,
                builder: (context, state) =>
                    const MerchantOrdersPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.merchantStore,
                builder: (context, state) => const MerchantStoreTabPage(),
              ),
            ],
          ),
        ],
      ),

      // --- Umum ------------------------------------------------------------
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      // <generator:routes> — scripts/new_feature.sh menambahkan route di atas baris ini.
    ],
    errorBuilder: (context, state) => const _NotFoundPage(),
  );

  ref.onDispose(() {
    refreshNotifier.dispose();
    router.dispose();
  });
  return router;
});

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const EmptyView(
      icon: Icons.explore_off_outlined,
      message: 'Halaman tidak ditemukan.',
    ),
  );
}
