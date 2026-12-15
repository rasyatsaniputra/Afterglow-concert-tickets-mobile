import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/router/app_routes.dart';
import '../data/e_ticket_models.dart';
import 'e_ticket_controller.dart';
import 'ticket_status.dart';

/// Tab Tiket (tiket 11): daftar e-tiket milik user dari `GET /tickets/`.
class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(eticketListControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(eticketListControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketsTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(eticketListControllerProvider.notifier).load(),
        child: switch (state) {
          EticketListLoading() => const Center(child: CircularProgressIndicator()),
          EticketListFailed(:final kind) => _ErrorView(
            kind: kind,
            onRetry: () => ref.read(eticketListControllerProvider.notifier).retry(),
          ),
          EticketListReady(:final tickets) =>
            tickets.isEmpty ? _EmptyView(l10n: l10n) : _ListView(tickets: tickets),
        },
      ),
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.tickets});

  final List<EticketSummary> tickets;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        return _TicketCard(ticket: ticket);
      },
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});

  final EticketSummary ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final code = ticket.resolvedTicketCode;
    // Label & warna dari satu titik pemetaan modul (pola history_status) —
    // status tak dikenal memakai label terlokalisasi, bukan string mentah.
    final statusView = ticketStatusView(ticket.status, l10n);
    final statusLabel = statusView.label;
    final statusColor = ticketStatusColor(statusView.tone, theme);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(AppRoutes.ticketDetailPath(code)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.resolvedEventName.isEmpty
                          ? code
                          : ticket.resolvedEventName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (statusColor ?? theme.colorScheme.outline)
                          .withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (ticket.resolvedCategoryName.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  ticket.resolvedCategoryName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                code,
                key: Key('ticketCode_$code'),
                style: theme.textTheme.bodySmall?.copyWith(
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (ticket.resolvedOwnerName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  ticket.resolvedOwnerName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.confirmation_number_outlined, size: 48),
            const SizedBox(height: 12),
            Text(
              l10n.ticketsEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.ticketsEmptyBody,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const Key('ticketsExploreButton'),
              onPressed: () => context.go(AppRoutes.catalog),
              child: Text(l10n.ticketsExplore),
            ),
          ],
        ),
      ),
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
            Icon(Icons.cloud_off_outlined, size: 48, color: theme.colorScheme.error),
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
