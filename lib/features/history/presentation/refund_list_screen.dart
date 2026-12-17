import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/entrance_fade.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/status_pill.dart';
import '../data/history_models.dart';
import 'history_controllers.dart';
import 'history_status.dart';

/// Halaman status refund (issue 14) — daftar pengembalian dana untuk event
/// yang dibatalkan organizer. Refund yang masih menunggu diproses dibedakan
/// jelas dari yang sudah selesai; bila tidak ada refund, tampil empty state.
///
/// Redesign-03 (rujukan akun-riwayat-01.png): baris refund memakai
/// `StatusPill` per tahap — pending → warning, completed → success dari
/// ThemeExtension `AppSemanticColors`.
class RefundListScreen extends ConsumerStatefulWidget {
  const RefundListScreen({super.key});

  @override
  ConsumerState<RefundListScreen> createState() => _RefundListScreenState();
}

class _RefundListScreenState extends ConsumerState<RefundListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(refundListControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(refundListControllerProvider);

    return Scaffold(
      appBar: AppHeader(
        title: l10n.refundTitle,
        actions: [
          IconButton(
            key: const Key('refundRefreshButton'),
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refundRefresh,
            onPressed: () =>
                ref.read(refundListControllerProvider.notifier).load(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(refundListControllerProvider.notifier).load(),
        child: switch (state) {
          RefundListLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          RefundListFailed(:final kind) => _ErrorView(
            kind: kind,
            onRetry: () =>
                ref.read(refundListControllerProvider.notifier).retry(),
          ),
          RefundListReady(:final refunds) =>
            refunds.isEmpty
                ? _EmptyView(l10n: l10n)
                : _RefundListView(refunds: refunds),
        },
      ),
    );
  }
}

class _RefundListView extends StatelessWidget {
  const _RefundListView({required this.refunds});

  final List<RefundItem> refunds;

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
            key: const Key('refundListView'),
            padding: const EdgeInsets.all(16),
            itemCount: refunds.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _RefundCard(refund: refunds[index], entranceIndex: index),
          ),
        ),
      ],
    );
  }
}

class _RefundCard extends StatelessWidget {
  const _RefundCard({required this.refund, required this.entranceIndex});

  final RefundItem refund;
  final int entranceIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = refundStatusPresentation(refund.stage, l10n);
    final title = refund.resolvedEventName.isEmpty
        ? refund.orderCode
        : refund.resolvedEventName;

    // Kartu memakai surface container + border halus yang sama dengan
    // kartu riwayat; nominal refund adalah angka uang sehingga memakai
    // magenta seperti total riwayat.
    return EntranceFade(
      index: entranceIndex,
      child: Container(
        key: Key('refundCard_${refund.orderCode}'),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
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
                      key: Key('refundEventTitle_${refund.orderCode}'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    key: Key('refundStatus_${refund.orderCode}'),
                    label: status.label,
                    variant: status.pillVariant,
                    icon: status.icon,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${l10n.refundOrderLabel}: ${refund.orderCode}',
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.4,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.refundAmountLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatRupiah(refund.resolvedAmount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (refund.createdAt != null) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.refundRequestedAt(_formatDate(l10n, refund.createdAt!)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
              if (refund.isCompleted && refund.resolvedProcessedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.refundProcessedAt(
                    _formatDate(l10n, refund.resolvedProcessedAt!),
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.4,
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

String _formatDate(AppLocalizations l10n, DateTime date) =>
    DateFormat.yMMMMd(l10n.localeName).add_Hm().format(date.toLocal());

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Empty state mengikuti pola redesign-02 (eyebrow mono + judul
    // display); key refundEmptyTitle dipertahankan pada judulnya.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EyebrowLabel(l10n.historyEyebrow, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              l10n.refundEmptyTitle.toUpperCase(),
              key: const Key('refundEmptyTitle'),
              style: theme.textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.refundEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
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
              key: const Key('refundRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.refundRetry),
            ),
          ],
        ),
      ),
    );
  }
}
