import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../data/profile_repository.dart';
import '../data/account_profile.dart';

/// Status layar profil.
sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileReady extends ProfileState {
  const ProfileReady(this.profile);

  final AccountProfile profile;
}

/// Profil gagal dimuat — layar menampilkan pesan per [ApiExceptionKind]
/// beserta tombol coba lagi (story 40–41).
final class ProfileFailed extends ProfileState {
  const ProfileFailed(this.kind);

  final ApiExceptionKind kind;
}

class ProfileController extends Notifier<ProfileState> {
  var _requestId = 0;

  @override
  ProfileState build() {
    // Sesi berakhir dari jalur mana pun: kosongkan profil (issue 08) supaya
    // nama/email akun sebelumnya tidak tampil ke akun berikutnya. [logout]
    // tetap mengosongkan state-nya sendiri di `finally`.
    ref.listen<AsyncValue<bool>>(sessionControllerProvider, (previous, session) {
      // Hanya transisi Sign in → Sign out yang membersihkan; resolusi awal
      // sesi ke `false` bukan akhir sesi.
      if (previous?.value == true && session.value == false) {
        _resetForSessionEnd();
      }
    });
    return const ProfileLoading();
  }

  void _resetForSessionEnd() {
    _requestId++;
    state = const ProfileLoading();
  }

  /// Memuat profil dari server — dipanggil saat layar profil dibuka dan
  /// oleh tombol "coba lagi".
  Future<void> load() async {
    state = const ProfileLoading();
    await _fetch();
  }

  /// Menyimpan perubahan profil lalu mengganti state dengan data hasil
  /// baca ulang dari server. Mengembalikan [ApiExceptionKind] bila gagal
  /// (layar menampilkan pesan tanpa membuang data lama), atau null bila
  /// berhasil.
  Future<ApiExceptionKind?> save({
    required String displayName,
    String? noHp,
  }) async {
    final requestId = _requestId;
    try {
      final profile = await ref
          .read(profileRepositoryProvider)
          .updateProfile(displayName: displayName, noHp: noHp);
      if (!ref.mounted || requestId != _requestId) return null;
      state = ProfileReady(profile);
      return null;
    } on ApiException catch (e) {
      return e.kind;
    } on Exception {
      return ApiExceptionKind.request;
    }
  }

  /// Logout: cabut sesi di server (best-effort), hapus token lokal, lalu
  /// tandai sesi aplikasi berakhir. State dikosongkan supaya Sign in
  /// berikutnya tidak sempat menampilkan profil Penonton sebelumnya.
  ///
  /// `finally` memastikan tombol keluar tidak pernah menggantung: apa pun
  /// yang gagal di sisi server/storage, sesi aplikasi tetap diakhiri dan
  /// layar dapat kembali ke Sign in.
  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } on Object {
      // Sesi lokal sudah diusahakan dibersihkan oleh repository; jangan
      // menahan Penonton di layar profil karena kegagalan tersebut.
    } finally {
      await ref.read(sessionControllerProvider.notifier).markSignedOut();
      if (ref.mounted) state = const ProfileLoading();
    }
  }

  Future<void> _fetch() async {
    final requestId = ++_requestId;
    try {
      final profile = await ref.read(profileRepositoryProvider).fetchProfile();
      if (!ref.mounted || requestId != _requestId) return;
      state = ProfileReady(profile);
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      state = ProfileFailed(e.kind);
    } on Exception {
      // Bukan error HTTP (mis. bentuk respons aneh): tetap beri pesan agar
      // layar tidak menggantung di spinner (story 40).
      if (!ref.mounted || requestId != _requestId) return;
      state = const ProfileFailed(ApiExceptionKind.request);
    }
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileState>(ProfileController.new);
