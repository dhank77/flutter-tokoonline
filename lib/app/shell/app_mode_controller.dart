import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_antigravity_starter_pack/core/storage/preferences.dart';

/// Mode aktif aplikasi Dual-Mode:
/// - [AppMode.buyer]: default saat buka aplikasi (guest checkout tanpa login).
/// - [AppMode.merchant]: operasional pemilik toko (wajib login).
enum AppMode { buyer, merchant }

/// Menyimpan preferensi mode terakhir di [SharedPreferences].
/// Hidup selama aplikasi berjalan (`NotifierProvider` non-autoDispose).
class AppModeController extends Notifier<AppMode> {
  static const _storageKey = 'app.mode';

  @override
  AppMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_storageKey);
    return saved == AppMode.merchant.name ? AppMode.merchant : AppMode.buyer;
  }

  Future<void> setMode(AppMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_storageKey, mode.name);
  }
}

final appModeControllerProvider = NotifierProvider<AppModeController, AppMode>(
  AppModeController.new,
);
