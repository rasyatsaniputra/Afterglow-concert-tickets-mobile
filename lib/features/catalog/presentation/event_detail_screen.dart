import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/event_poster.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/router/app_routes.dart';
import '../data/event_detail.dart';
import 'bookmark_store.dart';
import 'event_detail_controller.dart';
import 'sold_out_badge.dart';

/// Pembuka URL eksternal untuk tombol rute Maps (redesign-05) — produksi
/// memakai `url_launcher`; test menggantinya lewat parameter layar supaya
/// tidak ada efek nyata membuka aplikasi tujuan di host test.
typedef RouteLauncher = Future<bool> Function(Uri url);

Future<bool> _launchRoute(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Halaman detail event (tiket 07, redesign-05): hero poster dengan pill
/// status dan tombol simpan mengambang di atasnya, eyebrow + judul display,
/// bar okupansi mono, tab Line-up / Syarat & Fasilitas / Lokasi ala web,
/// kategori tiket read-only, profil organizer, dan CTA beli gradien sticky.
/// Breadcrumb web tidak diadopsi di mobile.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({
    required this.eventId,
    this.routeLauncher = _launchRoute,
    super.key,
  });

  final String eventId;
  final RouteLauncher routeLauncher;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  var _bookmarkBusy = false;
  final _scrollController = ScrollController();
  final _headerKey = GlobalKey<AppHeaderState>();

  @override
  void initState() {
    super.initState();
    // Muat setelah frame pertama: Riverpod melarang mengubah provider di
    // initState, dan halaman ini dibuka dengan id dari path.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(eventDetailControllerProvider(widget.eventId).notifier).load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark() async {
    setState(() => _bookmarkBusy = true);
    final kind = await ref
        .read(eventDetailControllerProvider(widget.eventId).notifier)
        .toggleBookmark();
    if (!mounted) return;
    setState(() => _bookmarkBusy = false);

    final l10n = AppLocalizations.of(context)!;
    final eventId = ref
        .read(eventDetailControllerProvider(widget.eventId).notifier)
        .bookmarkEventId;
    final bookmarked = ref.read(bookmarkStoreProvider)[eventId] ?? false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          kind != null
              ? apiErrorText(kind, l10n)
              : bookmarked
              ? l10n.bookmarkSaved
              : l10n.bookmarkRemoved,
        ),
      ),
    );
  }

  /// Buka rute Google Maps untuk koordinat venue (redesign-05); gagal
  /// membuka aplikasi tujuan dilaporkan lewat snackbar, bukan crash.
  Future<void> _openRoute(Uri url) async {
    final l10n = AppLocalizations.of(context)!;
    var opened = false;
    try {
      opened = await widget.routeLauncher(url);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.eventDetailRouteFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = eventDetailControllerProvider(widget.eventId);
    final state = ref.watch(provider);
    final bookmarkEventId = state is EventDetailReady
        ? (state.detail.id ?? widget.eventId)
        : widget.eventId;
    final bookmarked =
        ref.watch(bookmarkStoreProvider)[bookmarkEventId] ??
        (state is EventDetailReady ? state.detail.bookmarked : false);
    final directionsUrl = state is EventDetailReady
        ? state.detail.directionsUrl
        : null;

    // Tinggi poster hero (16:9) dihitung dari lebar layar minus padding 32px
    // kiri+kanan, ditambah padding atas konten 16px — blur header muncul
    // setelah poster benar-benar melewati viewport.
    final screenWidth = MediaQuery.of(context).size.width;
    final posterHeight = (screenWidth - 32) * 9 / 16;
    const contentTopPadding = 16.0;
    final posterThreshold = posterHeight + contentTopPadding;

    return Scaffold(
      appBar: AppHeader(
        key: _headerKey,
        title: l10n.eventDetailTitle,
        floating: true,
      ),
      body: AppHeaderScrollListener(
        headerKey: _headerKey,
        threshold: posterThreshold,
        child: switch (state) {
          EventDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          EventDetailFailed(:final kind) => _DetailErrorView(
            kind: kind,
            onRetry: () => ref.read(provider.notifier).retry(),
          ),
          EventDetailReady(:final detail, :final organizer) => _DetailBody(
            detail: detail,
            organizer: organizer,
            bookmarked: bookmarked,
            bookmarkBusy: _bookmarkBusy,
            onToggleBookmark: _toggleBookmark,
            onOpenRoute: directionsUrl == null
                ? null
                : () => _openRoute(directionsUrl),
            onContinue: () =>
                context.push(AppRoutes.checkoutPath(detail.id ?? widget.eventId)),
            scrollController: _scrollController,
          ),
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.organizer,
    required this.bookmarked,
    required this.bookmarkBusy,
    required this.onToggleBookmark,
    required this.onContinue,
    this.onOpenRoute,
    this.scrollController,
  });

  final EventDetail detail;
  final OrganizerProfile? organizer;
  final bool bookmarked;
  final bool bookmarkBusy;
  final VoidCallback onToggleBookmark;

  /// Nul bila venue tidak punya koordinat (tab Lokasi tanpa tombol rute).
  final VoidCallback? onOpenRoute;
  final VoidCallback onContinue;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final description = detail.description.trim();
    final occupancy = detail.occupancyPercent.clamp(0, 100);

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  key: const Key('eventDetailPoster'),
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      EventPoster(posterUrl: detail.posterUrl, iconSize: 56),
                      const _StageVignette(),
                      if (detail.soldOut)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: SoldOutBadge(label: l10n.catalogSoldOut),
                        )
                      else if ((detail.genre?.trim() ?? '').isNotEmpty)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: StatusPill(
                            label: detail.genre!.trim(),
                            variant: StatusPillVariant.secondary,
                          ),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          shape: const CircleBorder(),
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.9,
                          ),
                          child: IconButton(
                            key: const Key('eventDetailBookmarkButton'),
                            tooltip: bookmarked
                                ? l10n.eventDetailBookmarkRemove
                                : l10n.eventDetailBookmarkSave,
                            onPressed: bookmarkBusy ? null : onToggleBookmark,
                            icon: Icon(
                              bookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: bookmarked
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              EyebrowLabel(l10n.eventDetailEyebrow),
              const SizedBox(height: 6),
              Text(
                detail.name.toUpperCase(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: l10n.eventDetailDate,
                value: _dateText(l10n),
              ),
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.place_outlined,
                label: l10n.eventDetailVenue,
                value: _venueText(l10n),
              ),
              const SizedBox(height: 16),
              // Bar okupansi hanya di detail event (Q20 bagian 04).
              Text(
                l10n.eventDetailOccupancy(occupancy),
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                key: const Key('eventDetailOccupancyBar'),
                value: occupancy / 100,
                minHeight: 4,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: l10n.eventDetailAbout),
              const SizedBox(height: 8),
              Text(
                description.isEmpty ? l10n.eventDetailAboutEmpty : description,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _EventDetailTabs(
                detail: detail,
                venueText: _venueText(l10n),
                onOpenRoute: onOpenRoute,
              ),
              const SizedBox(height: 28),
              _SectionTitle(title: l10n.eventDetailCategories),
              const SizedBox(height: 8),
              if (detail.categories.isEmpty)
                Text(
                  l10n.eventDetailCategoriesEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final category in detail.categories)
                  _CategoryCard(category: category),
              const SizedBox(height: 24),
              _SectionTitle(title: l10n.eventDetailOrganizer),
              const SizedBox(height: 8),
              _OrganizerCard(detail: detail, organizer: organizer),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: GradientCta(
            key: const Key('eventDetailContinueButton'),
            label: l10n.eventDetailContinue,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }

  String _dateText(AppLocalizations l10n) {
    final start = detail.startsAt?.toLocal();
    if (start == null) return l10n.catalogDateTba;
    final end = detail.endsAt?.toLocal();
    final sameDay =
        end != null &&
        end.year == start.year &&
        end.month == start.month &&
        end.day == start.day;
    if (end == null) {
      return DateFormat.yMMMMd(l10n.localeName).format(start);
    }
    if (sameDay) {
      return l10n.eventDetailDateRange(
        DateFormat.yMMMMd(l10n.localeName).format(start),
        DateFormat.Hm(l10n.localeName).format(end),
      );
    }
    return l10n.eventDetailDateRange(
      DateFormat.yMMMMd(l10n.localeName).format(start),
      DateFormat.yMMMMd(l10n.localeName).format(end),
    );
  }

  String _venueText(AppLocalizations l10n) {
    final venue = detail.venue.trim();
    final city = detail.city?.trim() ?? '';
    final base = venue.isEmpty ? l10n.catalogVenueUnknown : venue;
    if (city.isEmpty || base.toLowerCase().contains(city.toLowerCase())) {
      return base;
    }
    return l10n.eventDetailVenueCity(base, city);
  }
}

/// Tab ala web (redesign-05): Line-up / Syarat & Fasilitas / Lokasi dalam
/// satu guliran halaman — hanya panel aktif yang dirender di bawah TabBar.
class _EventDetailTabs extends StatefulWidget {
  const _EventDetailTabs({
    required this.detail,
    required this.venueText,
    this.onOpenRoute,
  });

  final EventDetail detail;
  final String venueText;
  final VoidCallback? onOpenRoute;

  @override
  State<_EventDetailTabs> createState() => _EventDetailTabsState();
}

class _EventDetailTabsState extends State<_EventDetailTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabBar(
          key: const Key('eventDetailTabBar'),
          controller: _tabController,
          // Scrollable agar label panjang "Syarat & Fasilitas" tidak
          // terpotong pada lebar layar ponsel (sepertiga layar terlalu
          // sempit) — lebar tab mengikuti konten, mulai dari kiri.
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              key: const Key('eventDetailTabLineup'),
              text: l10n.eventDetailTabLineup,
            ),
            Tab(
              key: const Key('eventDetailTabTerms'),
              text: l10n.eventDetailTabTerms,
            ),
            Tab(
              key: const Key('eventDetailTabLocation'),
              text: l10n.eventDetailTabLocation,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) => switch (_tabController.index) {
            1 => _TermsPanel(detail: widget.detail),
            2 => _LocationPanel(
              detail: widget.detail,
              venueText: widget.venueText,
              onOpenRoute: widget.onOpenRoute,
            ),
            _ => _LineupPanel(detail: widget.detail),
          },
        ),
      ],
    );
  }
}

