import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/validators.dart';
import '../../../core/router/app_routes.dart';
import '../data/auth_repository.dart';
import 'sign_in_controller.dart';

/// Satu layar Sign in untuk seluruh Penonton: alamat email wajib dan
/// Nama tampilan opsional. Kode OTP dikirim ke email, lalu diverifikasi di
/// layar berikutnya — satu alur Sign in saja.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _displayName = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Controller app-scoped: bersihkan status percobaan sebelumnya supaya
    // error basi tidak tampil saat layar dibuka lagi. Ditunda ke frame
    // berikutnya — Riverpod melarang mengubah provider saat initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(signInControllerProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _displayName.dispose();
    super.dispose();
  }

  /// Data Sign in dari isian form. Nama kosong dibuang, bukan dikirim sebagai
  /// string kosong — permintaan OTP lalu hanya membawa email.
  SignInChallenge get _challenge {
    final name = _displayName.text.trim();
    return SignInChallenge(
      email: _email.text.trim(),
      displayName: name.isEmpty ? null : name,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(signInControllerProvider.notifier).submit(_challenge);
  }

  /// Kegagalan form hanya menghasilkan [SignInApiFailure]; kegagalan
  /// verifikasi memakai pesan spesifik di layar verifikasi.
  String _submitError(SignInFailure failure, AppLocalizations l10n) =>
      switch (failure) {
        SignInApiFailure(:final kind) => apiErrorText(kind, l10n),
        _ => apiErrorText(ApiExceptionKind.request, l10n),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(signInControllerProvider);
    final submitting = state is SignInSubmitting;

    // OTP terkirim → buka layar verifikasi membawa data Sign in yang sama
    // (push agar Penonton masih bisa kembali memperbaiki isian form).
    ref.listen<SignInState>(signInControllerProvider, (previous, next) {
      if (next is SignInSubmitted) {
        context.push(AppRoutes.signInVerify, extra: next.challenge);
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.signInSubtitle,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('signInEmailField'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.signInEmailLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    validateEmail(value, l10n.signInEmailInvalid),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('signInDisplayNameField'),
                controller: _displayName,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                // Aturan batas sama satu sumber dengan layar Profil:
                // kosong tetap valid, non-kosong harus 3–50 karakter.
                validator: (value) => validateDisplayName(
                  value,
                  l10n.profileNameInvalid,
                  l10n.profileNameTooLong,
                ),
                decoration: InputDecoration(
                  labelText: l10n.signInDisplayNameLabel,
                  hintText: l10n.signInDisplayNameHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                // Loading dilarang ganda-klik (story 41).
                onPressed: submitting ? null : _submit,
                child: Text(
                  submitting ? l10n.signInSubmitting : l10n.signInSubmit,
                ),
              ),
              if (state is SignInFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ErrorMessage(_submitError(state.failure, l10n)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
