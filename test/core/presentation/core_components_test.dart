import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/entrance_fade.dart';
import 'package:afterglow_mobile/core/presentation/eyebrow_label.dart';
import 'package:afterglow_mobile/core/presentation/status_pill.dart';
import 'package:afterglow_mobile/core/presentation/ticket_stub_card.dart';
import 'package:afterglow_mobile/core/presentation/watermark_title.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';

/// Komponen inti redesign-01: perilaku di seam tema terpusat
/// (`app_theme.dart`) — eyebrow mono, watermark display non-semantik,
/// pil status berperan tema, dan kartu stub ber-notch dari parameter.
void main() {
  Finder circleFinder() => find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        (widget.decoration as BoxDecoration?)?.shape == BoxShape.circle,
  );

  testWidgets('EyebrowLabel huruf kapital mono; WatermarkTitle display', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Column(
            children: [
              EyebrowLabel('Katalog resmi'),
              WatermarkTitle('TOUR 2026'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('KATALOG RESMI'), findsOneWidget);
    final eyebrow = tester.widget<Text>(find.text('KATALOG RESMI'));
    expect(eyebrow.style?.fontFamily, 'JetBrains Mono');

    final watermark = tester.widget<Text>(find.text('TOUR 2026'));
    expect(watermark.style?.fontFamily, 'Anton');
    expect(
      find.ancestor(
        of: find.text('TOUR 2026'),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });

  testWidgets('StatusPill menampilkan label dengan varian tema', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: StatusPill(label: 'Aktif', variant: StatusPillVariant.success),
        ),
      ),
    );

    expect(find.text('Aktif'), findsOneWidget);
    expect(find.byType(StatusPill), findsOneWidget);
  });

  testWidgets('TicketStubCard: notch tampil/hilang lewat parameter', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TicketStubCard(child: Text('isi tiket'))),
      ),
    );
    expect(find.text('isi tiket'), findsOneWidget);
    expect(circleFinder(), findsNWidgets(2));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TicketStubCard(showNotches: false, child: Text('isi tiket')),
        ),
      ),
    );
    expect(circleFinder(), findsNothing);
  });

  testWidgets('EntranceFade: anak tampil penuh setelah animasi selesai', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EntranceFade(index: 2, child: Text('kartu'))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('kartu'), findsOneWidget);
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, 1);
  });

  testWidgets('TicketStubCard: onTap memicu callback lewat InkWell', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TicketStubCard(
            onTap: () => taps++,
            child: const Text('isi tiket'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('isi tiket'));
    await tester.pump();

    expect(taps, 1);
  });
}
