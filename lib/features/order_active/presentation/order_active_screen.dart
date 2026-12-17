import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/presentation/ticket_stub_card.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../checkout/presentation/price_row.dart';
import '../data/order_active_models.dart';
import 'order_active_controller.dart';
import 'order_status.dart';
import 'payment_countdown.dart';

/// Layar order aktif + bayar (Xendit/mock) + sinkronisasi + kuitansi + batal.
///
/// - Detail & total dari `GET /users/active-order`.
/// - Tombol bayar membuka Xendit browser checkout (payment_url absolut)
///   atau mock payment (payment_url relatif, dev mode).
/// - Launcher browser terinjeksi lewat [urlLauncher] — test menggantinya
///   dengan fake, produksi memakai default `url_launcher` (pola detail event).
/// - Tombol refresh / polling auto untuk sinkronisasi status.
/// - Setelah paid, kuitansi dapat dibuka.
/// - Status expired/refunded ditampilkan terlokalisasi dan polling berhenti.
/// - Sebelum bayar dapat dibatalkan.
class OrderActiveScreen extends ConsumerStatefulWidget {
  const OrderActiveScreen({super.key, this.urlLauncher});

  /// Launcher browser eksternal terinjeksi — null berarti pakai default
  /// produksi (`launchUrl` via `url_launcher`).
  final UrlLauncher? urlLauncher;

  @override
  ConsumerState<OrderActiveScreen> createState() => _OrderActiveScreenState();
}

class _OrderActiveScreenState extends ConsumerState<OrderActiveScreen> {
  bool _pollingStarted = false;

  /// Provider aktif — bisa override bila launcher terinjeksi.
  late final NotifierProvider<OrderActiveController, ActiveOrderState>
      _controllerProvider;

