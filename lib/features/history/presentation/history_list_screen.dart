import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/router/app_routes.dart';
import '../data/history_models.dart';
import 'history_controllers.dart';
import 'history_status.dart';

/// Tab Riwayat (issue 13) — daftar seluruh order customer dengan status.
/// Tap kartu membuka detail order lama + kuitansi + resend e-tiket (issue 13).
/// Tombol appbar membuka daftar refund (issue 14).
class HistoryListScreen extends ConsumerStatefulWidget {
  const HistoryListScreen({super.key});

  @override
  ConsumerState<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends ConsumerState<HistoryListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(historyListControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(historyListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            key: const Key('historyRefundsButton'),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: l10n.refundTitle,
            onPressed: () => context.push(AppRoutes.refunds),
          ),
          IconButton(
            key: const Key('historyRefreshButton'),
            icon: const Icon(Icons.refresh),
            tooltip: l10n.historyRefresh,
            onPressed: () => ref.read(historyListControllerProvider.notifier).load(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(historyListControllerProvider.notifier).load(),
        child: switch (state) {
          HistoryListLoading() => const Center(child: CircularProgressIndicator()),
          HistoryListFailed(:final kind) => _ErrorView(
              kind: kind,
              onRetry: () =>
                  ref.read(historyListControllerProvider.notifier).retry(),
            ),
          HistoryListReady(:final orders) =>
            orders.isEmpty ? _EmptyView(l10n: l10n) : _OrdersListView(orders: orders),
        },
      ),
    );
  }
}

class _OrdersListView extends StatelessWidget {
  const _OrdersListView({required this.orders});

  final List<HistoryOrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const Key('historyListView'),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _HistoryOrderCard(order: orders[index]),
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  const _HistoryOrderCard({required this.order});

  final HistoryOrderSummary order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = historyStatusPresentation(order.status, l10n, theme);

    final title = order.resolvedEventName.isEmpty ? order.orderCode : order.resolvedEventName;

    // Kartu memakai surface container + border halus (pola branding-02).
    return Material(
      color: theme.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        key: Key('historyOrderCard_${order.orderCode}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(AppRoutes.historyDetailPath(order.orderCode)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      key: Key('historyOrderTitle_${order.orderCode}'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (status.color ?? theme.colorScheme.outline)
                          .withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(status.icon, size: 12, color: status.color),
                        const SizedBox(width: 4),
                        Text(
                          status.label,
                          key: Key('historyOrderStatus_${order.orderCode}'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: status.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                order.orderCode,
                style: theme.textTheme.bodySmall?.copyWith(
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (order.items.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.historyItemsSummary(order.items.length),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatRupiah(order.finalAmount),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
            const Icon(Icons.receipt_long_outlined, size: 48),
            const SizedBox(height: 12),
            Text(
              l10n.historyEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(l10n.historyEmptyBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const Key('historyBrowseButton'),
              onPressed: () => context.go(AppRoutes.catalog),
              child: Text(l10n.historyBrowseCatalog),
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
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            ErrorMessage(apiErrorText(kind, l10n)),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('historyRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.historyRetry),
            ),
          ],
        ),
      ),
    );
  }
}
