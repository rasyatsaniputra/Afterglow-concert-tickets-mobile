import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/theme/theme_provider.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_locale_store.dart';
import '../../support/memory_theme_mode_store.dart';
import '../../support/memory_token_store.dart';
import '../../support/profile_fixtures.dart';
import '../../support/test_app.dart';

/// Pengaturan tema (redesign-07): segmented sistem/terang/gelap di layar
/// Profil langsung mengubah `MaterialApp.themeMode` dan pilihannya
/// dipersistenkan di seam storage — pola yang sama dengan test bahasa.
void main() {
  Future<(ProviderContainer, MemoryThemeModeStore)> pumpProfile(
    WidgetTester tester, {
    MemoryThemeModeStore? themeModeStore,
  }) async {
    final store = themeModeStore ?? MemoryThemeModeStore();
    final container = await pumpAfterglowApp(
      tester,
      adapter: FakeHttpAdapter(200, profileResponse()),
      tokenStore: MemoryTokenStore(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      ),
      location: '/profile',
      localeStore: MemoryLocaleStore(),
      themeModeStore: store,
    );
    return (container, store);
  }

  Future<void> tapTheme(WidgetTester tester, String key) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('pilih Gelap: tema langsung gelap dan tersimpan', (tester) async {
    final (container, store) = await pumpProfile(tester);
    expect(
      Theme.of(tester.element(find.text('Profil').first)).brightness,
      Brightness.light,
      reason: 'default sistem di test environment adalah terang',
    );

    await tapTheme(tester, 'themeOptionDark');

    expect(container.read(themeControllerProvider), ThemeMode.dark);
    expect(store.themeModeValue, 'dark');
    expect(
      Theme.of(tester.element(find.text('Profil').first)).brightness,
      Brightness.dark,
    );
  });

  testWidgets('pilih Terang saat default gelap: tema langsung terang', (
    tester,
  ) async {
    final (container, store) = await pumpProfile(tester);

    await tapTheme(tester, 'themeOptionLight');

    expect(container.read(themeControllerProvider), ThemeMode.light);
    expect(store.themeModeValue, 'light');
    expect(
      Theme.of(tester.element(find.text('Profil').first)).brightness,
      Brightness.light,
    );
  });

  testWidgets('tema tersimpan dipakai saat aplikasi dibuka ulang', (
    tester,
  ) async {
    final store = MemoryThemeModeStore();
    await store.writeThemeMode('dark');

    final (container, _) = await pumpProfile(tester, themeModeStore: store);

    expect(container.read(themeControllerProvider), ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Profil').first)).brightness,
      Brightness.dark,
    );
    expect(find.text('Edit profil'), findsOneWidget);
  });
}
