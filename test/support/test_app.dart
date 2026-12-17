import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/auth/token_store.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';
import 'package:afterglow_mobile/core/l10n/locale_store.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/core/router/app_router.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/core/theme/theme_mode_store.dart';
import 'package:afterglow_mobile/core/theme/theme_provider.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

import 'fake_http_adapter.dart';
import 'memory_locale_store.dart';
import 'memory_token_store.dart';
import 'memory_theme_mode_store.dart';

/// Menyiapkan aplikasi penuh (router nyata + i18n) di atas provider yang
/// dioverride dengan adapter palsu + token store memori — pola seam HTTP
/// (tiket 02): repository, provider, dan widget ikut ter-exercise tanpa
/// backend hidup.
///
/// [location] (mis. `/sign-in`) dibuka segera setelah pump pertama agar
/// test tidak menunggu splash screen; [extra] meneruskan argumen route.
/// Bahasa mulai dari Indonesia (bisa diset lewat [localeStore]); toggle
/// diuji reaktif seperti aplikasi produksi.
///
/// [themeMode] (redesign-07) menimpa controller tema lewat override
/// provider sehingga walkthrough dua tema tetap dipicu dari state yang
/// sama dengan aplikasi produksi.
Future<ProviderContainer> pumpAfterglowApp(
  WidgetTester tester, {
  required FakeHttpAdapter adapter,
  TokenStore? tokenStore,
  String location = '/',
  Object? extra,
  LocaleStore? localeStore,
  ThemeModeStore? themeModeStore,
  ThemeMode? themeMode,
  /// Launcher browser terinjeksi untuk test jalur Xendit — menggantikan
  /// produksi `launchUrl` sehingga walkthrough tidak membuka browser nyata.
  UrlLauncher? urlLauncher,
}) async {
  // Token store selalu ada dan dipakai dua-duanya (provider & ApiClient),
  // supaya wiring test konsisten dengan produksi (interseptor Bearer aktif).
  final store = tokenStore ?? MemoryTokenStore();

  final languageStore = localeStore ?? MemoryLocaleStore();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(store),
      apiClientProvider.overrideWithValue(
        ApiClient(adapter: adapter, tokenStore: store),
      ),
      localeStoreProvider.overrideWithValue(languageStore),
      themeModeStoreProvider.overrideWithValue(
        themeModeStore ?? MemoryThemeModeStore(),
      ),
      if (themeMode != null)
        themeControllerProvider.overrideWith(() => _FixedTheme(themeMode)),
      if (urlLauncher != null)
        orderActiveControllerProvider.overrideWith(
          () => OrderActiveController(urlLauncher: urlLauncher),
        ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(localeControllerProvider.notifier).restore();
  // Tema tersimpan dipulihkan seperti aplikasi produksi (redesign-07);
  // override tema tetap tetap aman karena store palsu di awal kosong.
  await container.read(themeControllerProvider.notifier).restore();

  final router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // Consumer mengikuti pola AfterglowApp: locale & themeMode dibaca
      // reaktif supaya toggle langsung merender ulang seluruh aplikasi.
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          routerConfig: router,
          locale: ref.watch(localeControllerProvider),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ref.watch(themeControllerProvider),
        ),
      ),
    ),
  );
  await tester.pump();
  if (location != '/') {
    router.go(location, extra: extra);
    await tester.pumpAndSettle();
  }
  return container;
}

/// Controller tema tetap untuk test yang butuh tema spesifik (walkthrough
/// dua tema) — state awal ditentukan lewat override `build`, bukan
/// storage, mengikuti cara `themeMode` dipakai sebelum redesign-07.
class _FixedTheme extends ThemeController {
  _FixedTheme(this._mode);

  final ThemeMode _mode;

  @override
  ThemeMode build() => _mode;
}
