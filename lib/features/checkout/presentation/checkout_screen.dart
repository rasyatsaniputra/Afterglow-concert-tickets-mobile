import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/currency_format.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/gradient_cta.dart';
import '../../../core/router/app_routes.dart';
import '../../catalog/data/event_detail.dart';
import 'checkout_controller.dart';
import 'checkout_success_screen.dart';
import 'price_row.dart';

/// Halaman checkout (tiket 09): pilih jumlah tiket per kategori dengan
/// validasi kuota, masukkan kode voucher (potongan tampil bila valid,
/// ditolak dengan alasan bila tidak), ringkasan harga, dan tombol checkout
/// yang menghasilkan kode order di layar ringkasan.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({required this.eventId, super.key});

  final String eventId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    // Muat setelah frame pertama: Riverpod melarang mengubah provider di
    // initState, dan halaman ini dibuka dengan id dari path.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(checkoutControllerProvider(widget.eventId).notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = checkoutControllerProvider(widget.eventId);
    final state = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkoutTitle)),
      body: switch (state) {
        CheckoutLoading() => const Center(child: CircularProgressIndicator()),
        CheckoutLoadFailed(:final kind) => _CheckoutErrorView(
          kind: kind,
          onRetry: () => ref.read(provider.notifier).retry(),
        ),
        CheckoutReady() => _CheckoutBody(eventId: widget.eventId),
      },
    );
  }
}

