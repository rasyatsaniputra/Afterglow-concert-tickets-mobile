import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../checkout/presentation/price_row.dart';
import '../data/history_models.dart';
import 'history_controllers.dart';
import 'history_status.dart';

/// Detail order lama + kuitansi + resend e-tiket (issue 13).
///
/// Dibuka dari riwayat (`/history/:code`). Menampilkan:
/// - ringkasan order (status, event, item, total)
/// - kuitansi jika paid (otomatis dimuat)
/// - tombol resend e-tiket ke email dengan dialog konfirmasi (issue 13)
class HistoryDetailScreen extends ConsumerStatefulWidget {
  const HistoryDetailScreen({required this.orderCode, super.key});

  final String orderCode;

  @override
  ConsumerState<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends ConsumerState<HistoryDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(historyDetailControllerProvider.notifier).load(widget.orderCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(historyDetailControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyDetailTitle)),
      body: switch (state) {
        HistoryDetailLoading() => const Center(child: CircularProgressIndicator()),
        HistoryDetailFailed(:final kind) => _ErrorView(
            kind: kind,
            onRetry: () => ref
                .read(historyDetailControllerProvider.notifier)
                .retry(widget.orderCode),
          ),
        HistoryDetailReady() => _ReadyBody(state: state, orderCode: widget.orderCode),
      },
    );
  }
}

class _ReadyBody extends ConsumerWidget {
  const _ReadyBody({required this.state, required this.orderCode});

  final HistoryDetailReady state;
  final String orderCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final order = state.order;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StatusCard(order: order),
        const SizedBox(height: 12),
        if (order.resolvedEventName.isNotEmpty) ...[
          Text(
            order.resolvedEventName,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          order.orderCode,
          key: const Key('historyDetailOrderCode'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        if (order.createdAt != null) ...[
          const SizedBox(height: 6),
          Text(
            DateFormat.yMMMMd(l10n.localeName).add_Hm().format(order.createdAt!.toLocal()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (order.paymentExpiresAt != null && order.isPending) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.historyDetailDeadline(
                    DateFormat.yMMMMd(l10n.localeName)
                        .add_Hm()
                        .format(order.paymentExpiresAt!.toLocal()),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.historyDetailItems,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        for (final item in order.items)
          _ItemRow(
            key: Key('historyDetailItem_${item.categoryId ?? item.categoryIdAlt ?? item.hashCode}'),
            item: item,
          ),
        const SizedBox(height: 16),
        _TotalsCard(order: order),
        const SizedBox(height: 20),
        if (order.canViewReceipt) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              key: const Key('historyDetailReceiptButton'),
              onPressed: state.receiptLoading
                  ? null
                  : () => ref.read(historyDetailControllerProvider.notifier).loadReceipt(),
              child: Text(
                state.receiptLoading
                    ? l10n.historyDetailReceiptLoading
                    : (state.receipt == null
                        ? l10n.historyDetailReceipt
                        : l10n.historyDetailReceiptReload),
              ),
            ),
          ),
          if (state.receiptError != null) ...[
            const SizedBox(height: 8),
            ErrorMessage(_rejectionText(state.receiptError!, l10n)),
          ],
          if (state.receipt != null) ...[
            const SizedBox(height: 12),
            _ReceiptCard(receipt: state.receipt!),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('historyDetailResendButton'),
              onPressed: state.resending
                  ? null
                  : () => _confirmResend(context, ref),
              icon: state.resending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.email_outlined),
              label: Text(
                state.resending
                    ? l10n.historyDetailResending
                    : l10n.historyDetailResend,
              ),
            ),
          ),
          if (state.resendError != null) ...[
            const SizedBox(height: 8),
            ErrorMessage(_rejectionText(state.resendError!, l10n)),
          ],
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _confirmResend(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.historyDetailResendTitle),
        content: Text(l10n.historyDetailResendBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.historyDetailResendNo),
          ),
          FilledButton(
            key: const Key('historyDetailConfirmResendButton'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.historyDetailResendYes),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    final ok = await ref.read(historyDetailControllerProvider.notifier).resend();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.historyDetailResendSuccess)),
      );
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.order});

  final HistoryOrderDetail order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = historyStatusPresentation(order.status, l10n, theme);

    // Kartu memakai surface container + border halus (pola branding-02);
    // status "Lunas" membawa tint success dari ThemeExtension.
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: status.background ?? theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(status.icon, color: status.color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              status.label,
              key: const Key('historyDetailStatus'),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: status.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, super.key});

  final HistoryLineItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.resolvedCategoryName,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${item.qty} × ${formatRupiah(item.resolvedPrice)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatRupiah(item.resolvedSubtotal),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.order});

  final HistoryOrderDetail order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          PriceRow(label: l10n.checkoutSubtotal, value: order.totalAmount),
          if (order.discountAmount > 0) ...[
            const SizedBox(height: 6),
            PriceRow(
              label: l10n.checkoutDiscount,
              value: order.discountAmount,
              prefixed: true,
              color: theme.colorScheme.primary,
            ),
          ],
          const SizedBox(height: 6),
          PriceRow(label: l10n.checkoutPlatformFee, value: order.platformFee),
          Divider(height: 16, thickness: 1, color: theme.colorScheme.outlineVariant),
          PriceRow(label: l10n.checkoutTotal, value: order.finalAmount, emphasized: true),
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.receipt});

  final HistoryReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      key: const Key('historyDetailReceiptCard'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                l10n.historyDetailReceiptTitle,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            receipt.orderCode,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          if (receipt.paymentMethod != null || receipt.paymentChannel != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.historyDetailPaymentMethod(
                receipt.paymentMethod ?? '',
                receipt.paymentChannel ?? '',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (receipt.paidAt != null) ...[
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMMd(l10n.localeName).add_Hm().format(receipt.paidAt!.toLocal()),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (final item in receipt.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.resolvedCategoryName} × ${item.qty}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    formatRupiah(item.resolvedSubtotal),
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          Divider(height: 16, color: theme.colorScheme.outlineVariant),
          PriceRow(label: l10n.checkoutSubtotal, value: receipt.totalAmount),
          if (receipt.discountAmount > 0) ...[
            const SizedBox(height: 6),
            PriceRow(
              label: l10n.checkoutDiscount,
              value: receipt.discountAmount,
              prefixed: true,
              color: theme.colorScheme.primary,
            ),
          ],
          const SizedBox(height: 6),
          PriceRow(label: l10n.checkoutPlatformFee, value: receipt.platformFee),
          Divider(height: 16, color: theme.colorScheme.outlineVariant),
          PriceRow(label: l10n.checkoutTotal, value: receipt.finalAmount, emphasized: true),
        ],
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
              key: const Key('historyDetailRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.historyDetailRetry),
            ),
          ],
        ),
      ),
    );
  }
}

String _rejectionText(HistoryRejection r, AppLocalizations l10n) =>
    r.serverMessage ?? apiErrorText(r.kind, l10n);
