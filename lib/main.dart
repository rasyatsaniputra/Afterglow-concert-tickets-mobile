import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bahasa tersimpan dipulihkan sebelum frame pertama — tidak ada kedip ID.
  // Restore dijaga terhadap kegagalan storage (keystore korup): fallback
  // bahasa default Indonesia, runApp tidak pernah digagalkan oleh read.
  final container = ProviderContainer();
  await container.read(localeControllerProvider.notifier).restore();
  // Tema tersimpan (sistem/terang/gelap, redesign-07) juga dipulihkan
  // sebelum frame pertama; kegagalan storage tidak menghentikan boot.
  await container.read(themeControllerProvider.notifier).restore();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const AfterglowApp(),
    ),
  );
}

class AfterglowApp extends ConsumerWidget {
  const AfterglowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      routerConfig: router,
      // Indonesia default; English via toggle manual (keputusan R3 bagian 01).
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Light + dark tersedia keduanya (story 38); pilihan sistem/terang/
      // gelap dari Profil (redesign-07) — palet final Afterglow terpusat di
      // core/theme/app_theme.dart (bagian 02).
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
    );
  }
}
