import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/app/shell/app_mode_controller.dart';
import 'package:flutter_antigravity_starter_pack/app/theme/app_tokens.dart';
import 'package:flutter_antigravity_starter_pack/core/extensions/context_extensions.dart';
import 'package:flutter_antigravity_starter_pack/core/widgets/state_views.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';

/// Kerangka navigasi 4 tab untuk Mode Pemilik Toko (wajib login & punya toko).
class MerchantShellPage extends StatelessWidget {
  const MerchantShellPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Toko',
          ),
        ],
      ),
    );
  }
}

/// Placeholder Tab 1 Mode Pemilik (akan dibangun lengkap pada Fase 2).
class MerchantDashboardPlaceholderPage extends ConsumerWidget {
  const MerchantDashboardPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(authControllerProvider).value?.store;
    return Scaffold(
      appBar: AppBar(title: Text(store?.name ?? 'Beranda Toko')),
      body: EmptyView(
        icon: Icons.dashboard_outlined,
        message: store != null
            ? 'Toko ${store.slug}.${AppBrand.baseDomain} siap! Ringkasan penjualan & bagikan link toko akan hadir di Fase 2.'
            : 'Ringkasan penjualan dan kartu status langganan akan hadir di Fase 2.',
      ),
    );
  }
}

/// Placeholder Tab 2 Mode Pemilik (akan dibangun lengkap pada Fase 2).
class MerchantProductsPlaceholderPage extends StatelessWidget {
  const MerchantProductsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Produk')),
      body: const EmptyView(
        icon: Icons.inventory_2_outlined,
        message:
            'Kelola kategori, produk, dan upload foto dari kamera/galeri akan hadir di Fase 2.',
      ),
    );
  }
}

/// Placeholder Tab 3 Mode Pemilik (akan dibangun lengkap pada Fase 5).
class MerchantOrdersPlaceholderPage extends StatelessWidget {
  const MerchantOrdersPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Masuk')),
      body: const EmptyView(
        icon: Icons.shopping_bag_outlined,
        message:
            'Daftar pesanan masuk, cek bukti transfer, dan tombol WhatsApp pembeli akan hadir di Fase 5.',
      ),
    );
  }
}

/// Tab 4 Mode Pemilik: info toko, pindah ke Mode Pembeli, Pengaturan & Logout.
class MerchantStoreTabPage extends ConsumerWidget {
  const MerchantStoreTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final store = user?.store;

    return Scaffold(
      appBar: AppBar(title: const Text('Toko Saya')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (store != null)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: context.colors.primaryContainer,
                  child: Icon(
                    Icons.store,
                    color: context.colors.onPrimaryContainer,
                  ),
                ),
                title: Text(store.name),
                subtitle: Text(store.subdomainUrl ?? '${store.slug}.domain.id'),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            key: const Key('merchant_store.switch_to_buyer'),
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Pindah ke Mode Pembeli'),
            subtitle: const Text('Jelajahi toko lain tanpa logout'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await ref
                  .read(appModeControllerProvider.notifier)
                  .setMode(AppMode.buyer);
              if (context.mounted) {
                context.go(AppRoutes.buyerExplore);
              }
            },
          ),
          ListTile(
            key: const Key('merchant_store.settings'),
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Pengaturan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.settings),
          ),
          const Divider(height: AppSpacing.lg),
          ListTile(
            key: const Key('merchant_store.logout'),
            leading: Icon(Icons.logout, color: context.colors.error),
            title: Text(
              'Keluar Akun',
              style: TextStyle(color: context.colors.error),
            ),
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
              await ref
                  .read(appModeControllerProvider.notifier)
                  .setMode(AppMode.buyer);
              if (context.mounted) {
                context.go(AppRoutes.buyerExplore);
              }
            },
          ),
        ],
      ),
    );
  }
}
