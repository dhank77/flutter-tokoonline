import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_antigravity_starter_pack/app/app.dart';
import 'package:flutter_antigravity_starter_pack/core/storage/preferences.dart';
import 'package:flutter_antigravity_starter_pack/core/storage/token_storage.dart';

import '../helpers/fakes.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mulai di Mode Pembeli lalu bisa buka Pengaturan & ganti tema', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Jelajah Toko'), findsOneWidget);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('buyer_account.settings')));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Tema'), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('settings.theme_mode'), 'dark');
  });

  testWidgets('guest menekan Buka Toko diarahkan ke Login dan bisa kembali', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('buyer_account.open_merchant')));
    await tester.pumpAndSettle();

    expect(find.text('Masuk Pemilik Toko'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login.back_to_buyer')));
    await tester.pumpAndSettle();

    expect(find.text('Jelajah Toko'), findsOneWidget);
  });
}
