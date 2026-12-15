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

import 'fake_http_adapter.dart';
import 'memory_locale_store.dart';
import 'memory_token_store.dart';

/// Menyiapkan aplikasi penuh (router nyata + i18n) di atas provider yang
/// dioverride dengan adapter palsu + token store memori — pola seam HTTP
/// (tiket 02): repository, provider, dan widget ikut ter-exercise tanpa
/// backend hidup.
///
/// [location] (mis. `/sign-in`) dibuka segera setelah pump pertama agar
/// test tidak menunggu splash screen; [extra] meneruskan argumen route.
/// Bahasa mulai dari Indonesia (bisa diset lewat [localeStore]); toggle
/// diuji reaktif seperti aplikasi produksi.
Future<ProviderContainer> pumpAfterglowApp(
  WidgetTester tester, {
  required FakeHttpAdapter adapter,
  TokenStore? tokenStore,
  String location = '/',
  Object? extra,
  LocaleStore? localeStore,
  ThemeMode? themeMode,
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
    ],
  );
  addTearDown(container.dispose);
  await container.read(localeControllerProvider.notifier).restore();

  final router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // Consumer mengikuti pola AfterglowApp: locale dibaca reaktif supaya
      // toggle langsung merender ulang seluruh aplikasi.
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          routerConfig: router,
          locale: ref.watch(localeControllerProvider),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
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
