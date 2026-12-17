import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/features/catalog/presentation/event_detail_screen.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/test_app.dart';

/// Launcher rute pengganti untuk test yang tidak menguji tombol rute —
/// mencegah `url_launcher` asli membuka aplikasi tujuan di host test.
Future<bool> _launchRouteForTest(Uri url) async => true;

/// Alur halaman detail event (tiket 07) lewat seam HTTP: detail lengkap,
/// kategori tiket read-only, profil organizer, tombol lanjut, serta state
/// loading/error. Navigasi diuji lewat router penuh dari tab katalog.
void main() {
  Future<void> pumpDetail(
    WidgetTester tester,
    FakeHttpAdapter adapter, {
    String eventId = '1',
    RouteLauncher? routeLauncher,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EventDetailScreen(
            eventId: eventId,
            routeLauncher: routeLauncher ?? _launchRouteForTest,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('menampilkan detail lengkap, kategori tiket, dan organizer', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(tester, adapter);

    expect(find.byKey(const Key('eventDetailPoster')), findsOneWidget);
    // Pill genre mengambang di hero untuk event yang belum habis.
    expect(find.text('Electronic'), findsOneWidget);
    // Judul display uppercase (redesign-05) — di bawah lipatan sesudah hero,
    // jadi asersi awal memakai skipOffstage: false.
    expect(
      find.text('SOUNDTIX FEST 2026: THE GRAND STAGE', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('KONSER MUSIK LIVE // RESMI', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('OKUPANSI 2%', skipOffstage: false), findsOneWidget);
    expect(
      find.byKey(const Key('eventDetailOccupancyBar'), skipOffstage: false),
      findsOneWidget,
    );

    // Tanggal mulai–selesai tampil dalam bahasa Indonesia.
    await scrollTo(tester, find.textContaining('Desember 2026'));
    expect(find.textContaining('Desember 2026'), findsOneWidget);

    await scrollTo(tester, find.text('Gelora Bung Karno Stadium, Jakarta'));
    expect(find.text('Gelora Bung Karno Stadium, Jakarta'), findsOneWidget);
    // Deskripsi sudah ter-build di cache sesudah venue — ensureVisible
    // (bukan scrollUntilVisible berurutan yang bermasalah dengan fling).
    await tester.ensureVisible(
      find.text(
        'Konser musik akbar persembahan siswa UKK Kelas 12.',
        skipOffstage: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Konser musik akbar persembahan siswa UKK Kelas 12.'),
      findsOneWidget,
    );
    // Artis kini tampil sebagai baris lineup per item di tab Line-up,
    // di bawah deskripsi (redesign-05).
    await tester.ensureVisible(find.text('Sheila on 7', skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('Sheila on 7'), findsOneWidget);
    expect(find.text('19:00'), findsOneWidget);
    expect(find.text('Open gate'), findsOneWidget);

    expect(find.text('Kategori tiket'), findsOneWidget);
    await scrollTo(tester, find.text('VIP Front Row'));
    expect(find.text('Rp 1.500.000'), findsOneWidget);
    expect(find.text('480 tiket tersisa'), findsOneWidget);
    await scrollTo(tester, find.text('Regular'));
    expect(find.text('Rp 350.000'), findsOneWidget);
    expect(find.text('985 tiket tersisa'), findsOneWidget);

    // Nama dari GET /organizers/:id, bukan field organization_name event.
    await scrollTo(tester, find.text('Soundtix Live Official'));
    expect(find.text('Penyelenggara'), findsOneWidget);
    expect(find.text('Soundtix Live Official'), findsOneWidget);
    expect(find.text('Promotor terverifikasi'), findsOneWidget);

    expect(find.byKey(const Key('eventDetailContinueButton')), findsOneWidget);
    expect(adapter.requests.map((r) => Uri.parse(r.url).path).toList(), [
      '/events/1',
      '/organizers/1',
    ]);
  });

  testWidgets(
    'rentang berakhir hari berbeda: akhir tetap tanggal penuh (issue 09)',
    (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(
          200,
          eventDetailResponse(
            eventDetailJson(
              posterUrl: null,
              startsAt: '2026-12-30T19:00:00',
              endsAt: '2026-12-31T01:30:00',
            ),
          ),
        ),
        FakeResponse(200, organizerResponse()),
      ]);

      await pumpDetail(tester, adapter);

      final finder = find.textContaining('Desember 2026');
      await scrollTo(tester, finder);
      final text = tester.widget<Text>(finder.first).data!;
      expect(text, contains('30 Desember 2026'));
      expect(text, contains('31 Desember 2026'));
      expect('Desember 2026'.allMatches(text).length, 2);
    },
  );

  testWidgets('rentang berakhir hari sama: akhir cukup jam-saja (issue 09)', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        eventDetailResponse(
          eventDetailJson(
            posterUrl: null,
            startsAt: '2026-12-30T19:00:00',
            endsAt: '2026-12-30T23:30:00',
          ),
        ),
      ),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(tester, adapter);

    final finder = find.textContaining('Desember 2026');
    await scrollTo(tester, finder);
    final text = tester.widget<Text>(finder.first).data!;
    expect(text, contains('30 Desember 2026'));
    expect(text, contains('23.30'));
    // Tanggal muncul satu kali — akhir hari yang sama tidak diulang.
    expect('Desember 2026'.allMatches(text).length, 1);
  });

  testWidgets('kategori tanpa kuota tersisa ditandai habis', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        eventDetailResponse(
          eventDetailJson(
            posterUrl: null,
            categories: [
              ticketCategoryJson(name: 'Regular', quotaAvailable: 0),
            ],
          ),
        ),
      ),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(tester, adapter);
    await scrollTo(tester, find.text('Regular'));

    expect(find.text('Regular'), findsOneWidget);
    expect(find.text('Habis'), findsOneWidget);
    expect(find.textContaining('tiket tersisa'), findsNothing);
  });

  testWidgets('menekan kartu katalog membuka detail event', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: MemoryTokenStore(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      ),
      location: '/catalog',
    );

    // Kartu katalog vertikal (redesign-10): judul bisa berada di bawah
    // lipatan viewport — gulir dulu sebelum tap.
    await tester.ensureVisible(find.text('Soundtix Fest 2026: The Grand Stage'));
    await tester.pump();
    await tester.tap(find.text('Soundtix Fest 2026: The Grand Stage'));
    await tester.pumpAndSettle();

    await scrollTo(
      tester,
      find.text('Konser musik akbar persembahan siswa UKK Kelas 12.'),
    );
    expect(
      find.text('Konser musik akbar persembahan siswa UKK Kelas 12.'),
      findsOneWidget,
    );
    expect(adapter.requests.map((r) => Uri.parse(r.url).path).toList(), [
      '/events',
      '/events/stats',
      '/events/1',
      '/organizers/1',
    ]);
  });

  testWidgets('tombol lanjut membuka layar pemesanan', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: MemoryTokenStore(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      ),
      location: '/catalog',
    );

    // Kartu katalog vertikal (redesign-10): judul bisa berada di bawah
    // lipatan viewport — gulir dulu sebelum tap.
    await tester.ensureVisible(find.text('Soundtix Fest 2026: The Grand Stage'));
    await tester.pump();
    await tester.tap(find.text('Soundtix Fest 2026: The Grand Stage'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('eventDetailContinueButton')));
    await tester.pumpAndSettle();

    expect(find.text('Pemesanan'), findsOneWidget);
  });

  testWidgets('loading tampil selama detail dimuat', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
    ])..gate = Completer<void>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EventDetailScreen(
            eventId: '1',
            routeLauncher: _launchRouteForTest,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    adapter.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text('SOUNDTIX FEST 2026: THE GRAND STAGE', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('server tidak terjangkau: pesan jelas + tombol coba lagi', (
    tester,
  ) async {
    await pumpDetail(tester, FakeHttpAdapter(-1, <String, Object?>{}));

    expect(
      find.text('Server tidak terjangkau. Pastikan backend berjalan.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('eventDetailRetryButton')), findsOneWidget);
  });

  testWidgets('tab Syarat & Fasilitas dan Lokasi menampilkan data promotor', (
    tester,
  ) async {
    // Launcher rute adalah ganda test (seam layar): URL yang diminta
    // tombol ditangkap fake ini, tanpa membuka aplikasi tujuan nyata.
    Uri? launchedUrl;
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(
      tester,
      adapter,
      routeLauncher: (url) async {
        launchedUrl = url;
        return true;
      },
    );

    // Tab belum ter-build di posisi awal — gulir sampai terlihat dulu.
    await scrollTo(tester, find.byKey(const Key('eventDetailTabTerms')));
    await tester.tap(find.byKey(const Key('eventDetailTabTerms')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Parkir', skipOffstage: false));
    await tester.pumpAndSettle();

    expect(find.text('Parkir'), findsOneWidget);
    expect(find.text('Toilet'), findsOneWidget);
    expect(find.text('Dilarang membawa makanan dari luar'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('eventDetailTabLocation'), skipOffstage: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('eventDetailTabLocation')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('eventDetailRouteButton'), skipOffstage: false),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eventDetailRouteButton')), findsOneWidget);
    expect(find.text('Rute Google Maps'), findsOneWidget);

    await tester.tap(find.byKey(const Key('eventDetailRouteButton')));
    await tester.pumpAndSettle();

    expect(launchedUrl, isNotNull);
    expect(launchedUrl.toString(), contains('/maps/dir/'));
    expect(launchedUrl.toString(), contains('-6.2186'));
    expect(launchedUrl.toString(), contains('106.8026'));
    // Berhasil dibuka: tidak ada snackbar kegagalan.
    expect(find.text('Tidak dapat membuka Maps.'), findsNothing);
  });

  testWidgets('tab kosong menampilkan fallback belum dicantumkan promotor', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        eventDetailResponse(
          eventDetailJson(
            posterUrl: null,
            artist: '',
            venue: '',
            city: null,
            lineup: [],
            rundown: [],
            facilities: [],
            rules: [],
            latitude: null,
            longitude: null,
          ),
        ),
      ),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(tester, adapter);

    await scrollTo(tester, find.text('Belum dicantumkan promotor.'));
    expect(find.text('Belum dicantumkan promotor.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('eventDetailTabTerms')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('eventDetailTabTerms')));
    await tester.pumpAndSettle();
    // Satu kotak fallback untuk Fasilitas, satu untuk Syarat & ketentuan.
    expect(
      find.text('Belum dicantumkan promotor.', skipOffstage: false),
      findsNWidgets(2),
    );

    await tester.ensureVisible(find.byKey(const Key('eventDetailTabLocation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('eventDetailTabLocation')));
    await tester.pumpAndSettle();

    expect(
      find.text('Belum dicantumkan promotor.', skipOffstage: false),
      findsOneWidget,
    );
    // Tanpa koordinat, tombol rute tidak tampil.
    expect(find.byKey(const Key('eventDetailRouteButton')), findsNothing);
  });

  testWidgets('event habis terjual menampilkan pill di atas hero', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(
        200,
        eventDetailResponse(eventDetailJson(posterUrl: null, soldOut: true)),
      ),
      FakeResponse(200, organizerResponse()),
    ]);

    await pumpDetail(tester, adapter);

    expect(find.text('Tiket habis'), findsOneWidget);
    expect(find.byKey(const Key('eventDetailBookmarkButton')), findsOneWidget);
  });
}
