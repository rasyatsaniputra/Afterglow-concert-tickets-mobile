import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/entrance_fade.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/router/app_routes.dart';
import '../data/history_models.dart';
import 'history_controllers.dart';
import 'history_status.dart';

/// Tab Riwayat (issue 13) — daftar seluruh order customer dengan status.
/// Tap kartu membuka detail order lama + kuitansi + resend e-tiket (issue 13).
/// Tombol appbar membuka daftar refund (issue 14).
///
/// Redesign-03 (rujukan akun-riwayat-01.png): header eyebrow mono
/// "Hub Penonton", baris kartu berisi tanggal mono, nama event,
/// `StatusPill` status order, dan total magenta; jalur ke kuitansi (tap
/// kartu) dan refund (tombol appbar) dipertahankan.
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
      appBar: AppHeader(
        title: l10n.historyTitle,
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
            onPressed: () =>
                ref.read(historyListControllerProvider.notifier).load(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(historyListControllerProvider.notifier).load(),
        child: switch (state) {
          HistoryListLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          HistoryListFailed(:final kind) => _ErrorView(
            kind: kind,
            onRetry: () =>
                ref.read(historyListControllerProvider.notifier).retry(),
          ),
          HistoryListReady(:final orders) =>
            orders.isEmpty
                ? _EmptyView(l10n: l10n)
                : _OrdersListView(orders: orders),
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
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: EyebrowLabel(l10n.historyEyebrow),
        ),
        Expanded(
          child: ListView.separated(
            key: const Key('historyListView'),
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _HistoryOrderCard(order: orders[index], entranceIndex: index),
          ),
        ),
      ],
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  const _HistoryOrderCard({required this.order, required this.entranceIndex});

  final HistoryOrderSummary order;
  final int entranceIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = historyStatusPresentation(order.status, l10n);

    final title = order.resolvedEventName.isEmpty
        ? order.orderCode
        : order.resolvedEventName;

    // Kartu memakai surface container + border halus (pola branding-02);
    // kode & tanggal memakai peran labelMedium (mono JetBrains Mono di
    // app_theme), total memakai primary magenta — harga adalah satu dari
    // peran magenta yang diizinkan spec branding.
    return EntranceFade(
      index: entranceIndex,
      child: Material(
        color: theme.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          key: Key('historyOrderCard_${order.orderCode}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () =>
              context.push(AppRoutes.historyDetailPath(order.orderCode)),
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
                    StatusPill(
                      key: Key('historyOrderStatus_${order.orderCode}'),
                      label: status.label,
                      variant: status.pillVariant,
                      icon: status.icon,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  order.orderCode,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.4,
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
                Row(
                  children: [
                    if (order.createdAt != null)
                      Text(
                        DateFormat.yMMMMd(l10n.localeName)
                            .format(order.createdAt!.toLocal()),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 0.4,
                        ),
                      ),
                    const Spacer(),
                    Text(
                      formatRupiah(order.finalAmount),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
    final theme = Theme.of(context);

    // Empty state mengikuti pola redesign-02 (eyebrow mono + judul
    // display): judul sama dengan copy lama, hanya uppercase visual.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EyebrowLabel(l10n.historyEyebrow, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              l10n.historyEmptyTitle.toUpperCase(),
              style: theme.textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.historyEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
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
