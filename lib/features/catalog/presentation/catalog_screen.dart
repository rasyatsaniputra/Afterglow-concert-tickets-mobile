import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/router/app_routes.dart';
import '../data/catalog_event.dart';
import '../data/catalog_filters.dart';
import 'catalog_controller.dart';
import 'catalog_event_card.dart';
import 'catalog_filter_sheet.dart';
import 'catalog_sort_label.dart';

/// Tab Katalog (tiket 06, redesign-01 & 10): daftar konser berposter dari
/// Soundtix di bawah hero ringkas ala web (eyebrow mono + judul display +
/// stats inline satu baris), pencarian kata kunci, dan filter. Hero ikut
/// tergulir; pencarian dan baris chip genre tetap terlihat (sticky) saat
/// daftar digulir, sedangkan kota/urutan diatur dari bottom sheet. State
/// loading, error, dan kosong ditampilkan eksplisit (story 40–41).
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _search = TextEditingController();
  Timer? _searchDebounce;
  var _hasSearchText = false;

  /// Genre yang pernah terlihat pada hasil katalog. Chip genre diturunkan
  /// dari genre event yang benar-benar ada di backend (bukan taksonomi
  /// karangan) dan diingat layar ini supaya barisan chip tidak lenyap saat
  /// hasil tersaring kosong.
  List<String> _knownGenres = const [];

  @override
  void initState() {
    super.initState();
    // Muat saat layar dibuat (pembukaan aplikasi / sesudah Sign in). State
    // provider dipertahankan saat berpindah tab supaya hasil & filter tidak
    // hilang, tetapi sesi baru selalu memulai katalog yang segar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(catalogControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _hasSearchText = value.isNotEmpty);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(catalogControllerProvider.notifier).search(value);
    });
  }

  void _submitSearch(String value) {
    _searchDebounce?.cancel();
    ref.read(catalogControllerProvider.notifier).search(value);
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _search.clear();
    setState(() => _hasSearchText = false);
    ref.read(catalogControllerProvider.notifier).search('');
  }

  Future<void> _openFilters() async {
    // Jangan batalkan debounce pencarian: bila lembar filter ditutup tanpa
    // menerapkan apa pun, kata kunci yang baru diketik tetap dijalankan.
    final current = ref
        .read(catalogControllerProvider)
        .filters
        .copyWith(query: _search.text);
    final result = await showModalBottomSheet<CatalogFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => CatalogFilterSheet(filters: current),
    );
    if (result == null || !mounted) return;
    await ref
        .read(catalogControllerProvider.notifier)
        .setFilters(
          query: result.query,
          city: result.city,
          genre: result.genre,
          sort: result.sort,
        );
  }

  Future<void> _resetAll() async {
    _searchDebounce?.cancel();
    _search.clear();
    setState(() => _hasSearchText = false);
    await ref.read(catalogControllerProvider.notifier).resetAll();
  }

  void _applyGenre(String genre) {
    ref.read(catalogControllerProvider.notifier).setFilters(genre: genre);
  }

  bool _onScrollNotification(ScrollNotification notification) {
    // Hanya scroll vertikal daftar utama yang memicu muat halaman — baris
    // chip genre yang digulir horizontal ikut menaikkan notifikasi ke
    // listener yang sama. Controller mencegah permintaan ganda
    // (isLoadingMore) maupun halaman habis; saat halaman gagal dimuat,
    // ulang hanya lewat tombol coba lagi pada footer.
    if (notification.metrics.axis != Axis.vertical) return false;
    final current = ref.read(catalogControllerProvider);
    if (current is CatalogReady &&
        !current.loadMoreFailed &&
        notification.metrics.extentAfter < _loadMoreThresholdPx) {
      ref.read(catalogControllerProvider.notifier).loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(catalogControllerProvider);

    if (state is CatalogReady) {
      // Gabung (bukan timpa): hasil terfilter hanya memuat genre terpilih,
      // sehingga chip genre lain harus tetap tersedia dari cache layar.
      for (final genre in _distinctGenres(state.events)) {
        if (!_knownGenres.any(
          (known) => known.toLowerCase() == genre.toLowerCase(),
        )) {
          _knownGenres = [..._knownGenres, genre];
        }
      }
    }
    final selectedGenre = state.filters.genre.trim();
    final availableGenres = <String>[..._knownGenres];
    if (selectedGenre.isNotEmpty &&
        !availableGenres.any(
          (genre) => genre.toLowerCase() == selectedGenre.toLowerCase(),
        )) {
      availableGenres.insert(0, selectedGenre);
    }

    return Scaffold(
      appBar: AppHeader(
        useWordmark: true,
        actions: [
          IconButton(
            key: const Key('catalogBookmarksButton'),
            tooltip: l10n.bookmarksTitle,
            icon: const Icon(Icons.bookmark_border),
            onPressed: () => context.push(AppRoutes.bookmarks),
          ),
          const _LanguageToggle(),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _CatalogHero(stats: state.stats)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyControlsDelegate(
                _StickyControls(
                  searchController: _search,
                  hasSearchText: _hasSearchText,
                  onSearchChanged: _onSearchChanged,
                  onSearchSubmitted: _submitSearch,
                  onClearSearch: _clearSearch,
                  genres: availableGenres,
                  selectedGenre: selectedGenre,
                  onGenreSelected: _applyGenre,
                  filters: state.filters,
                  onOpenFilters: _openFilters,
                  onFiltersChanged: (filters) => ref
                      .read(catalogControllerProvider.notifier)
                      .setFilters(
                        query: filters.query,
                        city: filters.city,
                        genre: filters.genre,
                        sort: filters.sort,
                      ),
                  onResetFilters: () => ref
                      .read(catalogControllerProvider.notifier)
                      .resetFilters(),
                ),
              ),
            ),
            _buildContentSliver(state),
          ],
        ),
      ),
    );
  }


  Widget _buildContentSliver(CatalogState state) {
    return switch (state) {
      CatalogIdle() || CatalogLoading() => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      CatalogFailed(:final kind) => SliverFillRemaining(
        hasScrollBody: false,
        child: _CatalogErrorView(
          kind: kind,
          onRetry: () => ref.read(catalogControllerProvider.notifier).retry(),
        ),
      ),
      CatalogReady(
        :final events,
        :final hasMore,
        :final isLoadingMore,
        :final loadMoreFailed,
      ) =>
        events.isEmpty
            ? SliverToBoxAdapter(
                child: _CatalogEmptyView(
                  filters: state.filters,
                  onReset: _resetAll,
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: CatalogEventCardsSliver(
                  events: events,
                  footer: (hasMore || isLoadingMore || loadMoreFailed)
                      ? _LoadMoreFooter(
                          isLoadingMore: isLoadingMore,
                          loadMoreFailed: loadMoreFailed,
                          onRetryLoadMore: () => ref
                              .read(catalogControllerProvider.notifier)
                              .retryLoadMore(),
                        )
                      : null,
                ),
              ),
    };
  }
}

