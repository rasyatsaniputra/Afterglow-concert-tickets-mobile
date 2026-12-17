import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/afterglow_wordmark.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/test_app.dart';

/// Adapter yang tidak pernah terpakai — sesi dibaca dari token store
/// (memori) tanpa request HTTP.
FakeHttpAdapter _unusedAdapter() =>
    FakeHttpAdapter(200, {'message': 'tidak dipakai'});

/// Splash redesign-07 (rujukan `00-splash-loader.png`): wordmark asli +
/// shimmer bertahap + spotlight + progress bar 2px magenta, tanpa teks
/// loading. Logika pintu masuk sesi diuji dua arah (tanpa sesi → Sign in,
/// dengan sesi → Katalog).
void main() {
  testWidgets('splash: wordmark, shimmer, dan progress bar 2px tanpa teks '
      'loading', (tester) async {
    await pumpAfterglowApp(
      tester,
      adapter: _unusedAdapter(),
      tokenStore: MemoryTokenStore(),
    );

    expect(find.byType(AfterglowWordmark), findsOneWidget);
    // Shimmer aktif di frame awal — wordmark belum menyala penuh.
    expect(find.byType(ShaderMask), findsOneWidget);

    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.minHeight, 2);
    // Tanpa teks loading / spinner bundar lama.
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('tanpa sesi tersimpan: splash membuka Sign in', (tester) async {
    await pumpAfterglowApp(
      tester,
      adapter: _unusedAdapter(),
      tokenStore: MemoryTokenStore(),
    );

    // Durasi splash 1200ms habis → pembacaan sesi (null) selesai → Sign in.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signInEmailField')), findsOneWidget);
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('dengan sesi tersimpan: splash membuka Katalog', (tester) async {
    await pumpAfterglowApp(
      tester,
      adapter: FakeHttpAdapter.queue([
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]),
      tokenStore: MemoryTokenStore(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      ),
    );

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
    expect(find.byKey(const Key('signInEmailField')), findsNothing);
  });
}
