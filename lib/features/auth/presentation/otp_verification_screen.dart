import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/entrance_fade.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/router/app_routes.dart';
import '../data/auth_repository.dart';
import 'sign_in_controller.dart';

/// Durasi tunggu sebelum kirim ulang OTP — mengikuti gaya web
/// "KIRIM ULANG 60s" (redesign-06, adaptasi `03-otp-modal.png`).
const _resendSecondsTotal = 60;

/// Layar verifikasi OTP dari alur Sign in: Penonton memasukkan kode 6 digit
/// yang dikirim ke email. Data [SignInChallenge] dibawa sebagai argumen route
/// supaya kirim ulang memakai isian yang sama. Kirim ulang tersedia setelah
/// countdown 60 detik — cooldown mulai dari kode terkirim (masuk layar maupun
/// setelah kirim ulang), mengikuti modal web dan rate limit backend.
///
/// Redesign-06: enam kotak digit individual di atas satu field tersembunyi
/// (pola lokal, bukan paket baru) — ketikan mengalir antar kotak
/// (auto-advance), paste ditempel utuh, keyboard numeric; kotak aktif
/// ber-border magenta. Eyebrow langkah kedua "KODE TERKIRIM KE: …" dengan
/// "Ganti Email" sebagai text-button. Alur & validasi tidak berubah.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otp = TextEditingController();
  final _otpFocus = FocusNode();

  Timer? _resendTimer;
  var _resendIn = _resendSecondsTotal;

  @override
  void initState() {
    super.initState();
    // Controller app-scoped: bersihkan status percobaan sebelumnya supaya
    // error basi tidak menempel saat layar dibuka lagi. Ditunda ke frame
    // berikutnya — Riverpod melarang mengubah provider saat initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(signInControllerProvider.notifier).reset();
    });
    _startResendCountdown();
    _otpFocus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _otpFocus.removeListener(_onFocusChanged);
    _otpFocus.dispose();
    _otp.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  /// Setelah kirim ulang sukses, tunggu 60 detik lagi sebelum boleh
  /// meminta kode berikutnya.
  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendIn = _resendSecondsTotal);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _resendIn--);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  void _backToSignIn(BuildContext context) {
    // Layar ini dibuka lewat push dari form Sign in; bila masuk langsung
    // lewat URL tanpa tumpukan navigasi, ganti email berarti mulai ulang.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  /// Digit ke-i tampil bila sudah diketik; kotak setelah digit terakhir
  /// menjadi titik masuk berikutnya (efek auto-advance).
  Widget _otpBox(BuildContext context, int index) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = _otp.text;
    final digit = index < text.length ? text[index] : null;
    final isNext = index == min(text.length, _otpLength - 1);
    final active = _otpFocus.hasFocus && isNext;

    return Expanded(
      child: Container(
        height: 56,
        margin: EdgeInsets.only(right: index == _otpLength - 1 ? 0 : 8),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? scheme.primary : scheme.outlineVariant,
            width: active ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          digit ?? '',
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }

  static const _otpLength = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final args = GoRouterState.of(context).extra;

    // Route ini hanya sah bila dibuka dari alur Sign in (challenge terbawa).
    // Masuk langsung lewat URL menampilkan pesan jelas, bukan crash.
    if (args is! SignInChallenge) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.otpTitle.toUpperCase(),
                    style: theme.textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.otpMissingDraft,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => _backToSignIn(context),
                    child: Text(l10n.otpChangeEmail),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final state = ref.watch(signInControllerProvider);

    // Sukses → sesi tersimpan; masuk Home (Katalog). Kirim ulang sukses →
    // konfirmasi snackbar + countdown 60 detik dimulai ulang.
    ref.listen<SignInState>(signInControllerProvider, (previous, next) {
      if (next is SignInVerified) {
        context.go(AppRoutes.catalog);
      } else if (next is SignInResent) {
        _startResendCountdown();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.otpResent(args.email))));
      }
    });

    final busy = state is SignInVerifying || state is SignInResending;
    final resendLabel = switch (state) {
      SignInResending() => l10n.otpResending,
      _ =>
        _resendIn > 0
            ? l10n.otpResendCountdown(_resendIn)
            : l10n.otpResendReady,
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          child: EntranceFade(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EyebrowLabel(l10n.otpSentToEyebrow),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        args.email,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('otpChangeEmailButton'),
                      onPressed: busy ? null : () => _backToSignIn(context),
                      child: Text(l10n.otpChangeEmail),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Judul langkah kedua — dipertahankan sebagai headline.
                Text(
                  l10n.otpTitle.toUpperCase(),
                  style: theme.textTheme.displayMedium,
                ),
                const SizedBox(height: 32),
                EyebrowLabel(l10n.otpFieldLabel),
                const SizedBox(height: 8),
                SizedBox(
                  height: 56,
                  child: Stack(
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < _otpLength; i++)
                            _otpBox(context, i),
                        ],
                      ),
                      // Field tunggal tersembunyi menerima seluruh input:
                      // ketikan mengisi kotak berikutnya (auto-advance),
                      // paste 6 digit diterima utuh, keyboard numeric.
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          child: TextField(
                            key: const Key('otpField'),
                            controller: _otp,
                            focusNode: _otpFocus,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            maxLength: _otpLength,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            showCursor: false,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                              counterText: '',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state is SignInFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: ErrorMessage(_failureText(state.failure, l10n)),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('otpVerifyButton'),
                  // Hanya 6 digit yang bisa dikirim; loading dilarang
                  // ganda-klik.
                  onPressed: busy || _otp.text.length != _otpLength
                      ? null
                      : () => ref
                            .read(signInControllerProvider.notifier)
                            .verify(challenge: args, otp: _otp.text),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(busy ? l10n.otpVerifying : l10n.otpVerify),
                ),
                const SizedBox(height: 12),
                TextButton(
                  key: const Key('otpResendButton'),
                  onPressed: busy || _resendIn > 0
                      ? null
                      : () => ref
                            .read(signInControllerProvider.notifier)
                            .resend(challenge: args),
                  child: Text(
                    resendLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _failureText(SignInFailure failure, AppLocalizations l10n) =>
      switch (failure) {
        SignInWrongCode() => l10n.otpWrongCode,
        SignInTooManyAttempts() => l10n.otpTooManyAttempts,
        SignInApiFailure(:final kind) => apiErrorText(kind, l10n),
      };
}
