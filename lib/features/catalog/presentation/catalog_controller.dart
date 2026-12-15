import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../data/catalog_event.dart';
import '../data/catalog_filters.dart';
import '../data/catalog_repository.dart';

/// Status tab katalog (tiket 06). Filter selalu ikut dibawa supaya UI tetap
/// menampilkan pilihan user saat loading maupun gagal.
sealed class CatalogState {
  const CatalogState({this.filters = const CatalogFilters(), this.stats});

  final CatalogFilters filters;

  /// Statistik platform; null bila belum pernah berhasil dimuat. Statistik
  /// bersifat pelengkap — kegagalannya tidak menggagalkan daftar event.
  final CatalogStats? stats;
}

/// Belum ada permintaan — layar memicu [CatalogController.load] saat dibuka.
final class CatalogIdle extends CatalogState {
  const CatalogIdle({super.filters, super.stats});
}

final class CatalogLoading extends CatalogState {
  const CatalogLoading({super.filters, super.stats});
}

final class CatalogReady extends CatalogState {
  const CatalogReady({
    required this.events,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.nextOffset = 0,
    super.filters,
    super.stats,
  });

  final List<CatalogEvent> events;

  /// Masih ada halaman berikutnya — true bila halaman terakhir penuh
  /// (seukuran halaman yang diminta ke backend).
  final bool hasMore;

  /// Halaman berikutnya sedang dimuat — indikator muat per halaman.
  final bool isLoadingMore;

  /// Halaman berikutnya gagal dimuat — konten yang sudah tampil tetap
  /// utuh dan footer daftar memunculkan tombol coba lagi.
  final bool loadMoreFailed;

  /// Offset halaman berikutnya di sisi backend — maju sebesar halaman
  /// yang diambil, bukan jumlah kartu tampil (dedupe bisa menyusutkan
  /// daftar tanpa mengubah posisi kursor backend).
  final int nextOffset;

  CatalogReady copyWith({
    List<CatalogEvent>? events,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
    int? nextOffset,
  }) => CatalogReady(
    events: events ?? this.events,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    nextOffset: nextOffset ?? this.nextOffset,
    filters: filters,
    stats: stats,
  );
}

/// Gagal memuat daftar event — layar menampilkan pesan per [ApiExceptionKind]
/// beserta tombol coba lagi (story 40–41).
final class CatalogFailed extends CatalogState {
  const CatalogFailed(this.kind, {super.filters, super.stats});

  final ApiExceptionKind kind;
}

class CatalogController extends Notifier<CatalogState> {
  /// Nomor permintaan terakhir — respons lama (mis. pencarian sebelumnya)
  /// tidak boleh menimpa hasil yang lebih baru.
  var _requestId = 0;

  /// Ukuran halaman yang diminta (`limit` pada `GET /events`) — halaman
  /// yang lebih pendek berarti daftar sudah habis. Dikirim eksplisit pada
  /// setiap request agar sumber tunggal, bukan mengandalkan default
  /// repository.
  static const pageSize = 50;

  // Katalog & statistik bersifat publik: tidak dibersihkan saat sesi
  // berakhir (issue 08) — hanya provider per-Akun yang mengosongkan state.
  @override
  CatalogState build() => const CatalogIdle();

  /// Muat daftar + statistik (pembukaan layar, sesudah Sign in, atau coba lagi).
  Future<void> load() => _fetch(includeStats: true);

  /// Coba lagi setelah gagal tanpa membuang filter yang sudah dipilih.
  Future<void> retry() => _fetch(includeStats: state.stats == null);

  /// Kata kunci berubah — statistik tidak perlu diambil ulang.
  Future<void> search(String query) {
    final filters = state.filters.copyWith(query: query);
    if (filters == state.filters) return Future.value();
    return _fetch(filters: filters, includeStats: false);
  }

  /// Terapkan filter kota/genre/urutan dari lembar filter.
  Future<void> setFilters({
    String? query,
    String? city,
    String? genre,
    CatalogSort? sort,
  }) {
    final filters = state.filters.copyWith(
      query: query,
      city: city,
      genre: genre,
      sort: sort,
    );
    if (filters == state.filters) return Future.value();
    return _fetch(filters: filters, includeStats: false);
  }

  /// Hapus filter kota/genre/urutan, pertahankan kata kunci pencarian.
  Future<void> resetFilters() {
    final filters = CatalogFilters(query: state.filters.query);
    if (filters == state.filters) return Future.value();
    return _fetch(filters: filters, includeStats: false);
  }