/// Tinggi blok kontrol sticky (pencarian + baris chip) yang selalu terlihat.
const double _stickyControlsHeight = 128;

/// Jarak ke dasar daftar yang memicu permintaan halaman berikutnya.
const double _loadMoreThresholdPx = 400;

/// Daftar genre unik dari event yang tampil, urutan tampil pertama dan
/// dedupe tanpa membedakan huruf besar/kecil.
List<String> _distinctGenres(List<CatalogEvent> events) {
  final seen = <String>{};
  final genres = <String>[];
  for (final event in events) {
    final genre = event.genre?.trim();
    if (genre == null || genre.isEmpty) continue;
    if (seen.add(genre.toLowerCase())) genres.add(genre);
  }
  return genres;
}

/// Delegate header sticky: pencarian dan chip genre selalu terlihat selama
/// daftar digulir (pinned), dengan tinggi tetap agar layout sliver stabil.
class _StickyControlsDelegate extends SliverPersistentHeaderDelegate {
  const _StickyControlsDelegate(this.child);

  final Widget child;

  @override
  double get minExtent => _stickyControlsHeight;

  @override
  double get maxExtent => _stickyControlsHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(_StickyControlsDelegate oldDelegate) =>
      oldDelegate.child != child;
}

/// Kontrol sticky katalog: kotak pencarian, tombol filter (kota/urutan via
/// bottom sheet), dan baris chip genre horizontal bernomor mono. Chip kota
/// dan urutan yang aktif tetap terlihat di baris yang sama setelah chip
/// genre, sama seperti chip aktif pada bar filter lama.
class _StickyControls extends StatelessWidget {
  const _StickyControls({
    required this.searchController,
    required this.hasSearchText,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.genres,
    required this.selectedGenre,
    required this.onGenreSelected,
    required this.filters,
    required this.onOpenFilters,
    required this.onFiltersChanged,
    required this.onResetFilters,
  });

