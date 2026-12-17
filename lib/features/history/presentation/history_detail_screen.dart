import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/afterglow_wordmark.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/entrance_fade.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/status_pill.dart';
import '../../../core/presentation/ticket_stub_card.dart';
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
///
/// Redesign-03 (rujukan akun-riwayat-02.png): kartu kuitansi berbasis
/// `TicketStubCard` dengan perforasi tengah (garis putus-putus
/// `CustomPainter` + notch di kedua tepi) — kop wordmark kecil di atas
/// garis, baris item + fee layanan + total di bawahnya, dan tombol
/// bagikan di bawah kartu.
class HistoryDetailScreen extends ConsumerStatefulWidget {
  const HistoryDetailScreen({required this.orderCode, super.key});

  final String orderCode;

  @override
  ConsumerState<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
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
      appBar: AppHeader(title: l10n.historyDetailTitle),
      body: switch (state) {
        HistoryDetailLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        HistoryDetailFailed(:final kind) => _ErrorView(
          kind: kind,
          onRetry: () => ref
              .read(historyDetailControllerProvider.notifier)
              .retry(widget.orderCode),
        ),
        HistoryDetailReady() => _ReadyBody(
          state: state,
          orderCode: widget.orderCode,
        ),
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
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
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
            DateFormat.yMMMMd(l10n.localeName)
                .add_Hm()
                .format(order.createdAt!.toLocal()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (order.paymentExpiresAt != null && order.isPending) ...[
          const SizedBox(height: 4),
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
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in order.items)
          _ItemRow(
            key: Key(
              'historyDetailItem_${item.categoryId ?? item.categoryIdAlt ?? item.hashCode}',
            ),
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
                  : () => ref
                        .read(historyDetailControllerProvider.notifier)
                        .loadReceipt(),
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('historyDetailReceiptShareButton'),
                onPressed: () => _shareReceipt(context, state.receipt!),
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.historyDetailReceiptShare),
              ),
            ),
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
    final ok = await ref
        .read(historyDetailControllerProvider.notifier)
        .resend();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.historyDetailResendSuccess)));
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
    final status = historyStatusPresentation(order.status, l10n);

    // Kartu memakai surface container + border halus (pola branding-02);
    // status ditampilkan sebagai StatusPill dengan varian semantik
    // ThemeExtension (lunas → success, pending → warning, dst.).
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: StatusPill(
          key: const Key('historyDetailStatus'),
          label: status.label,
          variant: status.pillVariant,
          icon: status.icon,
        ),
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

/// Kartu kuitansi resmi (redesign-03): berbasis `TicketStubCard` dengan
/// perforasi tengah — kop wordmark kecil + meta pembayaran di atas garis
/// putus-putus (`_PerforationDivider`), baris item, fee layanan, dan
/// total di bawahnya. Notch bawaan stub dimatikan karena posisi tepinya
/// di tengah kartu digantikan notch perforasi yang sejajar garis.
class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.receipt});

  final HistoryReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final paymentMethod = formatPaymentMethod(
      l10n,
      receipt.paymentMethod,
      receipt.paymentChannel,
    );

    return EntranceFade(
      child: TicketStubCard(
        key: const Key('historyDetailReceiptCard'),
        showNotches: false,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                children: [
                  const AfterglowWordmark(height: 20),
                  const SizedBox(height: 10),
                  Text(
                    l10n.historyDetailReceiptTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    receipt.orderCode,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 0.4,
                    ),
                  ),
                  if (receipt.resolvedEventName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      receipt.resolvedEventName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (paymentMethod.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      paymentMethod,
                      textAlign: TextAlign.center,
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
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const _PerforationDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  Divider(height: 16, color: theme.colorScheme.outlineVariant),
                  PriceRow(
                    label: l10n.checkoutSubtotal,
                    value: receipt.totalAmount,
                  ),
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
                  PriceRow(
                    label: l10n.checkoutPlatformFee,
                    value: receipt.platformFee,
                  ),
                  Divider(height: 16, color: theme.colorScheme.outlineVariant),
                  PriceRow(
                    label: l10n.checkoutTotal,
                    value: receipt.finalAmount,
                    emphasized: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Garis perforasi tengah kartu kuitansi: garis putus-putus antar-notch di
/// kedua tepi kartu (diameter & overflow sama dengan notch `TicketStubCard`
/// — 24, separuhnya keluar kartu). Karena kartu kuitansi memakai
/// `padding: EdgeInsets.zero`, divider membentang selebar kartu dan notch
/// terpotong tepat di border kartu.
class _PerforationDivider extends StatelessWidget {
  const _PerforationDivider();

  static const _notchDiameter = 24.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: _notchDiameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const Key('historyDetailReceiptPerforation'),
              painter: _DashedPerforationPainter(color: scheme.outlineVariant),
            ),
          ),
          Positioned(
            left: -_notchDiameter / 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: _PerforationNotch(
                diameter: _notchDiameter,
                color: scheme.surface,
              ),
            ),
          ),
          Positioned(
            right: -_notchDiameter / 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: _PerforationNotch(
                diameter: _notchDiameter,
                color: scheme.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerforationNotch extends StatelessWidget {
  const _PerforationNotch({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Painter garis putus-putus perforasi: dash 6 / gap 4 di tengah tinggi
/// area, mulai dan berhenti di tepi notch (12px dari kedua ujung).
class _DashedPerforationPainter extends CustomPainter {
  const _DashedPerforationPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dash = 6.0;
    const gap = 4.0;
    const inset = 12.0;
    final y = size.height / 2;
    var x = inset;
    final end = size.width - inset;
    while (x < end) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, end), y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedPerforationPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// "Bagikan" kuitansi (redesign-03): referensi web membagikan PDF/gambar,
/// tetapi aplikasi tidak membundel generator PDF atau paket share — tombol
/// ini menyalin ringkasan teks kuitansi ke papan klip (label judul, kode,
/// item, fee, total dari data respons yang sama dengan kartu) supaya bisa
/// ditempel ke aplikasi apa pun, lalu memberi SnackBar konfirmasi.
Future<void> _shareReceipt(BuildContext context, HistoryReceipt receipt) async {
  final l10n = AppLocalizations.of(context)!;
  final paymentMethod = formatPaymentMethod(
    l10n,
    receipt.paymentMethod,
    receipt.paymentChannel,
  );
  final lines = <String>[
    l10n.historyDetailReceiptTitle,
    receipt.orderCode,
    if (receipt.resolvedEventName.isNotEmpty) receipt.resolvedEventName,
    if (paymentMethod.isNotEmpty) paymentMethod,
    if (receipt.paidAt != null)
      DateFormat.yMMMMd(l10n.localeName)
          .add_Hm()
          .format(receipt.paidAt!.toLocal()),
    '',
    for (final item in receipt.items)
      '${item.resolvedCategoryName} × ${item.qty}: ${formatRupiah(item.resolvedSubtotal)}',
    '${l10n.checkoutSubtotal}: ${formatRupiah(receipt.totalAmount)}',
    if (receipt.discountAmount > 0)
      '${l10n.checkoutDiscount}: − ${formatRupiah(receipt.discountAmount)}',
    '${l10n.checkoutPlatformFee}: ${formatRupiah(receipt.platformFee)}',
    '${l10n.checkoutTotal}: ${formatRupiah(receipt.finalAmount)}',
  ];

  await Clipboard.setData(ClipboardData(text: lines.join('\n')));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.historyDetailReceiptCopied)));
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