/// Kotak fallback promotor (redesign-05): field yang belum dicantumkan
/// promotor tampil rapi, bukan ruang kosong.
class _PromoterEmptyText extends StatelessWidget {
  const _PromoterEmptyText();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Text(
        l10n.eventDetailNotListed,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _LineupPanel extends StatelessWidget {
  const _LineupPanel({required this.detail});

  final EventDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lineup = detail.resolvedLineup;
    final rundown = detail.rundown;

    if (lineup.isEmpty && rundown.isEmpty) {
      return const _PromoterEmptyText();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lineup.isEmpty)
          const _PromoterEmptyText()
        else
          for (final entry in lineup.asMap().entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (entry.key + 1).toString().padLeft(2, '0'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.value.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (entry.value.role.isNotEmpty ||
                            entry.value.time.isNotEmpty)
                          Text(
                            [
                              if (entry.value.role.isNotEmpty) entry.value.role,
                              if (entry.value.time.isNotEmpty) entry.value.time,
                            ].join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 16),
        EyebrowLabel(l10n.eventDetailRundown),
        const SizedBox(height: 10),
        if (rundown.isEmpty)
          const _PromoterEmptyText()
        else
          for (final item in rundown)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    // Cukup lebar untuk "15:00 WIB" mono tanpa patah baris;
                    // waktu kosong dibiarkan sebagai kolom kosong.
                    width: 80,
                    child: Text(
                      item.time,
                      maxLines: 1,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: theme.textTheme.bodyMedium),
                        if (item.description.isNotEmpty)
                          Text(
                            item.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _TermsPanel extends StatelessWidget {
  const _TermsPanel({required this.detail});

  final EventDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(l10n.eventDetailFacilities),
        const SizedBox(height: 10),
        if (detail.facilities.isEmpty)
          const _PromoterEmptyText()
        else
          _BulletList(items: detail.facilities),
        const SizedBox(height: 20),
        EyebrowLabel(l10n.eventDetailRules),
        const SizedBox(height: 10),
        if (detail.rules.isEmpty)
          const _PromoterEmptyText()
        else
          _BulletList(items: detail.rules),
      ],
    );
  }
}

class _LocationPanel extends StatelessWidget {
  const _LocationPanel({
    required this.detail,
    required this.venueText,
    this.onOpenRoute,
  });

  final EventDetail detail;
  final String venueText;
  final VoidCallback? onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasAddress =
        detail.venue.trim().isNotEmpty ||
        (detail.city?.trim().isNotEmpty ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(l10n.eventDetailVenue),
        const SizedBox(height: 10),
        if (hasAddress)
          Text(venueText, style: theme.textTheme.bodyLarge)
        else
          const _PromoterEmptyText(),
        if (onOpenRoute != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('eventDetailRouteButton'),
            onPressed: onOpenRoute,
            icon: const Icon(Icons.directions_outlined, size: 18),
            label: Text(l10n.eventDetailRouteMaps),
          ),
        ],
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Vignette radial "panggung" di atas poster hero (branding-02): Deep
/// Magenta (role secondary) memenuhi tepi poster mengikuti mode tema —
/// kuat di dark, lembut di light. Tidak menerima sentuhan. Dipertahankan
/// apa adanya di redesign-05.
class _StageVignette extends StatelessWidget {
  const _StageVignette();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final edgeAlpha = theme.brightness == Brightness.dark ? 0.60 : 0.28;

    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              theme.colorScheme.secondary.withValues(alpha: 0),
              theme.colorScheme.secondary.withValues(alpha: edgeAlpha),
            ],
            stops: const [0.45, 1.0],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final TicketCategory category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final available = category.quotaAvailable > 0 ? category.quotaAvailable : 0;
    final remaining = available <= 0
        ? l10n.eventDetailCategorySoldOut
        : l10n.eventDetailRemaining(available);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  remaining,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: available <= 0
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatRupiah(category.price),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrganizerCard extends StatelessWidget {
  const _OrganizerCard({required this.detail, required this.organizer});

  final EventDetail detail;
  final OrganizerProfile? organizer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final organizerName = organizer?.name.trim() ?? '';
    final fallbackName = detail.organizationName?.trim() ?? '';
    final name = organizerName.isNotEmpty
        ? organizerName
        : fallbackName.isNotEmpty
        ? fallbackName
        : l10n.eventDetailOrganizerUnknown;
    final verified = organizer?.verificationStatus == 'verified';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: const Icon(Icons.apartment_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (verified) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.eventDetailOrganizerVerified,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (verified)
            Icon(Icons.verified, color: theme.colorScheme.primary, size: 20),
        ],
      ),
    );
  }
}

class _DetailErrorView extends StatelessWidget {
  const _DetailErrorView({required this.kind, required this.onRetry});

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
              key: const Key('eventDetailRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.eventDetailRetry),
            ),
          ],
        ),
      ),
    );
  }
}
