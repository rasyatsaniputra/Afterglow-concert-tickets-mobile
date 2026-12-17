import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/entrance_fade.dart';
import '../../../core/presentation/event_poster.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/router/app_routes.dart';
import '../data/catalog_event.dart';
import 'sold_out_badge.dart';

/// Mode susunan kartu event (redesign-10).
///
/// - [list]: kartu tunggal lebar penuh — mode bawaan layar katalog pada
///   ponsel dan daftar bookmark; tinggi kartu mengikuti isi.
/// - [grid]: kartu berdiri di dalam tile bersisi dua (tablet/landscape);
///   kartu mengisi tinggi tile yang sudah dihitung pemanggil.
/// - [carousel]: kartu di dalam baris horizontal dengan lebar sebagian
///   viewport — disiapkan untuk section Featured mendatang.
enum CatalogEventCardLayout { list, grid, carousel }

/// Kartu event vertikal ala web (redesign-10, referensi katalog-02/03):
/// poster rasio tetap 3:4 lebar penuh dengan badge di atasnya, lalu blok
/// teks (organizer, tanggal + kota, judul, venue), hairline, harga mulai,
/// dan CTA "Beli Tiket" yang membuka checkout. Ketuk kartu di luar CTA
/// tetap membuka halaman detail event. Slot [action] dan animasi masuk
/// [entranceIndex] dipertahankan untuk pemanggil lama.
class CatalogEventCard extends StatefulWidget {
  const CatalogEventCard({
    required this.event,
    this.layout = CatalogEventCardLayout.list,
    this.action,
    this.entranceIndex,
    super.key,
  });

  final CatalogEvent event;

  /// Mode susunan kartu — memengaruhi cara tinggi kartu diselesaikan
  /// (intrinsik pada mode list, mengisi slot pada grid/carousel).
  final CatalogEventCardLayout layout;

  /// Aksi tambahan di sudut kanan-atas poster (mis. hapus bookmark pada
  /// daftar tersimpan); katalog biasa tidak memakainya.
  final Widget? action;

  /// Indeks untuk animasi masuk fade/slide ringan di katalog (redesign-01);
  /// null bila kartu dipakai tanpa animasi masuk (mis. daftar bookmark).
  final int? entranceIndex;

  @override
  State<CatalogEventCard> createState() => _CatalogEventCardState();
}

class _CatalogEventCardState extends State<CatalogEventCard> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final layout = widget.layout;
    final action = widget.action;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final startsAt = event.startsAt;

    // Skeleton tanggal seragam di seluruh layar (issue 09): bulan penuh
    // tanpa jam di kartu katalog, sama keputusan dengan tanggal detail.
    final dateText = startsAt == null
        ? l10n.catalogDateTba
        : DateFormat.yMMMMd(l10n.localeName).format(startsAt.toLocal());
    final city = event.city?.trim();
    // Tanggal + kota satu baris metadata; kota opsional karena daftar
    // bookmark tidak mengirim `kota`.
    final metaText = city == null || city.isEmpty
        ? dateText
        : '$dateText · $city';
    final venue = event.venue.trim().isEmpty
        ? l10n.catalogVenueUnknown
        : event.venue;
    final organizer = event.organizationName?.trim();
    final hasPrice = event.minPrice > 0;
    final genre = event.genre?.trim();
    final eventId = event.id;
    final soldOut = event.soldOut;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              EventPoster(posterUrl: event.posterUrl, iconSize: 48),
              if (soldOut)
                Positioned(
                  top: 8,
                  left: 8,
                  child: SoldOutBadge(label: l10n.catalogSoldOut),
                )
              else if (genre != null && genre.isNotEmpty)
                Positioned(
                  top: 8,
                  left: 8,
                  child: StatusPill(
                    label: genre,
                    variant: StatusPillVariant.secondary,
                  ),
                ),
              if (action != null)
                Positioned(top: 8, right: 8, child: _ActionSlot(action: action)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (organizer != null && organizer.isNotEmpty) ...[
                StatusPill(
                  label: organizer,
                  variant: StatusPillVariant.neutral,
                  icon: Icons.verified_outlined,
                ),
                const SizedBox(height: 8),
              ],
              Text(
                metaText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                venue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        // Mode grid/carousel menempatkan blok harga + CTA di dasar
        // tile (Spacer di kolom terluar); mode list membiarkan tinggi
        // kartu mengikuti isi.
        if (layout != CatalogEventCardLayout.list) const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 1, thickness: 1),
              const SizedBox(height: 10),
              if (hasPrice) ...[
                Text(
                  l10n.catalogPriceFromLabel.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(event.minPrice),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else
                Text(
                  l10n.catalogPriceUnavailable,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (!soldOut && eventId != null) ...[
                const SizedBox(height: 12),
                GradientCta(
                  key: Key('catalogBuyButton_$eventId'),
                  label: l10n.catalogBuyTickets,
                  onPressed: () =>
                      context.push(AppRoutes.checkoutPath(eventId)),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: eventId == null
            ? null
            : () => context.push(AppRoutes.eventDetailPath(eventId)),
        child: layout == CatalogEventCardLayout.list
            ? IntrinsicHeight(child: content)
            : content,
      ),
    );

    // Press-state ringan (redesign-01): kartu sedikit menyusut selama
    // disentuh, di samping splash InkWell bawaan. Animasi masuk hanya
    // bila pemanggil memberi indeks (daftar katalog).
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pressedCard = Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 120),
        child: card,
      ),
    );
    final entranceIndex = widget.entranceIndex;
    if (entranceIndex == null) return pressedCard;
    return EntranceFade(index: entranceIndex, child: pressedCard);
  }
}