class _CheckoutErrorView extends StatelessWidget {
  const _CheckoutErrorView({required this.kind, required this.onRetry});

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
              key: const Key('checkoutRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.checkoutRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutBody extends ConsumerWidget {
  const _CheckoutBody({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = checkoutControllerProvider(eventId);
    final state = ref.watch(provider) as CheckoutReady;
    final controller = ref.read(provider.notifier);
    final detail = state.detail;
    final totalQty = state.quantities.values.fold(
      0,
      (sum, qty) => sum + (qty > 0 ? qty : 0),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                detail.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _SectionTitle(title: l10n.eventDetailCategories),
              const SizedBox(height: 8),
              if (detail.categories.isEmpty)
                Text(
                  l10n.eventDetailCategoriesEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final category in detail.categories)
                  _CategoryCard(
                    category: category,
                    qty: state.quantities[category.id ?? ''] ?? 0,
                    maxQty: controller.maxQtyFor(category),
                    onIncrement: () => controller.increment(category.id ?? ''),
                    onDecrement: () => controller.decrement(category.id ?? ''),
                  ),
              const SizedBox(height: 24),
              _VoucherSection(
                state: state,
                eventId: eventId,
                canApply: totalQty > 0,
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: l10n.checkoutSummary),
              const SizedBox(height: 8),
              _SummaryCard(state: state),
              if (state.submitError != null) ...[
                const SizedBox(height: 12),
                ErrorMessage(_rejectionText(state.submitError!, l10n)),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (totalQty == 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.checkoutSelectFirst,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              GradientCta(
                key: const Key('checkoutPlaceOrderButton'),
                label: state.submitting
                    ? l10n.checkoutPlacing
                    : l10n.checkoutPlaceOrder,
                onPressed: totalQty == 0 || state.submitting
                    ? null
                    : () => _submit(context, ref, eventId),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    String eventId,
  ) async {
    final order = await ref
        .read(checkoutControllerProvider(eventId).notifier)
        .submit();
    if (!context.mounted || order == null) return;
    final detail = ref.read(checkoutControllerProvider(eventId));
    final eventName = detail is CheckoutReady ? detail.detail.name : '';
    context.push(
      AppRoutes.checkoutSuccess,
      extra: CheckoutSuccessArgs(order: order, eventName: eventName),
    );
  }
}

/// Alasan penolakan untuk ditampilkan: pesan spesifik dari backend bila
/// ada, selain itu pesan generik per jenis error.
String _rejectionText(CheckoutRejection rejection, AppLocalizations l10n) =>
    rejection.serverMessage ?? apiErrorText(rejection.kind, l10n);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.qty,
    required this.maxQty,
    required this.onIncrement,
    required this.onDecrement,
  });

  final TicketCategory category;
  final int qty;
  final int maxQty;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final soldOut = maxQty <= 0;
    final remaining = l10n.eventDetailRemaining(category.quotaAvailable);

    return Container(
      key: Key('checkoutCategory_${category.id ?? ''}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (!soldOut)
                  Text(
                    remaining,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                Text(
                  formatRupiah(category.price),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (soldOut)
            SoldOutPill(label: l10n.eventDetailCategorySoldOut)
          else
            _QtyStepper(
              categoryId: category.id ?? '',
              qty: qty,
              maxQty: maxQty,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
        ],
      ),
    );
  }
}

class SoldOutPill extends StatelessWidget {
  const SoldOutPill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.categoryId,
    required this.qty,
    required this.maxQty,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String categoryId;
  final int qty;
  final int maxQty;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          key: Key('checkoutQtyMinus_$categoryId'),
          onPressed: qty <= 0 ? null : onDecrement,
          icon: const Icon(Icons.remove, size: 18),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$qty',
            key: Key('checkoutQtyValue_$categoryId'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        IconButton.outlined(
          key: Key('checkoutQtyPlus_$categoryId'),
          onPressed: qty >= maxQty ? null : onIncrement,
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    );
  }
}

class _VoucherSection extends ConsumerStatefulWidget {
  const _VoucherSection({
    required this.state,
    required this.eventId,
    required this.canApply,
  });

  final CheckoutReady state;
  final String eventId;

  /// Terapkan hanya mungkin setelah ada tiket terpilih — tanpa ini
  /// permintaan validasi pasti ditolak dan tombolnya terasa mati.
  final bool canApply;

  @override
  ConsumerState<_VoucherSection> createState() => _VoucherSectionState();
}

class _VoucherSectionState extends ConsumerState<_VoucherSection> {
  final _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Bangun ulang tiap ketikan agar tombol terapkan mengikuti isi field.
    _codeController.addListener(_onCodeChanged);
  }

  void _onCodeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    final controller = ref.read(
      checkoutControllerProvider(widget.eventId).notifier,
    );

    final voucher = state.voucher;
    final canApply = widget.canApply && voucher == null && !state.submitting;
    final hasCode = _codeController.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: l10n.checkoutVoucherLabel),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('checkoutVoucherField'),
                controller: _codeController,
                enabled: voucher == null && !state.submitting,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: l10n.checkoutVoucherHint,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              key: const Key('checkoutVoucherApplyButton'),
              onPressed: canApply && hasCode
                  ? () => controller.applyVoucher(_codeController.text)
                  : null,
              child: Text(l10n.checkoutVoucherApply),
            ),
          ],
        ),
        if (voucher != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.local_offer_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.checkoutVoucherApplied(voucher.code),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                key: const Key('checkoutVoucherRemoveButton'),
                onPressed: state.submitting ? null : controller.removeVoucher,
                child: Text(l10n.checkoutVoucherRemove),
              ),
            ],
          ),
        ],
        if (state.voucherError != null) ...[
          const SizedBox(height: 8),
          ErrorMessage(_rejectionText(state.voucherError!, l10n)),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});

  final CheckoutReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final totals = state.totals;

    return Container(
      key: const Key('checkoutSummaryCard'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          PriceRow(
            label: l10n.checkoutSubtotal,
            value: totals.subtotal,
            key: const Key('checkoutSummarySubtotal'),
          ),
          if (totals.discount > 0) ...[
            const SizedBox(height: 6),
            PriceRow(
              label: l10n.checkoutDiscount,
              value: totals.discount,
              emphasized: true,
              prefixed: true,
              color: theme.colorScheme.primary,
              key: const Key('checkoutSummaryDiscount'),
            ),
          ],
          const SizedBox(height: 6),
          PriceRow(
            label: l10n.checkoutPlatformFee,
            value: totals.platformFee,
            key: const Key('checkoutSummaryPlatformFee'),
          ),
          Divider(
            height: 16,
            thickness: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          PriceRow(
            label: l10n.checkoutTotal,
            value: totals.finalAmount,
            emphasized: true,
            key: const Key('checkoutSummaryTotal'),
          ),
        ],
      ),
    );
  }
}
