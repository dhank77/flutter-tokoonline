import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/app/router/route_guards.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/data/models/auth_user.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/data/models/merchant_store.dart';

void main() {
  const store = MerchantStore(id: 1, name: 'Toko Berkah', slug: 'tokoberkah');
  const userWithoutStore = AuthUser(
    id: 10,
    name: 'Budi',
    email: 'budi@example.com',
  );
  const userWithStore = AuthUser(
    id: 10,
    name: 'Budi',
    email: 'budi@example.com',
    store: store,
  );

  group('evaluateRouteRedirect', () {
    test('tidak redirect saat auth masih loading', () {
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.merchantDashboard,
          isAuthLoading: true,
          user: null,
        ),
        isNull,
      );
    });

    test('guest bebas mengakses Mode Pembeli dan Pengaturan', () {
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.buyerExplore,
          isAuthLoading: false,
          user: null,
        ),
        isNull,
      );
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.settings,
          isAuthLoading: false,
          user: null,
        ),
        isNull,
      );
    });

    test('guest yang menuju rute merchant diarahkan ke login', () {
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.merchantDashboard,
          isAuthLoading: false,
          user: null,
        ),
        AppRoutes.login,
      );
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.merchantOnboarding,
          isAuthLoading: false,
          user: null,
        ),
        AppRoutes.login,
      );
    });

    test(
      'user login tanpa toko diarahkan ke onboarding dari login & merchant',
      () {
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.login,
            isAuthLoading: false,
            user: userWithoutStore,
          ),
          AppRoutes.merchantOnboarding,
        );
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.merchantDashboard,
            isAuthLoading: false,
            user: userWithoutStore,
          ),
          AppRoutes.merchantOnboarding,
        );
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.merchantOnboarding,
            isAuthLoading: false,
            user: userWithoutStore,
          ),
          isNull,
        );
      },
    );

    test(
      'user login dengan toko diarahkan ke dashboard dari login & onboarding',
      () {
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.login,
            isAuthLoading: false,
            user: userWithStore,
          ),
          AppRoutes.merchantDashboard,
        );
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.merchantOnboarding,
            isAuthLoading: false,
            user: userWithStore,
          ),
          AppRoutes.merchantDashboard,
        );
        expect(
          evaluateRouteRedirect(
            location: AppRoutes.merchantDashboard,
            isAuthLoading: false,
            user: userWithStore,
          ),
          isNull,
        );
      },
    );

    test('user login tetap boleh mengakses Mode Pembeli', () {
      expect(
        evaluateRouteRedirect(
          location: AppRoutes.buyerExplore,
          isAuthLoading: false,
          user: userWithStore,
        ),
        isNull,
      );
    });
  });
}
