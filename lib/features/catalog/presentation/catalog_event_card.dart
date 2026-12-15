import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/router/app_routes.dart';
import '../data/catalog_event.dart';
import 'event_poster.dart';
import 'sold_out_badge.dart';

/// Kartu event katalog sesuai mockup referensi (bagian 03): badge kategori
/// di atas poster, nama, tanggal, venue, harga mulai dari, dan CTA
/// "Beli Tiket" yang langsung membuka checkout. Ketuk kartu di luar CTA
/// tetap membuka halaman detail event.
class CatalogEventCard extends StatelessWidget {
  const CatalogEventCard({required this.event, this.action, super.key});

  final CatalogEvent event;

  /// Aksi tambahan di kanan judul (mis. hapus bookmark pada daftar
  /// tersimpan); katalog biasa tidak memakainya.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final startsAt = event.startsAt;
    // Skeleton tanggal seragam di seluruh layar (issue 09): bulan penuh
    // tanpa jam di kartu katalog, sama keputusan dengan tanggal detail.
    final dateText = startsAt == null
        ? l10n.catalogDateTba
        : DateFormat.yMMMMd(l10n.localeName).format(startsAt.toLocal());
    final venue = event.venue.trim().isEmpty
        ? l10n.catalogVenueUnknown
        : event.venue;
    final price = event.minPrice > 0
        ? l10n.catalogPriceFrom(formatRupiah(event.minPrice))
        : l10n.catalogPriceUnavailable;
    final genre = event.genre?.trim();
    final eventId = event.id;
    final soldOut = event.soldOut;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: eventId == null
            ? null
            : () => context.push(AppRoutes.eventDetailPath(eventId)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 132,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EventPoster(posterUrl: event.posterUrl),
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
                        child: _GenreBadge(label: genre),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              event.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (action != null) ...[
                            const SizedBox(width: 4),
                            action!,
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        icon: Icons.calendar_today_outlined,
                        text: dateText,
                      ),
                      const SizedBox(height: 4),
                      _InfoRow(icon: Icons.place_outlined, text: venue),
                      const SizedBox(height: 12),
                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Pill kategori di atas poster — Deep Magenta (secondary) sesuai mockup.
class _GenreBadge extends StatelessWidget {
  const _GenreBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondary,
        ),
      ),
    );
  }
}
