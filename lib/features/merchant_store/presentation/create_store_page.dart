import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_antigravity_starter_pack/app/router/app_routes.dart';
import 'package:flutter_antigravity_starter_pack/app/theme/app_tokens.dart';
import 'package:flutter_antigravity_starter_pack/core/extensions/context_extensions.dart';
import 'package:flutter_antigravity_starter_pack/features/auth/application/auth_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/application/create_store_controller.dart';
import 'package:flutter_antigravity_starter_pack/features/merchant_store/application/create_store_state.dart';

class CreateStorePage extends ConsumerStatefulWidget {
  const CreateStorePage({super.key});

  @override
  ConsumerState<CreateStorePage> createState() => _CreateStorePageState();
}

class _CreateStorePageState extends ConsumerState<CreateStorePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final store = await ref
        .read(createStoreControllerProvider.notifier)
        .submit(
          name: _nameController.text,
          slug: _slugController.text,
          whatsapp: _whatsappController.text,
          address: _addressController.text,
          description: _descriptionController.text,
        );
    if (!mounted) return;

    if (store != null) {
      context.showSnackBar('Toko "${store.name}" berhasil dibuat!');
      context.go(AppRoutes.merchantDashboard);
    } else {
      final err = ref.read(createStoreControllerProvider).submitError;
      if (err != null) {
        context.showSnackBar(err, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createStoreControllerProvider);
    final isSubmitting = state.isSubmitting;
    final canSubmit =
        !isSubmitting &&
        state.subdomainStatus != SubdomainStatus.checking &&
        state.subdomainStatus != SubdomainStatus.invalidFormat &&
        state.subdomainStatus != SubdomainStatus.unavailable;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Toko Pertamamu'),
        actions: [
          TextButton(
            onPressed: isSubmitting
                ? null
                : () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) {
                      context.go(AppRoutes.buyerExplore);
                    }
                  },
            child: const Text('Keluar'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Siapkan Identitas Toko Online Kamu',
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Pilih subdomain unik untuk alamat etalase tokomu. Gratis trial 7 hari penuh.',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      key: const Key('create_store.name'),
                      controller: _nameController,
                      enabled: !isSubmitting,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama Toko',
                        hintText: 'Contoh: Toko Berkah Jaya',
                        prefixIcon: Icon(Icons.store_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Nama toko wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('create_store.slug'),
                      controller: _slugController,
                      enabled: !isSubmitting,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      onChanged: (value) => ref
                          .read(createStoreControllerProvider.notifier)
                          .onSubdomainChanged(value),
                      decoration: InputDecoration(
                        labelText: 'Subdomain Toko',
                        hintText: 'dapur-kue-sari',
                        suffixText: '.${AppBrand.baseDomain}',
                        prefixIcon: const Icon(Icons.language_outlined),
                        suffixIcon: _SubdomainStatusIcon(
                          status: state.subdomainStatus,
                        ),
                      ),
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Subdomain wajib diisi.';
                        }
                        if (state.subdomainStatus ==
                            SubdomainStatus.invalidFormat) {
                          return state.subdomainMessage;
                        }
                        if (state.subdomainStatus ==
                            SubdomainStatus.unavailable) {
                          return state.subdomainMessage ??
                              'Subdomain tidak tersedia.';
                        }
                        return null;
                      },
                    ),
                    if (state.slug.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.secondary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 16,
                              color: context.colors.onSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'https://${state.slug}.${AppBrand.baseDomain}',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (state.subdomainMessage != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _SubdomainHelperText(
                        status: state.subdomainStatus,
                        message: state.subdomainMessage!,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('create_store.whatsapp'),
                      controller: _whatsappController,
                      enabled: !isSubmitting,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp Toko',
                        hintText: '081234567890',
                        prefixIcon: Icon(Icons.chat_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(
                          RegExp(r'\D'),
                          '',
                        );
                        if (digits.length < 9) {
                          return 'Masukkan nomor WhatsApp yang valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('create_store.address'),
                      controller: _addressController,
                      enabled: !isSubmitting,
                      maxLines: 2,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Toko (Opsional)',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('create_store.description'),
                      controller: _descriptionController,
                      enabled: !isSubmitting,
                      maxLines: 2,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Singkat (Opsional)',
                        prefixIcon: Icon(Icons.description_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      key: const Key('create_store.submit'),
                      onPressed: canSubmit ? _submit : null,
                      child: isSubmitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Buat Toko Sekarang'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubdomainStatusIcon extends StatelessWidget {
  const _SubdomainStatusIcon({required this.status});

  final SubdomainStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      SubdomainStatus.checking => const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      SubdomainStatus.available => Icon(
        Icons.check_circle,
        color: context.colors.primary,
      ),
      SubdomainStatus.invalidFormat ||
      SubdomainStatus.unavailable ||
      SubdomainStatus.error => Icon(
        Icons.error_outline,
        color: context.colors.error,
      ),
      SubdomainStatus.idle => const SizedBox.shrink(),
    };
  }
}

class _SubdomainHelperText extends StatelessWidget {
  const _SubdomainHelperText({required this.status, required this.message});

  final SubdomainStatus status;
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      SubdomainStatus.available => context.colors.primary,
      SubdomainStatus.invalidFormat ||
      SubdomainStatus.unavailable ||
      SubdomainStatus.error => context.colors.error,
      SubdomainStatus.idle ||
      SubdomainStatus.checking => context.colors.onSurfaceVariant,
    };
    return Text(
      message,
      style: context.textTheme.bodySmall?.copyWith(color: color),
    );
  }
}
