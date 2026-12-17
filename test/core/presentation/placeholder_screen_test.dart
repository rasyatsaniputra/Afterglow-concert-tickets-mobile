import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/presentation/gradient_cta.dart';
import 'package:afterglow_mobile/core/presentation/placeholder_screen.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';

/// Template empty/error state redesign-07 (`PlaceholderScreen`): eyebrow
/// mono + judul display + CTA gradien + text-button sekunder diuji di seam
/// tema terpusat, pola yang sama dengan `core_components_test`.
void main() {
  Future<void> pumpContent(
    WidgetTester tester, {
    String? eyebrow,
    String? body,
    String? actionLabel,
    VoidCallback? onAction,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: PlaceholderContent(
              eyebrow: eyebrow,
              title: 'Belum ada event',
              body: body,
              actionLabel: actionLabel,
              onAction: onAction,
              secondaryLabel: secondaryLabel,
              onSecondary: onSecondary,
              compact: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('eyebrow mono kapital + judul display uppercase', (tester) async {
    await pumpContent(tester, eyebrow: 'Event tersimpan // Kosong');

    expect(find.text('EVENT TERSIMPAN // KOSONG'), findsOneWidget);
    final eyebrow = tester.widget<Text>(find.text('EVENT TERSIMPAN // KOSONG'));
    expect(eyebrow.style?.fontFamily, 'JetBrains Mono');

    expect(find.text('BELUM ADA EVENT'), findsOneWidget);
    final title = tester.widget<Text>(find.text('BELUM ADA EVENT'));
    expect(title.style?.fontFamily, 'Anton');
  });

  testWidgets('CTA gradien dan text-button sekunder memicu callback', (
    tester,
  ) async {
    var actionTaps = 0;
    var secondaryTaps = 0;
    await pumpContent(
      tester,
      eyebrow: 'Eyebrow',
      body: 'Penjelas kosong.',
      actionLabel: 'Jelajahi katalog',
      onAction: () => actionTaps++,
      secondaryLabel: 'Coba lagi',
      onSecondary: () => secondaryTaps++,
    );

    await tester.tap(find.text('Jelajahi katalog'));
    await tester.pump();
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();

    expect(actionTaps, 1);
    expect(secondaryTaps, 1);
  });

  testWidgets('bagian opsional hilang tanpa error: judul saja', (tester) async {
    await pumpContent(tester);

    expect(find.text('BELUM ADA EVENT'), findsOneWidget);
    expect(find.byType(GradientCta), findsNothing);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('PlaceholderScreen: AppBar judul + template + tanpa body', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PlaceholderScreen(title: 'Pemesanan'),
      ),
    );
    await tester.pumpAndSettle();

    // App bar memakai judul apa adanya; template menampilkannya uppercase
    // sebagai judul display.
    expect(find.text('Pemesanan'), findsOneWidget);
    expect(find.text('PEMESANAN'), findsOneWidget);
    expect(find.text('INFORMASI // TIDAK TERSEDIA'), findsOneWidget);
    expect(
      find.text(
        'Modul ini akan hadir setelah fondasi dan modul '
        'sebelumnya selesai.',
      ),
      findsOneWidget,
    );
  });
}