  /// Kosongkan pencarian sekaligus filter (tombol pada empty state).
  Future<void> resetAll() {
    if (state.filters == const CatalogFilters()) return Future.value();
    return _fetch(filters: const CatalogFilters(), includeStats: false);
  }

  Future<void> _fetch({
    CatalogFilters? filters,
    required bool includeStats,
  }) async {
    final effectiveFilters = filters ?? state.filters;
    final previousStats = state.stats;
    final requestId = ++_requestId;

    state = CatalogLoading(filters: effectiveFilters, stats: previousStats);

    try {
      final events = await ref
          .read(catalogRepositoryProvider)
          .fetchEvents(
            query: effectiveFilters.query,
            city: effectiveFilters.city,
            genre: effectiveFilters.genre,
            sort: effectiveFilters.sort,
            limit: pageSize,
          );

      var stats = previousStats;
      if (includeStats) {
        stats = await _fetchStatsOrKeep(previousStats);
      }

      if (!ref.mounted || requestId != _requestId) return;
      state = CatalogReady(
        events: events,
        hasMore: events.length >= pageSize,
        nextOffset: events.length,
        filters: effectiveFilters,
        stats: stats,
      );
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      state = CatalogFailed(
        e.kind,
        filters: effectiveFilters,
        stats: previousStats,
      );
    } on Exception {
      // Bentuk respons tak terduga: tetap beri pesan agar layar tidak
      // menggantung di spinner (story 40).
      if (!ref.mounted || requestId != _requestId) return;
      state = CatalogFailed(
        ApiExceptionKind.request,
        filters: effectiveFilters,
        stats: previousStats,
      );
    }
  }

  /// Muat halaman berikutnya saat daftar tersentuh dasar (temuan audit 07).
  /// Halaman digabung tanpa duplikat (urutan antar halaman bisa berubah di
  /// backend); kegagalan tidak menghancurkan konten yang sudah tampil —
  /// halaman ulang hanya lewat [retryLoadMore], bukan berulang karena
  /// scroll terus menyentuh dasar.
  Future<void> loadMore({bool retry = false}) async {
    final current = state;
    if (current is! CatalogReady) return;
    final blocked = current.isLoadingMore || !current.hasMore;
    if (blocked || (current.loadMoreFailed && !retry)) return;
    final requestId = ++_requestId;
    state = current.copyWith(isLoadingMore: true, loadMoreFailed: false);
    try {
      final more = await ref
          .read(catalogRepositoryProvider)
          .fetchEvents(
            query: current.filters.query,
            city: current.filters.city,
            genre: current.filters.genre,
            sort: current.filters.sort,
            limit: pageSize,
            offset: current.nextOffset,
          );
      if (!ref.mounted || requestId != _requestId) return;
      final seenKeys = <String>{for (final e in current.events) _keyOf(e)};
      final merged = [...current.events];
      for (final event in more) {
        if (!seenKeys.add(_keyOf(event))) continue;
        merged.add(event);
      }
      state = current.copyWith(
        events: merged,
        hasMore: more.length >= pageSize,
        isLoadingMore: false,
        loadMoreFailed: false,
        nextOffset: current.nextOffset + more.length,
      );
    } on Object {
      // Halaman tambahan gagal (jaringan/server): daftar tetap utuh,
      // penanda gagal memunculkan tombol coba lagi di footer.
      if (!ref.mounted || requestId != _requestId) return;
      state = current.copyWith(isLoadingMore: false, loadMoreFailed: true);
    }
  }

  /// Coba lagi halaman berikutnya setelah gagal — hanya lewat tombol pada
  /// footer daftar, bukan otomatis dari pemicu scroll.
  Future<void> retryLoadMore() => loadMore(retry: true);

  /// Kunci dedupe antar halaman: id event bila ada; event tanpa id
  /// (respons menyimpang) dipasangkan nama + jadwal mulai supaya tetap
  /// tidak menggandakan kartu.
  static String _keyOf(CatalogEvent event) {
    final id = event.id;
    if (id != null) return 'id:$id';
    return 'name:${event.name}|${event.startsAt?.toIso8601String() ?? ''}';
  }

  /// Statistik pelengkap: bila gagal, pertahankan nilai lama (bila ada)
  /// dan jangan gagalkan daftar event yang sudah berhasil dimuat.
  Future<CatalogStats?> _fetchStatsOrKeep(CatalogStats? previous) async {
    try {
      return await ref.read(catalogRepositoryProvider).fetchStats();
    } on Object {
      return previous;
    }
  }
}

final catalogControllerProvider =
    NotifierProvider<CatalogController, CatalogState>(CatalogController.new);
