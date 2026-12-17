import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/event_poster.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/presentation/ticket_stub_card.dart';
import '../../../core/router/app_routes.dart';
import '../data/e_ticket_models.dart';
import 'e_ticket_controller.dart';
import 'ticket_status.dart';

/// Tab Tiket (tiket 11): daftar e-tiket milik user dari `GET /tickets/`.
///
/// Redesign-02 (Q22): daftar dipecah jadi TabBar 3 segmen — Siap Masuk
/// (`active`), Sudah Dipindai (`used`), Dibatalkan (`cancelled` +
/// `refunded`). Pemecahan dilakukan di klien dari satu daftar penuh;
/// `Key` lama (`ticketCode_*`, `ticketsExploreButton`, dst.) dipertahankan.
class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: TicketSegment.values.length,
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(eticketListControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(eticketListControllerProvider);
    final readyData = state is EticketListReady ? state : null;

    return Scaffold(
      appBar: AppHeader(
        title: l10n.ticketsTitle,
        // TabBar hanya muncul saat data siap; loading/gagal tanpa segmen
        // supaya tidak ada tab yang bisa diklik sebelum datanya ada.
        bottom: readyData == null
            ? null
            : TabBar(
                key: const Key('ticketsTabBar'),
                controller: _tabController,
                tabs: [
                  for (final segment in TicketSegment.values)
                    Tab(
                      key: Key('ticketTab_${segment.name}'),
                      text: _segmentLabel(segment, l10n),
                    ),
                ],
              ),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(eticketListControllerProvider.notifier).load(),
        child: switch (state) {
          EticketListLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          EticketListFailed(:final kind) => _ErrorView(
            kind: kind,
            onRetry: () =>
                ref.read(eticketListControllerProvider.notifier).retry(),
          ),
          EticketListReady(:final tickets) => TabBarView(
            controller: _tabController,
            children: [
              for (final segment in TicketSegment.values)
                _SegmentTicketList(
                  segment: segment,
                  tickets: tickets
                      .where(
                        (t) =>
                            ticketStatusView(t.status, l10n).segment == segment,
                      )
                      .toList(),
                  overallEmpty: tickets.isEmpty,
                ),
            ],
          ),
        },
      ),
    );
  }
}

String _segmentLabel(TicketSegment segment, AppLocalizations l10n) =>
    switch (segment) {
      TicketSegment.ready => l10n.ticketsTabReady,
      TicketSegment.used => l10n.ticketsTabUsed,
      TicketSegment.cancelled => l10n.ticketsTabCancelled,
    };

class _SegmentTicketList extends StatelessWidget {
  const _SegmentTicketList({
    required this.segment,
    required this.tickets,
    required this.overallEmpty,
  });

  final TicketSegment segment;
  final List<EticketSummary> tickets;

  /// Daftar keseluruhan kosong (bukan hanya segmen ini): empty state
  /// memakai copy lama + CTA katalog; segmen kosong lain memakai copy
  /// per-segmen tanpa CTA.
  final bool overallEmpty;

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return _SegmentEmptyView(segment: segment, overallEmpty: overallEmpty);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _TicketPassCard(ticket: tickets[index]),
    );
  }
}

/// Kartu pass full-width (redesign-02, rujukan tiket-01.png): berbasis
/// `TicketStubCard`, slot gambar event di kiri, `StatusPill`, kode e-tiket
/// mono, tombol utama "Tampilkan QR" ke detail, dan transfer sebagai aksi
/// sekunder khusus tiket aktif.
///
/// Catatan: respons `GET /tickets/` belum mengirim gambar event
/// ([EticketSummary] tanpa field gambar), jadi slot poster memakai
/// placeholder gradien yang sama dengan kartu katalog untuk URL kosong.
class _TicketPassCard extends StatelessWidget {
  const _TicketPassCard({required this.ticket});