/// Latar bulat untuk aksi kartu (hapus bookmark) di atas poster — tetap
/// terbaca di atas poster gelap maupun terang.
class _ActionSlot extends StatelessWidget {
  const _ActionSlot({required this.action});

  final Widget action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.92),
        shape: BoxShape.circle,
      ),
      child: action,
    );
  }
}

/// Lebar layar (dp) saat daftar kartu beralih ke grid dua kolom.
const double _gridBreakpointDp = 600;

/// Estimasi tinggi blok teks kartu untuk menghitung tinggi tile grid,
/// dihitung longgar agar isi tidak pernah terpotong. Rincian komponennya
/// dipisah agar mudah diaudit saat salah satu baris berubah tinggi.
const double _gridTextBlockExtent = 12 // padding atas blok teks
    + 28 // badge organizer
    + 8
    + 18 // baris tanggal · kota
    + 4
    + 52 // judul Anton dua baris
    + 4
    + 18 // venue
    + 12 // jarak ke hairline
    + 1 // hairline
    + 10
    + 16 // label mono MULAI DARI
    + 2
    + 22 // harga
    + 12
    + 48 // CTA gradien
    + 12; // padding bawah

/// Tinggi tile grid untuk lebar kartu [tileWidth]: poster 3:4 plus blok
/// teks yang dihitung longgar.
double catalogEventGridTileExtent(double tileWidth) =>
    tileWidth * 4 / 3 + _gridTextBlockExtent;

/// Rentang lebar kartu carousel sebagai fraksi viewport — kartu berikutnya
/// harus selalu terlihat sebagian di tepi kanan (peek effect).
const double _carouselMinFraction = 0.75;
const double _carouselMaxFraction = 0.85;

/// Fraksi yang dipakai hari ini, dijaga di dalam rentang peek di atas.
const double _carouselFraction = 0.8;

/// Lebar kartu carousel sebagai fraksi viewport — hasilnya selalu di
/// rentang 75–85% supaya kartu berikutnya terlihat sebagian (peek).
double catalogEventCarouselWidth(double viewportWidth) =>
    viewportWidth * _carouselFraction.clamp(
      _carouselMinFraction,
      _carouselMaxFraction,
    );

/// Sliver daftar kartu event yang memilih sendiri modenya dari lebar
/// viewport: satu kolom penuh di ponsel, grid dua kolom saat lebar
/// ≥ 600 dp (LayoutBuilder sliver). Footer muat halaman (bila ada)
/// menyusul di bawah daftar pada kedua mode.
class CatalogEventCardsSliver extends StatelessWidget {
  const CatalogEventCardsSliver({
    required this.events,
    required this.footer,
    super.key,
  });

  final List<CatalogEvent> events;

  /// Widget footer di bawah daftar (indikator/tombol muat halaman);
  /// null bila tidak ada footer.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final crossExtent = constraints.crossAxisExtent;
        final grid = crossExtent >= _gridBreakpointDp;
        final body = grid
            ? SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: catalogEventGridTileExtent(
                    (crossExtent - 12) / 2,
                  ),
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => CatalogEventCard(
                    event: events[index],
                    layout: CatalogEventCardLayout.grid,
                    entranceIndex: index,
                  ),
                  childCount: events.length,
                ),
              )
            : SliverList.builder(
                itemCount: events.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(
                    bottom: index == events.length - 1 ? 0 : 12,
                  ),
                  child: CatalogEventCard(
                    event: events[index],
                    entranceIndex: index,
                  ),
                ),
              );
        final footer = this.footer;
        if (footer == null) return body;
        return SliverMainAxisGroup(slivers: [body, footer]);
      },
    );
  }
}

/// Baris carousel kartu vertikal: gulir horizontal dengan lebar kartu
/// 75–85% viewport sehingga kartu berikutnya terlihat sebagian di tepi
/// kanan. Siap dipakai section Featured ketika sumber datanya tersedia;
/// tiket ini hanya memverifikasinya lewat demo komponen.
class CatalogEventCardCarousel extends StatelessWidget {
  const CatalogEventCardCarousel({required this.events, super.key});

  final List<CatalogEvent> events;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = catalogEventCarouselWidth(
          constraints.maxWidth,
        );
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: events.length,
          separatorBuilder: (context, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) => SizedBox(
            width: cardWidth,
            child: CatalogEventCard(
              event: events[index],
              layout: CatalogEventCardLayout.carousel,
              entranceIndex: index,
            ),
          ),
        );
      },
    );
  }
}
