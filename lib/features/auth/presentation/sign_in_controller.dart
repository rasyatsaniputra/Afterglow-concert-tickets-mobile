import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';

/// Satu status untuk seluruh alur Sign in — form, OTP terkirim, verifikasi,
/// hingga Home. Satu bentuk untuk Penonton baru maupun yang sudah memiliki
/// Akun; tidak ada alur masuk terpisah.
sealed class SignInState {
  const SignInState();
}

final class SignInIdle extends SignInState {
  const SignInIdle();
}

final class SignInSubmitting extends SignInState {
  const SignInSubmitting();
}

/// OTP terkirim — layar menavigasi ke verifikasi membawa [challenge].
final class SignInSubmitted extends SignInState {
  const SignInSubmitted(this.challenge);

  final SignInChallenge challenge;
}

final class SignInVerifying extends SignInState {
  const SignInVerifying();
}

final class SignInResending extends SignInState {
  const SignInResending();
}

/// Kode OTP baru terkirim (kirim ulang berhasil).
final class SignInResent extends SignInState {
  const SignInResent();
}

/// Verifikasi sukses — token tersimpan dan sesi aplikasi aktif.
final class SignInVerified extends SignInState {
  const SignInVerified();
}

final class SignInFailed extends SignInState {
  const SignInFailed(this.failure);

  final SignInFailure failure;
}

/// Penyebab kegagalan; diterjemahkan ke pesan l10n di layar.
sealed class SignInFailure {
  const SignInFailure();
}

/// Kegagalan API — pesan generik per [ApiExceptionKind], tanpa perlakuan
/// khusus untuk status tertentu (termasuk 409).
final class SignInApiFailure extends SignInFailure {
  const SignInApiFailure(this.kind);

  final ApiExceptionKind kind;
}

/// Kode OTP salah atau kedaluwarsa.
final class SignInWrongCode extends SignInFailure {
  const SignInWrongCode();
}

/// Batas percobaan verifikasi tercapai (OpenAPI: maksimal 5 percobaan).
final class SignInTooManyAttempts extends SignInFailure {
  const SignInTooManyAttempts();
}

class SignInController extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInIdle();

  /// Membersihkan status percobaan sebelumnya; dipanggil saat layar dibuat
  /// agar error basi tidak menempel di kunjungan berikutnya.
  void reset() => state = const SignInIdle();

  /// Meminta OTP untuk [challenge]. API Soundtix passwordless: tidak ada
  /// password yang dikirim (lihat [SignInChallenge]).
  Future<void> submit(SignInChallenge challenge) async {
    state = const SignInSubmitting();
    try {
      await ref.read(authRepositoryProvider).requestOtp(challenge);
      state = SignInSubmitted(challenge);
    } on ApiException catch (e) {
      state = SignInFailed(SignInApiFailure(e.kind));
    } on Exception {
      state = const SignInFailed(SignInApiFailure(ApiExceptionKind.request));
    }
  }

  /// Memverifikasi kode OTP; sukses menyimpan token sesi lewat repository
  /// lalu menandai sesi aplikasi aktif (Sign in selesai).
  Future<void> verify({
    required SignInChallenge challenge,
    required String otp,
  }) async {
    state = const SignInVerifying();
    try {
      await ref.read(authRepositoryProvider).verifyOtp(challenge, otp: otp);
      await ref.read(sessionControllerProvider.notifier).markSignedIn();
      state = const SignInVerified();
    } on ApiException catch (e) {
      state = SignInFailed(_verifyFailureFor(e));
    } on Exception {
      // Bukan error HTTP — mis. secure storage gagal menyimpan token.
      // Tetap beri pesan agar layar tidak menggantung "Memverifikasi…".
      state = const SignInFailed(SignInApiFailure(ApiExceptionKind.request));
    }
  }

  /// Meminta ulang kode OTP memakai data Sign in yang sama. Tidak ada kode
  /// yang dinilai di sini — jangan pernah memakai pesan "kode salah".
  Future<void> resend({required SignInChallenge challenge}) async {
    state = const SignInResending();
    try {
      await ref.read(authRepositoryProvider).requestOtp(challenge);
      state = const SignInResent();
    } on ApiException catch (e) {
      state = SignInFailed(
        e.statusCode == 429
            ? const SignInTooManyAttempts()
            : SignInApiFailure(e.kind),
      );
    } on Exception {
      state = const SignInFailed(SignInApiFailure(ApiExceptionKind.request));
    }
  }

  /// Backend tidak mendokumentasikan status untuk OTP salah/kedaluwarsa;
  /// 400/401/422 adalah konvensi penolakan kode, 429 batas percobaan,
  /// sisanya mengikuti [ApiExceptionKind].
  SignInFailure _verifyFailureFor(ApiException e) {
    final status = e.statusCode;
    if (status == 429) return const SignInTooManyAttempts();
    const rejectedStatuses = {400, 401, 422};
    return status != null && rejectedStatuses.contains(status)
        ? const SignInWrongCode()
        : SignInApiFailure(e.kind);
  }
}

final signInControllerProvider =
    NotifierProvider<SignInController, SignInState>(SignInController.new);
