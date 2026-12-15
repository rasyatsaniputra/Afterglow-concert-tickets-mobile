import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/catalog/data/catalog_filters.dart';
import 'package:afterglow_mobile/features/catalog/presentation/catalog_controller.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';

/// Test provider katalog lewat seam HTTP: repository, provider Riverpod, dan
/// pemetaan state ikut ter-exercise tanpa backend hidup.
void main() {
  ProviderContainer containerFor(FakeHttpAdapter adapter) {
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('memuat daftar event lalu statistik ke state siap tampil', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, catalogEventsResponse([catalogEventJson()])),
      FakeResponse(200, catalogStatsResponse()),
    ]);
    final container = containerFor(adapter);
    final controller = container.read(catalogControllerProvider.notifier);

    final loading = controller.load();
    expect(container.read(catalogControllerProvider), isA<CatalogLoading>());
    await loading;

    final state = container.read(catalogControllerProvider);
    expect(state, isA<CatalogReady>());
    final ready = state as CatalogReady;
    expect(ready.events.single.name, 'Soundtix Fest 2026: The Grand Stage');
    expect(ready.events.single.venue, 'Gelora Bung Karno Stadium, Jakarta');
    expect(ready.stats?.activeEvents, 12);
    expect(ready.stats?.ticketsSold, 3450);
    expect(adapter.requests.map((r) => Uri.parse(r.url).path).toList(), [
      '/events',
      '/events/stats',
    ]);
  });

  test('pencarian mengirim kata kunci dan mempertahankan statistik', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, catalogEventsResponse([catalogEventJson()])),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(
        200,
        catalogEventsResponse([
          catalogEventJson(id: 2, name: 'Tulus: Tur 2026'),
        ]),
      ),
    ]);
    final container = containerFor(adapter);
    final controller = container.read(catalogControllerProvider.notifier);
    await controller.load();

    await controller.search('Tulus');

    final ready = container.read(catalogControllerProvider) as CatalogReady;
    expect(ready.filters.query, 'Tulus');
    expect(ready.events.single.name, 'Tulus: Tur 2026');
    // Statistik tidak diambil ulang hanya karena kata kunci berubah.
    expect(ready.stats?.activeEvents, 12);

    final searchRequest = adapter.requests.last;
    expect(Uri.parse(searchRequest.url).queryParameters['q'], 'Tulus');
    expect(
      adapter.requests.where((r) => r.url.contains('/events/stats')),
      hasLength(1),
    );
  });

  test('filter kota, genre, dan urutan diteruskan ke API', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, catalogEventsResponse([catalogEventJson()])),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(200, catalogEventsResponse([])),
    ]);
    final container = containerFor(adapter);
    final controller = container.read(catalogControllerProvider.notifier);
    await controller.load();

    await controller.setFilters(
      city: 'Bandung',
      genre: 'Pop',
      sort: CatalogSort.newest,
    );

    final state = container.read(catalogControllerProvider) as CatalogReady;
    expect(state.filters.city, 'Bandung');
    expect(state.filters.genre, 'Pop');
    expect(state.filters.sort, CatalogSort.newest);
    expect(state.events, isEmpty);

    final params = Uri.parse(adapter.requests.last.url).queryParameters;
    expect(params['city'], 'Bandung');
    expect(params['genre'], 'Pop');
    expect(params['sort'], 'terbaru');
  });

  test('server tidak terjangkau: state gagal dengan pesan jaringan', () async {
    final container = containerFor(FakeHttpAdapter(-1, <String, Object?>{}));
    final controller = container.read(catalogControllerProvider.notifier);

    await controller.load();

    final state = container.read(catalogControllerProvider);
    expect(state, isA<CatalogFailed>());
    expect((state as CatalogFailed).kind, ApiExceptionKind.network);
  });

  test('statistik gagal dimuat tidak menggagalkan daftar event', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, catalogEventsResponse([catalogEventJson()])),
      FakeResponse(500, {'detail': 'stats down'}),
    ]);
    final container = containerFor(adapter);
    final controller = container.read(catalogControllerProvider.notifier);

    await controller.load();

    final state = container.read(catalogControllerProvider);
    expect(state, isA<CatalogReady>());
    final ready = state as CatalogReady;
    expect(ready.events, hasLength(1));
    expect(ready.stats, isNull);
  });

  group('Pagination katalog (temuan audit 07)', () {
    /// Satu halaman penuh fixture (seukuran `limit` yang diminta).
    List<Map<String, Object?>> fullPage(int startId, {int count = 50}) => [
      for (var i = 0; i < count; i++)
        catalogEventJson(id: startId + i, name: 'Event ${startId + i}'),
    ];

    test('dua halaman fixture digabung tanpa duplikat', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, catalogEventsResponse(fullPage(1))),
        FakeResponse(200, catalogStatsResponse()),
        // Halaman kedua: urutan antar halaman berubah di backend dan
        // satu event halaman pertama muncul lagi — tidak boleh duplikat.
        FakeResponse(
          200,
          catalogEventsResponse([
            catalogEventJson(id: 7, name: 'Event 7 (halaman 2)'),
            ...fullPage(52, count: 49),
          ]),
        ),
        // Halaman ketiga lebih pendek → daftar habis.
        FakeResponse(200, catalogEventsResponse(fullPage(101, count: 5))),
      ]);
      final container = containerFor(adapter);
      final controller = container.read(catalogControllerProvider.notifier);

      await controller.load();
      final first = container.read(catalogControllerProvider) as CatalogReady;
      expect(first.events, hasLength(50));
      expect(first.hasMore, isTrue);

      await controller.loadMore();
      final second = container.read(catalogControllerProvider) as CatalogReady;
      expect(second.events, hasLength(99)); // 50 + 50 − 1 duplikat
      expect(second.isLoadingMore, isFalse);
      expect(second.hasMore, isTrue);
      // Duplikat id 7 hanya muncul sekali.
      expect(
        second.events.where((e) => e.id == '7'),
        hasLength(1),
      );
      // Event halaman pertama tidak hilang meski urutan backend berubah.
      expect(second.events.first.id, '1');

      await controller.loadMore();
      final third = container.read(catalogControllerProvider) as CatalogReady;
      expect(third.events, hasLength(104));
      expect(third.hasMore, isFalse);

      // Halaman habis: loadMore tidak lagi memanggil server.
      await controller.loadMore();
      expect(adapter.requests, hasLength(4));
      // Offset maju sebesar halaman yang diambil (kursor backend), bukan
      // jumlah kartu tampil yang menyusut karena dedupe.
      expect(
        Uri.parse(adapter.requests[2].url).queryParameters['offset'],
        '50',
      );
      expect(
        Uri.parse(adapter.requests[3].url).queryParameters['offset'],
        '100',
      );
    });

    test('event tanpa id antar halaman tidak menggandakan kartu', () async {
      final anomali = catalogEventJson(
        id: null,
        name: 'Anomali Tanpa Id',
        startsAt: '2026-12-30T19:00:00.000Z',
      );
      final page1 = fullPage(1);
      page1[2] = anomali;
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, catalogEventsResponse(page1)),
        FakeResponse(200, catalogStatsResponse()),
        // Halaman kedua membawa event yang sama lagi tanpa id (respons
        // menyimpang) — dedupe lewat nama + jadwal mulai.
        FakeResponse(200, catalogEventsResponse([anomali])),
      ]);
      final container = containerFor(adapter);
      final controller = container.read(catalogControllerProvider.notifier);

      await controller.load();
      await controller.loadMore();

      final ready = container.read(catalogControllerProvider) as CatalogReady;
      expect(
        ready.events.where((e) => e.name == 'Anomali Tanpa Id'),
        hasLength(1),
      );
      expect(ready.events, hasLength(50));
    });

    test('penggantian filter mereset halaman ke awal', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, catalogEventsResponse(fullPage(1))),
        FakeResponse(200, catalogStatsResponse()),
        FakeResponse(200, catalogEventsResponse(fullPage(52))),
        FakeResponse(
          200,
          catalogEventsResponse([
            catalogEventJson(id: 500, name: 'Hasil Filter'),
          ]),
        ),
      ]);
      final container = containerFor(adapter);
      final controller = container.read(catalogControllerProvider.notifier);

      await controller.load();
      await controller.loadMore();
      expect(
        (container.read(catalogControllerProvider) as CatalogReady).events,
        hasLength(100),
      );

      await controller.search('Jazz');

      final ready = container.read(catalogControllerProvider) as CatalogReady;
      expect(ready.events.single.name, 'Hasil Filter');
      // Permintaan reset tidak membawa offset (mulai dari awal).
      final params = Uri.parse(adapter.requests.last.url).queryParameters;
      expect(params['q'], 'Jazz');
      expect(params.containsKey('offset'), isFalse);
    });

    test('halaman tambahan gagal: konten tampil tetap utuh, bisa dicoba lagi',
        () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, catalogEventsResponse(fullPage(1))),
        FakeResponse(200, catalogStatsResponse()),
        FakeResponse(500, {'success': false}),
        FakeResponse(200, catalogEventsResponse(fullPage(52))),
      ]);
      final container = containerFor(adapter);
      final controller = container.read(catalogControllerProvider.notifier);

      await controller.load();
      await controller.loadMore();

      var ready = container.read(catalogControllerProvider) as CatalogReady;
      expect(ready.events, hasLength(50));
      expect(ready.loadMoreFailed, isTrue);
      expect(ready.isLoadingMore, isFalse);

      // Scroll biasa tidak mengulang halaman gagal…
      await controller.loadMore();
      ready = container.read(catalogControllerProvider) as CatalogReady;
      expect(ready.loadMoreFailed, isTrue);
      expect(adapter.requests, hasLength(3));

      // …ulang hanya lewat tombol coba lagi di footer.
      await controller.retryLoadMore();

      ready = container.read(catalogControllerProvider) as CatalogReady;
      expect(ready.events, hasLength(100));
      expect(ready.loadMoreFailed, isFalse);
      expect(ready.hasMore, isTrue);
    });
  });
}