  final TextEditingController searchController;
  final bool hasSearchText;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final List<String> genres;
  final String selectedGenre;
  final ValueChanged<String> onGenreSelected;
  final CatalogFilters filters;
  final VoidCallback onOpenFilters;
  final ValueChanged<CatalogFilters> onFiltersChanged;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final city = filters.city.trim();

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              key: const Key('catalogSearchField'),
              controller: searchController,
              textInputAction: TextInputAction.search,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              // Senada web (redesign-10): kotak pencarian filled membulat,
              // bukan outline tebal Material bawaan.
              decoration: InputDecoration(
                hintText: l10n.catalogSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: hasSearchText
                    ? IconButton(
                        tooltip: l10n.catalogClearSearch,
                        icon: const Icon(Icons.close),
                        onPressed: onClearSearch,
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    key: const Key('catalogFilterButton'),
                    onPressed: onOpenFilters,
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text(l10n.catalogFilter),
                  ),
                  const SizedBox(width: 8),
                  EyebrowLabel(l10n.catalogFilterGenre),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _GenreChip(
                          number: '01',
                          label: l10n.catalogGenreAll,
                          selected: selectedGenre.isEmpty,
                          chipKey: const Key('catalogGenreAllChip'),
                          onTap: () => onGenreSelected(''),
                        ),
                        for (var i = 0; i < genres.length; i++) ...[
                          const SizedBox(width: 8),
                          _GenreChip(
                            number: (i + 2).toString().padLeft(2, '0'),
                            label: genres[i],
                            selected:
                                selectedGenre.toLowerCase() ==
                                genres[i].toLowerCase(),
                            chipKey: Key(
                              'catalogGenreChip_${genres[i].toLowerCase()}',
                            ),
                            onTap: () => onGenreSelected(genres[i]),
                          ),
                        ],
                        if (city.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Center(
                            child: InputChip(
                              label: Text(city),
                              visualDensity: VisualDensity.compact,
                              onDeleted: () =>
                                  onFiltersChanged(filters.copyWith(city: '')),
                            ),
                          ),
                        ],
                        if (filters.sort != CatalogSort.nearest) ...[
                          const SizedBox(width: 8),
                          Center(
                            child: InputChip(
                              label: Text(catalogSortLabel(l10n, filters.sort)),
                              visualDensity: VisualDensity.compact,
                              onDeleted: () => onFiltersChanged(
                                filters.copyWith(sort: CatalogSort.nearest),
                              ),
                            ),
                          ),
                        ],
                        if (filters.hasNarrowingFilter) ...[
                          const SizedBox(width: 4),
                          Center(
                            child: TextButton(
                              onPressed: onResetFilters,
                              child: Text(l10n.catalogResetFilters),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip genre bernomor mono ("01" = semua genre) dengan keadaan terpilih
/// yang diumumkan ke pembaca layar.
class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.number,
    required this.label,
    required this.selected,
    required this.chipKey,
    required this.onTap,
  });

  final String number;
  final String label;
  final bool selected;
  final Key chipKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: chipKey,
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    number,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hero ringkas ala web (redesign-10): eyebrow mono, judul display Anton,
/// satu kalimat deskripsi, dan stats inline satu baris mono yang
/// menggantikan kartu statistik terpisah. Tergulir bersama daftar —
/// kontrol sticky mulai menutupinya saat user menggulir.
class _CatalogHero extends StatelessWidget {
  const _CatalogHero({this.stats});

  final CatalogStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(l10n.catalogHeroEyebrow),
          const SizedBox(height: 8),
          Text(
            l10n.catalogHeroTitle,
            style: theme.textTheme.headlineMedium?.copyWith(height: 1.05),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.catalogHeroDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (stats != null) ...[
            const SizedBox(height: 12),
            Text(
              '${l10n.catalogStatsShowsLive.toUpperCase()} '
              '${formatGroupedNumber(stats!.activeEvents)} · '
              '${l10n.catalogStatCities.toUpperCase()} '
              '${formatGroupedNumber(stats!.cities)}',
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Footer halaman: indikator muat saat halaman berikutnya diambil, tombol
/// coba lagi bila halaman tambahan gagal, atau ruang pemicu scroll bila
/// halaman berikutnya belum diminta.
class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onRetryLoadMore,
  });

  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback onRetryLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isLoadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }
    if (loadMoreFailed) {
      return Center(
        child: OutlinedButton(
          key: const Key('catalogLoadMoreRetryButton'),
          onPressed: onRetryLoadMore,
          child: Text(l10n.catalogRetry),
        ),
      );
    }
    // Ruang pemicu scroll: cukup tinggi agar dasar daftar terjangkau tanpa
    // memunculkan indikator palsu sebelum halaman berikutnya diminta.
    return const SizedBox(height: 56);
  }
}

class _CatalogEmptyView extends StatelessWidget {
  const _CatalogEmptyView({
    required this.filters,
    required this.onReset,
  });

  final CatalogFilters filters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final canReset = filters != const CatalogFilters();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.catalogEmptyTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.catalogEmptyBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (canReset) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('catalogEmptyResetButton'),
              onPressed: onReset,
              child: Text(l10n.catalogEmptyAction),
            ),
          ],
        ],
      ),
    );
  }
}

class _CatalogErrorView extends StatelessWidget {
  const _CatalogErrorView({required this.kind, required this.onRetry});

  final ApiExceptionKind kind;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            ErrorMessage(apiErrorText(kind, l10n)),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('catalogRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.catalogRetry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Toggle bahasa manual: Indonesia default, English opsional (R3 bagian 01).
class _LanguageToggle extends ConsumerWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeControllerProvider);

    return PopupMenuButton<String>(
      tooltip: l10n.changeLanguage,
      icon: const Icon(Icons.language),
      initialValue: locale.languageCode,
      onSelected: (code) async {
        final saved = await ref
            .read(localeControllerProvider.notifier)
            .setLocale(Locale(code));
        if (!saved && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorRequest)));
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'id', child: Text(l10n.languageIndonesian)),
        PopupMenuItem(value: 'en', child: Text(l10n.languageEnglish)),
      ],
    );
  }
}
