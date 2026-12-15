import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../checkout/data/checkout_models.dart';
import 'price_row.dart';

/// Argumen navigasi ke layar ringkasan pesanan — pesanan hasil checkout
/// beserta nama event untuk konteks tampilan.
class CheckoutSuccessArgs {
  const CheckoutSuccessArgs({required this.order, required this.eventName});

  final CheckoutOrder order;
  final String eventName;
}

/// Layar ringkasan pesanan (tiket 09): kode order hasil checkout, status,
/// rincian harga (subtotal − potongan + biaya = total), dan batas waktu
/// pembayaran. Pembayaran sendiri menyusul pada tiket 10.
class CheckoutSuccessScreen extends StatelessWidget {
  const CheckoutSuccessScreen({required this.args, super.key});

  final CheckoutSuccessArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final order = args.order;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkoutSuccessTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.checkoutSuccessTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _deadlineText(l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          _OrderCodeCard(order: order, eventName: args.eventName),
          const SizedBox(height: 16),
          Text(
            l10n.checkoutSuccessItems,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _TotalsCard(order: order),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('checkoutSuccessOrderActiveButton'),
              onPressed: () => context.go(AppRoutes.orderActive),
              child: Text(l10n.orderActiveTitle),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              key: const Key('checkoutSuccessBackButton'),
              onPressed: () => context.go(AppRoutes.catalog),
              child: Text(l10n.checkoutSuccessBack),
            ),
          ),
        ],
      ),
    );
  }

  String _deadlineText(AppLocalizations l10n) {
    final deadline = args.order.paymentExpiresAt?.toLocal();
    if (deadline == null) return l10n.checkoutSuccessNoDeadline;
    final format = DateFormat.yMMMMd(
      l10n.localeName,
    ).add_Hm().format(deadline);
    return l10n.checkoutSuccessBody(format);
  }
}

class _OrderCodeCard extends StatelessWidget {
  const _OrderCodeCard({required this.order, required this.eventName});

  final CheckoutOrder order;
  final String eventName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final code = order.orderCode?.trim();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            l10n.checkoutSuccessOrderCode,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            (code == null || code.isEmpty)
                ? l10n.amountUnknown
                : code,
            key: const Key('checkoutSuccessOrderCode'),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.checkoutStatusPending,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (eventName.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              eventName,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.order});

  final CheckoutOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
        child: Column(
          children: [
            // Nominal yang tidak terbaca dari respons tampil sebagai
            // strip penanda "tidak diketahui" — bukan Rp0 yang meyakinkan
            // padahal salah (temuan audit 06). Potongan tak terbaca juga
            // ditandai, bukan disamarkan dengan "tidak ada potongan".
            PriceRow(label: l10n.checkoutSubtotal, value: order.totalAmount),
            if (order.discountAmount == null || order.discountAmount! > 0) ...[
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
          Divider(
            height: 16,
            thickness: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          PriceRow(
            label: l10n.checkoutTotal,
            value: order.finalAmount,
            emphasized: true,
          ),
        ],
      ),
    );
  }
}