  @override
  void initState() {
    super.initState();
    final launcher = widget.urlLauncher;
    _controllerProvider = launcher != null
        ? orderActiveControllerWithLauncher(launcher)
        : orderActiveControllerProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(_controllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    try {
      ref.read(_controllerProvider.notifier).stopPolling();
    } catch (_) {
      // Provider sudah dispose — timer dibersihkan via ref.onDispose
    }
    _pollingStarted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_controllerProvider);

    // Polling status pembayaran sesuai spec "refresh manual/polling":
    // mulai otomatis ketika order pending, berhenti saat terminal/cancel/empty.
    ref.listen<ActiveOrderState>(_controllerProvider, (_, next) {
      if (next is ActiveOrderReady && next.isPending && !_pollingStarted) {
        _pollingStarted = true;
        ref.read(_controllerProvider.notifier).startPolling();
      }
      if (next is! ActiveOrderReady) {
        if (_pollingStarted) {
          _pollingStarted = false;
          try {
            ref.read(_controllerProvider.notifier).stopPolling();
          } catch (_) {}
        }
      } else if (next.isTerminal && _pollingStarted) {
        _pollingStarted = false;
        try {
          ref.read(_controllerProvider.notifier).stopPolling();
        } catch (_) {}
      } else if (!next.isPending && _pollingStarted) {
        _pollingStarted = false;
        try {
          ref.read(_controllerProvider.notifier).stopPolling();
        } catch (_) {}
      }
    });

    return Scaffold(
      appBar: AppHeader(
        title: l10n.orderActiveTitle,
        actions: state is ActiveOrderReady
            ? [
                IconButton(
                  key: const Key('orderActiveRefreshButton'),
                  onPressed: state.syncing
                      ? null
                      : () => ref
                            .read(_controllerProvider.notifier)
                            .refresh(),
                  icon: state.syncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  tooltip: l10n.orderActiveRefresh,
                ),
              ]
            : const [],
      ),
      body: switch (state) {
        ActiveOrderLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        ActiveOrderEmpty() => _EmptyView(l10n: l10n),
        ActiveOrderLoadFailed(:final kind) => _ErrorView(
          kind: kind,
          onRetry: () =>
              ref.read(_controllerProvider.notifier).retry(),
        ),
        ActiveOrderCancelled() => _EmptyView(
          l10n: l10n,
          message: l10n.orderActiveCancelled,
        ),
        ActiveOrderReady() => _ReadyBody(
          state: state,
          controllerProvider: _controllerProvider,
        ),
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.l10n, this.message});

  final AppLocalizations l10n;
  final String? message;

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
              message ?? l10n.orderActiveEmpty,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const Key('orderActiveBrowseButton'),
              onPressed: () => context.go(AppRoutes.catalog),
              child: Text(l10n.orderActiveBrowseCatalog),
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
              key: const Key('orderActiveRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.orderActiveRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyBody extends ConsumerWidget {
  const _ReadyBody({
    required this.state,
    required this.controllerProvider,
  });

  final ActiveOrderReady state;
  final NotifierProvider<OrderActiveController, ActiveOrderState>
      controllerProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final order = state.order;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _BannerCard(order: order, isPending: state.isPending),
        if (state.syncError != null) ...[
          const SizedBox(height: 8),
          ErrorMessage(_rejectionText(state.syncError!, l10n)),
        ],
        const SizedBox(height: 16),
        EyebrowLabel(l10n.orderActiveItems),
        const SizedBox(height: 8),
        for (final item in order.items)
          _ItemRow(
            key: Key('orderActiveItem_${item.resolvedCategoryId}'),
            item: item,
          ),
        const SizedBox(height: 16),
        _TotalsCard(order: order),
        const SizedBox(height: 24),
        if (state.isPending) ...[
          GradientCta(
            key: const Key('orderActivePayButton'),
            label: state.paying ? l10n.orderActivePaying : l10n.orderActivePay,
            onPressed: state.paying || state.cancelling
                ? null
                : () => ref.read(controllerProvider.notifier).pay(),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              key: const Key('orderActiveCancelButton'),
              onPressed: state.cancelling || state.paying
                  ? null
                  : () => _confirmCancel(context, ref),
              child: Text(
                state.cancelling
                    ? l10n.orderActiveCancelling
                    : l10n.orderActiveCancel,
              ),
            ),
          ),
          if (state.payError != null) ...[
            const SizedBox(height: 8),
            ErrorMessage(
              state.payError!.isLaunchFailed
                  ? l10n.orderActivePayLaunchFailed
                  : _rejectionText(state.payError!, l10n),
              key: const Key('orderActivePayError'),
            ),
          ],
          if (state.cancelError != null) ...[
            const SizedBox(height: 8),
            ErrorMessage(_rejectionText(state.cancelError!, l10n)),
          ],
        ],
        if (state.isPaid) ...[
          const SizedBox(height: 8),
          _PaidBadge(l10n: l10n),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              key: const Key('orderActiveReceiptButton'),
              onPressed: state.receiptLoading
                  ? null
                  : () => ref
                        .read(controllerProvider.notifier)
                        .loadReceipt(),
              child: Text(
                state.receiptLoading
                    ? l10n.orderActiveReceiptLoading
                    : l10n.orderActiveReceipt,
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
        ],
        if (state.isExpired) ...[
          const SizedBox(height: 8),
          _TerminalHintRow(
            key: const Key('orderActiveExpiredHint'),
            icon: Icons.timer_off,
            text: l10n.orderActiveExpiredHint,
          ),
        ],
        if (state.isRefunded) ...[
          const SizedBox(height: 8),
          _TerminalHintRow(
            key: const Key('orderActiveRefundedHint'),
            icon: Icons.undo,
            text: l10n.orderActiveRefundedHint,
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.orderActiveCancelTitle),
        content: Text(l10n.orderActiveCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.orderActiveCancelNo),
          ),
          FilledButton(
            key: const Key('orderActiveConfirmCancelButton'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.orderActiveCancelYes),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    await ref.read(controllerProvider.notifier).cancel();
  }
}

/// Widget petunjuk terminal (expired / refunded) — ikon + teks terlokalisasi.
class _TerminalHintRow extends StatelessWidget {
  const _TerminalHintRow({
    required this.icon,
    required this.text,
    super.key,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Banner kartu stub di kepala layar (redesign-04, rujukan checkout-01.png
/// web): eyebrow reservasi, judul display nama event, pill status, kode
/// order mono, dan countdown sisa waktu bayar di kanan atas.
///
/// Countdown hanya untuk order pending — setelah lunas tenggat tidak lagi
/// relevan; teks tenggat absolut tetap tampil kecil di bawah pill sebagai
/// keterangan. Label/ikon/varian pill dari satu titik pemetaan modul
/// (`order_status`) — status tak dikenal memakai label terlokalisasi,
/// bukan string mentah (pola history).
class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.order, required this.isPending});

  final ActiveOrder order;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final presentation = orderActiveStatusPresentation(order.status, l10n);
    final eventName = order.resolvedEventName;
    final expiresAt = order.paymentExpiresAt;

    return TicketStubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EyebrowLabel(l10n.orderActiveBannerEyebrow),
                    if (eventName.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        eventName.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (isPending && expiresAt != null) ...[
                const SizedBox(width: 12),
                PaymentCountdown(
                  key: const Key('orderActiveCountdown'),
                  expiresAt: expiresAt,
                  label: l10n.orderActiveRemainingLabel,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(
                key: const Key('orderActiveStatus'),
                label: presentation.label,
                variant: presentation.pillVariant,
                icon: presentation.icon,
              ),
              Text(
                order.orderCode,
                key: const Key('orderActiveOrderCode'),
                // Peran labelMedium adalah mono (JetBrains Mono).
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          if (expiresAt != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _deadlineText(expiresAt, l10n),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, super.key});

  final OrderLineItem item;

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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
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
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.order});

  final ActiveOrder order;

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
          PriceRow(
            label: l10n.checkoutPlatformFee,
            value: order.platformFee,
          ),
          Divider(
            height: 16,
            thickness: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          PriceRow(
            label: l10n.checkoutTotal,
            value: order.finalAmount,
            emphasized: true,
            color: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _PaidBadge extends StatelessWidget {
  const _PaidBadge({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Status Lunas beraksen success dari ThemeExtension (branding-03).
    final success = theme.extension<AppSemanticColors>()!.success;
    return Row(
      children: [
        Icon(Icons.verified, size: 18, color: success),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n.orderActivePaidHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.receipt});

  final OrderReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      key: const Key('orderActiveReceiptCard'),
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
                l10n.orderActiveReceiptTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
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
              _paymentMethodText(l10n, receipt),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (receipt.paidAt != null) ...[
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMMd(l10n.localeName)
                  .add_Hm()
                  .format(receipt.paidAt!.toLocal()),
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
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          Divider(
            height: 16,
            color: theme.colorScheme.outlineVariant,
          ),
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
          PriceRow(
            label: l10n.checkoutTotal,
            value: receipt.finalAmount,
            emphasized: true,
          ),
        ],
      ),
    );
  }

  String _paymentMethodText(
    AppLocalizations l10n,
    OrderReceipt r,
  ) => formatPaymentMethod(l10n, r.paymentMethod, r.paymentChannel);
}

String _deadlineText(DateTime expiresAt, AppLocalizations l10n) {
  final local = expiresAt.toLocal();
  final fmt = DateFormat.yMMMMd(l10n.localeName).add_Hm().format(local);
  return l10n.orderActiveDeadline(fmt);
}

String _rejectionText(ActiveOrderRejection r, AppLocalizations l10n) =>
    r.serverMessage ?? apiErrorText(r.kind, l10n);