  final EticketSummary ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final code = ticket.resolvedTicketCode;
    // Label & varian pill dari satu titik pemetaan modul (ticket_status).
    final statusView = ticketStatusView(ticket.status, l10n);

    void openDetail() => context.push(AppRoutes.ticketDetailPath(code));

    // Transfer dari daftar membuka detail dengan lembar transfer langsung
    // terbuka (parameter `transfer` pada route) — tombolnya hanya untuk
    // tiket aktif, jadi path ini selalu sampai ke lembar yang aktif.
    void openTransfer() =>
        context.push(AppRoutes.ticketDetailPath(code, transfer: true));

    return TicketStubCard(
      onTap: openDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: const SizedBox(
                  width: 84,
                  height: 84,
                  child: EventPoster(posterUrl: null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(
                      label: statusView.label,
                      variant: statusView.pillVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ticket.resolvedEventName.isEmpty
                          ? code
                          : ticket.resolvedEventName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (ticket.resolvedCategoryName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ticket.resolvedCategoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        // labelMedium adalah peran mono (JetBrains Mono)
                        // di app_theme — kode/kategori tampil mono. Warna
                        // metadata netral: magenta tidak pernah jadi teks
                        // isi (spec branding) dan gagal kontras teks normal
                        // di permukaan terang.
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                    if (ticket.resolvedOwnerName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ticket.resolvedOwnerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          EyebrowLabel(l10n.ticketDetailCode),
          const SizedBox(height: 4),
          Text(
            code,
            key: Key('ticketCode_$code'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: Key('ticketShowQrButton_$code'),
                  onPressed: openDetail,
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(l10n.ticketsShowQr),
                ),
              ),
              // Transfer hanya untuk tiket aktif (di detail pun tombol
              // transfer nonaktif untuk status lain); aksinya membuka
              // detail dengan lembar transfer langsung terbuka. Kuitansi
              // tidak ditampilkan di sini: rutenya butuh kode order yang
              // tidak dikirim respons daftar tiket; kuitansi tetap di
              // tab Riwayat.
              if (ticket.isActive) ...[
                const SizedBox(width: 8),
                IconButton(
                  key: Key('ticketTransferButton_$code'),
                  tooltip: l10n.ticketDetailTransfer,
                  onPressed: openTransfer,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Empty state per segmen mengikuti pola `placeholder_screen` hasil
/// redesign (eyebrow mono + judul display + CTA): layar placeholder itu
/// sendiri baru di-restyle pada redesign-07, jadi pola yang sama diterapkan
/// lokal di sini tanpa mengubah placeholder_screen.
class _SegmentEmptyView extends StatelessWidget {
  const _SegmentEmptyView({required this.segment, required this.overallEmpty});

  final TicketSegment segment;
  final bool overallEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final (title, body) = overallEmpty
        ? (l10n.ticketsEmptyTitle, l10n.ticketsEmptyBody)
        : switch (segment) {
            TicketSegment.ready => (
              l10n.ticketsEmptyReadyTitle,
              l10n.ticketsEmptyReadyBody,
            ),
            TicketSegment.used => (
              l10n.ticketsEmptyUsedTitle,
              l10n.ticketsEmptyUsedBody,
            ),
            TicketSegment.cancelled => (
              l10n.ticketsEmptyCancelledTitle,
              l10n.ticketsEmptyCancelledBody,
            ),
          };

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 120, 32, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EyebrowLabel(
                l10n.ticketsEmptyEyebrow,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                title.toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (overallEmpty) ...[
                const SizedBox(height: 24),
                // GradientCta khusus aksi pembelian; CTA katalog tetap
                // FilledButton tonal seperti sebelumnya.
                FilledButton.tonal(
                  key: const Key('ticketsExploreButton'),
                  onPressed: () => context.go(AppRoutes.catalog),
                  child: Text(l10n.ticketsExplore),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.kind, required this.onRetry});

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
              key: const Key('ticketsRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.ticketsRetry),
            ),
          ],
        ),
      ),
    );
  }
}
