import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bahasa tersimpan dipulihkan sebelum frame pertama — tidak ada kedip ID.
  // Restore dijaga terhadap kegagalan storage (keystore korup): fallback
  // bahasa default Indonesia, runApp tidak pernah digagalkan oleh read.
  final container = ProviderContainer();
  await container.read(localeControllerProvider.notifier).restore();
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

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      routerConfig: router,
      // Indonesia default; English via toggle manual (keputusan R3 bagian 01).
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Light + dark mengikuti setting perangkat (story 38); palet final
      // Afterglow terpusat di core/theme/app_theme.dart (bagian 02).
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
    );
  }
}
