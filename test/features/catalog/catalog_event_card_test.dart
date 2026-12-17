import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/features/catalog/data/catalog_event.dart';
import 'package:afterglow_mobile/features/catalog/presentation/catalog_event_card.dart';
import 'package:afterglow_mobile/features/catalog/presentation/sold_out_badge.dart';

/// Storyboard kartu event vertikal (redesign-10): struktur ala web pada
/// ketiga mode layout — list, grid, carousel — tanpa HTTP; kartu dipompa
/// langsung sebagai komponen dengan model buatan.
void main() {
  CatalogEvent event({
    String? city = 'Jakarta',
    String? organizationName = 'Soundtix Live',
    String? genre = 'Electronic',
    bool soldOut = false,
  }) =>
      CatalogEvent(
        id: '1',
        name: 'Soundtix Fest 2026: The Grand Stage',
        venue: 'Gelora Bung Karno Stadium, Jakarta',
        city: city,
        organizationName: organizationName,
        genre: genre,
        startsAt: DateTime.parse('2026-12-30T19:00:00.000Z'),
        minPrice: 350000,
        soldOut: soldOut,
      );

  Future<void> pumpCard(
    WidgetTester tester, {
    required Widget child,
    Brightness brightness = Brightness.dark,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark
            ? AppTheme.dark
            : AppTheme.light,
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mode list: poster 3:4, badge genre, blok teks, harga + CTA', (
    tester,
  ) async {
    await pumpCard(
      tester,
      child: CatalogEventCard(event: event(), entranceIndex: 0),
    );

    // Poster selalu rasio tetap 3:4 dengan BoxFit.cover.
    final poster = tester.widget<AspectRatio>(find.byType(AspectRatio));
    expect(poster.aspectRatio, 3 / 4);
    expect(find.byType(CatalogEventCard), findsOneWidget);
    // Badge genre menempel di atas poster; organizer jadi badge teks.
    expect(find.byType(SoldOutBadge), findsNothing);
    expect(find.text('Electronic'), findsOneWidget);
    expect(find.text('Soundtix Live'), findsOneWidget);
    // Hari bisa bergeser mengikuti timezone lokal test; bulan + kota
    // adalah bagian stabil dari baris metadata.
    expect(find.textContaining('Desember 2026 · Jakarta'), findsOneWidget);
    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
    expect(find.text('Gelora Bung Karno Stadium, Jakarta'), findsOneWidget);
    // Hairline pemisah + label harga mulai + CTA dengan key lama.
    expect(find.byType(Divider), findsOneWidget);
    expect(find.text('MULAI DARI'), findsOneWidget);
    expect(find.text('Rp 350.000'), findsOneWidget);
    expect(find.byKey(const Key('catalogBuyButton_1')), findsOneWidget);
    // Tanpa heart dan tanpa bar persentase terjual (redesign-10).
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('mode grid & carousel: struktur kartu sama, tinggi mengisi slot', (
    tester,
  ) async {
    final events = [
      event(),
      event(
        organizationName: null,
        genre: null,
        city: null,
      ),
    ];

    // Grid dua kolom dengan tinggi tile dihitung dari helper layout.
    await pumpCard(
      tester,
      child: SizedBox(
        width: 800,
        height: 2 * catalogEventGridTileExtent(394) + 12,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: catalogEventGridTileExtent(394),
          ),
          itemCount: events.length,
          itemBuilder: (context, index) => CatalogEventCard(
            event: events[index],
            layout: CatalogEventCardLayout.grid,
            entranceIndex: index,
          ),
        ),
      ),
    );

    expect(find.byType(CatalogEventCard), findsNWidgets(2));
    final gridPoster = tester.widget<AspectRatio>(
      find.byType(AspectRatio).first,
    );
    expect(gridPoster.aspectRatio, 3 / 4);
    // Kartu tanpa organizer/kota tetap utuh: tanggal saja tanpa pemisah.
    expect(find.textContaining('Desember 2026'), findsWidgets);

    // Carousel: lebar kartu 75–85% viewport, kartu berikutnya terpeek.
    await pumpCard(
      tester,
      child: SizedBox(
        width: 800,
        height: catalogEventGridTileExtent(
          catalogEventCarouselWidth(800),
        ),
        child: CatalogEventCardCarousel(events: events),
      ),
    );

    expect(find.byType(CatalogEventCard), findsAtLeastNWidgets(1));
    final carouselCard = tester.widget<CatalogEventCard>(
      find.byType(CatalogEventCard).first,
    );
    expect(carouselCard.layout, CatalogEventCardLayout.carousel);
    // Peek geometry: lebar kartu 80% viewport 800dp — kartu berikutnya
    // terlihat sebagian di tepi kanan (rentang 75–85%).
    final cardSize = tester.getSize(find.byType(CatalogEventCard).first);
    expect(cardSize.width, closeTo(640, 0.5));
  });

  testWidgets('sold out: badge di atas poster dan CTA disembunyikan', (
    tester,
  ) async {
    await pumpCard(
      tester,
      child: CatalogEventCard(event: event(soldOut: true)),
    );

    expect(find.byType(SoldOutBadge), findsOneWidget);
    expect(find.text('Tiket habis'), findsOneWidget);
    expect(find.byKey(const Key('catalogBuyButton_1')), findsNothing);
    // Genre tidak ikut tampil dua badge sekaligus.
    expect(find.text('Electronic'), findsNothing);
  });

  testWidgets('slot action tampil di sudut poster (pola hapus bookmark)', (
    tester,
  ) async {
    await pumpCard(
      tester,
      child: CatalogEventCard(
        event: event(),
        action: IconButton(
          key: const Key('bookmarkRemove-1'),
          icon: const Icon(Icons.bookmark_remove_outlined),
          onPressed: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('bookmarkRemove-1')), findsOneWidget);
    // Slot action berada di atas poster (offset vertikal kecil), bukan
    // di blok teks bawah.
    final posterTop = tester.getTopLeft(find.byType(AspectRatio)).dy;
    final actionTop = tester
        .getTopLeft(find.byKey(const Key('bookmarkRemove-1')))
        .dy;
    expect(actionTop - posterTop, lessThan(48));
  });

  testWidgets('harga kosong memakai teks belum tersedia, dua tema konsisten', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await pumpCard(
        tester,
        child: CatalogEventCard(
          event: event(organizationName: null).copyWith(minPrice: 0),
        ),
        brightness: brightness,
      );

      expect(find.text('Harga belum tersedia'), findsOneWidget);
      expect(find.text('MULAI DARI'), findsNothing);
      expect(find.byKey(const Key('catalogBuyButton_1')), findsOneWidget);
    }
  });
}
