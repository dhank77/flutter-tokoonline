import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/app/shell/app_mode_controller.dart';
import 'package:flutter_antigravity_starter_pack/app/theme/app_tokens.dart';
import 'package:flutter_antigravity_starter_pack/core/extensions/context_extensions.dart';
import 'package:flutter_antigravity_starter_pack/core/widgets/state_views.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';

/// Kerangka navigasi 3 tab untuk Mode Pembeli (default tanpa wajib login).
class BuyerShellPage extends StatelessWidget {
  const BuyerShellPage({required this.navigationShell, super.key});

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
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan Saya',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}

/// Placeholder Tab 1 Mode Pembeli (akan dibangun lengkap pada Fase 3).
class BuyerExplorePlaceholderPage extends StatelessWidget {
  const BuyerExplorePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jelajah Toko')),
      body: const EmptyView(
        icon: Icons.storefront_outlined,
        message:
            'Direktori toko, pencarian subdomain, dan riwayat toko terakhir dikunjungi akan hadir di Fase 3.',
      ),
    );
  }
}

/// Placeholder Tab 2 Mode Pembeli (akan dibangun lengkap pada Fase 4).
class BuyerOrdersPlaceholderPage extends StatelessWidget {
  const BuyerOrdersPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: const EmptyView(
        icon: Icons.local_shipping_outlined,
        message:
            'Riwayat pesanan dan pelacakan order dengan Kode Order + No. WhatsApp akan hadir di Fase 4.',
      ),
    );
  }
}

/// Tab 3 Mode Pembeli: pintu masuk ke Mode Pemilik Toko & Pengaturan.
class BuyerAccountPage extends ConsumerWidget {
  const BuyerAccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          Icons.storefront_outlined,
                          color: context.colors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user == null
                                  ? 'Punya Usaha? ${AppBrand.appName}'
                                  : 'Halo, ${user.name}',
                              style: context.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              user == null
                                  ? 'Dapatkan subdomain sendiri, trial gratis 7 hari.'
                                  : (user.store != null
                                        ? 'Toko: ${user.store!.name} (${user.store!.slug}.${AppBrand.baseDomain})'
                                        : 'Lanjutkan pembuatan toko pertamamu.'),
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('buyer_account.open_merchant'),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.secondary,
                        foregroundColor: context.colors.onSecondary,
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(
                        user == null
                            ? 'Buat Toko Gratis / Masuk'
                            : (user.store != null
                                  ? 'Masuk ke Mode Pemilik Toko'
                                  : 'Buat Toko Sekarang'),
                      ),
                      onPressed: () async {
                        await ref
                            .read(appModeControllerProvider.notifier)
                            .setMode(AppMode.merchant);
                        if (!context.mounted) return;
                        if (user == null) {
                          context.go(AppRoutes.login);
                        } else if (user.store == null) {
                          context.go(AppRoutes.merchantOnboarding);
                        } else {
                          context.go(AppRoutes.merchantDashboard);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            key: const Key('buyer_account.settings'),
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Pengaturan'),
            subtitle: const Text('Tema aplikasi & info lingkungan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}
