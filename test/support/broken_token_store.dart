import 'dart:async';

import 'package:afterglow_mobile/core/auth/token_store.dart';

/// TokenStore yang seluruh operasinya melempar — emulasi keystore korup
/// (tiket 02 audit). Dipakai test ketahanan boot & baca sesi.
class BrokenTokenStore implements TokenStore {
  BrokenTokenStore([this.cause = 'keystore Android korup']);

  final String cause;

  @override
  Future<String?> readAccessToken() => throw Exception(cause);

  @override
  Future<String?> readRefreshToken() => throw Exception(cause);

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    throw Exception(cause);
  }

  @override
  Future<void> clear() async {
    throw Exception(cause);
  }
}
