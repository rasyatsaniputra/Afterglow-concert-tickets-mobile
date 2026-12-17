import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/presentation/ticket_stub_card.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../checkout/data/checkout_models.dart';
import 'price_row.dart';

/// Argumen navigasi ke layar ringkasan pesanan — pesanan hasil checkout
/// beserta nama event untuk konteks tampilan.
class CheckoutSuccessArgs {
  const CheckoutSuccessArgs({required this.order, required this.eventName});

  final CheckoutOrder order;
  final String eventName;
}

/// Layar sukses checkout (tiket 09, redesign-04): konfirmasi singkat —
/// check + status, kode order, nama event, tenggat, dan total bayar —
/// tanpa merender QR penuh. Pesanan masih menunggu pembayaran: CTA utama
/// "Lanjut Bayar" menuju order aktif (satu-satunya jalur ke pembayaran),
/// CTA "Lihat Tiket" menuju daftar tiket.
///
/// Tiket redesign-04 meminta CTA "Lihat Tiket" ke detail tiket; kode tiket
/// belum terdaftar di `CheckoutOrder` dan tiket baru terbit setelah lunas
/// (copy `ticketsEmptyBody`), jadi tujuan yang jujur adalah daftar tiket —
/// detail tiket butuh kode TKT yang belum ada pada tahap ini.
class CheckoutSuccessScreen extends StatelessWidget {
  const CheckoutSuccessScreen({required this.args, super.key});

  final CheckoutSuccessArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final order = args.order;
    final success = theme.extension<AppSemanticColors>()!.success;

    return Scaffold(
      appBar: AppHeader(title: l10n.checkoutSuccessTitle),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Icon(Icons.check_circle_outline, size: 64, color: success),
          const SizedBox(height: 12),
          Text(
            l10n.checkoutSuccessTitle.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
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
          _ConfirmationCard(order: order, eventName: args.eventName),
          const SizedBox(height: 24),
          GradientCta(
            key: const Key('checkoutSuccessOrderActiveButton'),
            label: l10n.checkoutSuccessContinuePay,
            onPressed: () => context.go(AppRoutes.orderActive),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              key: const Key('checkoutSuccessViewTicketButton'),
              onPressed: () => context.go(AppRoutes.tickets),
              child: Text(l10n.checkoutSuccessViewTicket),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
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

class _ConfirmationCard extends StatelessWidget {
  const _ConfirmationCard({required this.order, required this.eventName});

  final CheckoutOrder order;
  final String eventName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final code = order.orderCode?.trim();

    return TicketStubCard(
      child: Column(
        children: [
          EyebrowLabel(
            l10n.checkoutSuccessOrderCode,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            (code == null || code.isEmpty) ? l10n.amountUnknown : code,
            key: const Key('checkoutSuccessOrderCode'),
            textAlign: TextAlign.center,
            // Peran labelMedium adalah mono (JetBrains Mono) — kode order
            // tampil mono seperti kode e-tiket.
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          StatusPill(
            label: l10n.checkoutStatusPending,
            variant: StatusPillVariant.warning,
            icon: Icons.schedule,
          ),
          if (eventName.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              eventName,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 12),
          // Total bayar menonjol (user story 18). Nominal tak terbaca dari
          // respons tampil sebagai strip penanda — bukan Rp0 (audit 06),
          // ditangani PriceRow.
          PriceRow(
            label: l10n.checkoutTotal,
            value: order.finalAmount,
            emphasized: true,
            color: theme.colorScheme.primary,
            key: const Key('checkoutSuccessTotal'),
          ),
        ],
      ),
    );
  }
}
