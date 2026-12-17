import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/catalog/presentation/catalog_event_card.dart';
import 'package:afterglow_mobile/features/catalog/presentation/catalog_screen.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/test_app.dart';

/// Alur tab katalog (tiket 06) lewat router + seam HTTP nyata: daftar event
/// berposter, statistik, pencarian, filter, serta state loading/error/kosong.
void main() {
  MemoryTokenStore signedInStore() =>
      MemoryTokenStore(accessToken: 'access-1', refreshToken: 'refresh-1');

  testWidgets('menampilkan event berposter, venue, dan statistik platform', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
    expect(find.text('Gelora Bung Karno Stadium, Jakarta'), findsOneWidget);
    // Kartu vertikal (redesign-10): badge organizer + baris tanggal · kota
    // di atas judul; organizer & kota berasal dari field baru mapping.
    expect(find.text('Soundtix Live'), findsOneWidget);
    expect(find.textContaining('Desember 2026 · Jakarta'), findsOneWidget);
    // Skeleton tanggal kartu katalog = bulan penuh, sama dengan detail
    // event (issue 09) — bukan bulan numerik/singkat.
    expect(find.textContaining('Desember 2026'), findsOneWidget);
    // Hero ringkas + stats inline satu baris mono menggantikan kartu
    // statistik 4-tile (redesign-10).
    expect(find.text('KATALOG RESMI // JADWAL TUR'), findsOneWidget);
    expect(find.text('Jadwal & Tiket Konser'), findsOneWidget);
    expect(find.textContaining('SHOWS LIVE 12'), findsOneWidget);
    expect(find.textContaining('KOTA 7'), findsOneWidget);
    expect(find.text('Statistik platform'), findsNothing);
    // Poster 3:4 lebar penuh + blok harga mulai + CTA checkout.
    expect(find.byType(AspectRatio), findsOneWidget);
    expect(find.text('MULAI DARI'), findsOneWidget);
    expect(find.text('Rp 350.000'), findsOneWidget);
    expect(find.byKey(const Key('catalogBuyButton_1')), findsOneWidget);
    // Poster kosong memakai placeholder, bukan kotak rusak.
    expect(find.byIcon(Icons.music_note), findsOneWidget);
  });

  testWidgets('mode EN: statistik & harga memakai pemisah ribuan yang sama dan '
      'kartu memakai bulan penuh (issue 09)', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
    ]);

    final container = await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    // Satu keputusan separator: angka statistik inline titik seperti
    // rupiah — tidak ada lagi `3,450` bersebelahan dengan `Rp 350.000`.
    expect(find.textContaining('SHOWS LIVE 12'), findsOneWidget);
    expect(find.text('3,450'), findsNothing);
    expect(find.text('Rp 350.000'), findsOneWidget);
    // Kartu katalog memakai bulan penuh dalam bahasa Inggris juga
    // (bukan singkatan "Dec") — issue 09.
    expect(find.textContaining('December'), findsOneWidget);
  });

  testWidgets('pencarian kata kunci mengirim q dan mengganti hasil', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(
        200,
        catalogEventsResponse([
          catalogEventJson(id: 2, name: 'Tulus: Tur 2026', posterUrl: null),
        ]),
      ),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    await tester.enterText(
      find.byKey(const Key('catalogSearchField')),
      'Tulus',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Tulus: Tur 2026'), findsOneWidget);
    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsNothing);
    expect(find.textContaining('SHOWS LIVE 12'), findsOneWidget);

    final searchRequest = adapter.requests.last;
    expect(Uri.parse(searchRequest.url).queryParameters['q'], 'Tulus');
  });

  testWidgets('header katalog menampilkan wordmark dan chip genre', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    // Redesign-09: katalog memakai varian wordmark AppHeader — tidak ada
    // lagi eyebrow / judul display / watermark collapse di slot appBar.
    expect(find.byKey(const Key('appHeaderWordmark')), findsOneWidget);
    expect(find.byKey(const Key('catalogGenreAllChip')), findsOneWidget);
    expect(
      find.byKey(const Key('catalogGenreChip_electronic')),
      findsOneWidget,
    );
  });

  testWidgets('chip genre lain tetap tampil sesudah memilih genre', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([
          catalogEventJson(id: 1, posterUrl: null),
          catalogEventJson(
            id: 2,
            name: 'Sunset Indie',
            genre: 'Indie',
            posterUrl: null,
          ),
        ]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(id: 1, posterUrl: null)]),
      ),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    expect(find.byKey(const Key('catalogGenreChip_indie')), findsOneWidget);

    await tester.tap(find.byKey(const Key('catalogGenreChip_electronic')));
    await tester.pumpAndSettle();

    // Hasil terfilter hanya berisi Electronic, tetapi chip Indie dari
    // cache layar tidak boleh lenyap (temuan review redesign-01).
    expect(find.byKey(const Key('catalogGenreChip_indie')), findsOneWidget);
    expect(find.text('Sunset Indie'), findsNothing);
    final params = Uri.parse(adapter.requests.last.url).queryParameters;
    expect(params['genre'], 'Electronic');
  });

  testWidgets('filter kota, genre, dan urutan diterapkan ke permintaan', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(200, catalogEventsResponse([])),
      FakeResponse(200, catalogEventsResponse([])),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    await tester.tap(find.byKey(const Key('catalogFilterButton')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('catalogCityField')),
      'Bandung',
    );
    await tester.tap(find.byKey(const Key('catalogSortField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terbaru').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('catalogApplyFiltersButton')));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada konser'), findsOneWidget);
    // Stats inline hero tetap tampil walau hasil filter kosong.
    expect(find.textContaining('SHOWS LIVE 12'), findsOneWidget);

    final params = Uri.parse(adapter.requests.last.url).queryParameters;
    expect(params['city'], 'Bandung');
    expect(params['genre'], isNull);
    expect(params['sort'], 'terbaru');

    // Genre kini lewat chip bernomor (redesign-01): nilainya persis genre
    // event pada hasil katalog, dan kota/urutan aktif tetap dibawa.
    await tester.tap(find.byKey(const Key('catalogGenreChip_electronic')));
    await tester.pumpAndSettle();

    final genreParams = Uri.parse(adapter.requests.last.url).queryParameters;
    expect(genreParams['genre'], 'Electronic');
    expect(genreParams['city'], 'Bandung');
    expect(genreParams['sort'], 'terbaru');
  });

  testWidgets('hasil kosong menampilkan empty state dan tombol reset', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, catalogEventsResponse([])),
      FakeResponse(200, catalogStatsResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    expect(find.text('Belum ada konser'), findsOneWidget);
    expect(find.textContaining('SHOWS LIVE 12'), findsOneWidget);
    expect(find.byKey(const Key('catalogEmptyResetButton')), findsNothing);
  });

  testWidgets('server tidak terjangkau: pesan jelas + tombol coba lagi', (
    tester,
  ) async {
    await pumpAfterglowApp(
      tester,
      adapter: FakeHttpAdapter(-1, <String, Object?>{}),
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    expect(
      find.text('Server tidak terjangkau. Pastikan backend berjalan.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('catalogRetryButton')), findsOneWidget);
  });

  testWidgets('loading tampil selama permintaan pertama berjalan', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(
      200,
      catalogEventsResponse([catalogEventJson(posterUrl: null)]),
    )..gate = Completer<void>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CatalogScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    adapter.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
  });

  testWidgets('lebar layar ≥ 600dp: daftar beralih ke grid dua kolom', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([
          catalogEventJson(id: 1, posterUrl: null),
          catalogEventJson(
            id: 2,
            name: 'Tulus: Tur 2026',
            posterUrl: null,
          ),
        ]),
      ),
      FakeResponse(200, catalogStatsResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: signedInStore(),
      location: '/catalog',
    );

    // Mode grid: kedua kartu berdampingan dalam SliverGrid dua kolom.
    expect(find.byType(SliverGrid), findsOneWidget);
    expect(find.byType(CatalogEventCard), findsNWidgets(2));
    expect(find.text('Tulus: Tur 2026'), findsOneWidget);
  });
}
