import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// [FlutterSecureStorage] palsu di memori untuk menguji [SecureTokenStore]
/// dan [SecureLocaleStore] tanpa plugin native — menyimpan pasangan key/value
/// dan bisa disuruh gagal baca/tulis per key (kasus keystore korup).
class FakeSecureStorage extends FlutterSecureStorage {
  FakeSecureStorage({
    this.failReads = false,
    Set<String> failWriteKeys = const {},
  }) : _failWriteKeys = {...failWriteKeys};

  final Map<String, String> values = {};
  final Set<String> _failWriteKeys;
  final List<String> writeOrder = [];

  bool failReads;

  /// Kunci yang tulisannya melempar exception — bisa ditambah saat test
  /// berjalan untuk mensimulasikan kegagalan di tulis kedua.
  Set<String> get failWriteKeys => _failWriteKeys;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writeOrder.add(key);
    if (_failWriteKeys.contains(key)) {
      throw PlatformException(
        code: 'keystore_corrupt',
        message: 'penulisan gagal (emulasi keystore korup)',
      );
    }
    if (value == null) {
      values.remove(key);
      return;
    }
    values[key] = value;
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failReads) {
      throw PlatformException(
        code: 'keystore_corrupt',
        message: 'pembacaan gagal (emulasi keystore korup)',
      );
    }
    return values[key];
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }
}
