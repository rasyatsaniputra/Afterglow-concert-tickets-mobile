import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/afterglow_wordmark.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/validators.dart';
import '../data/e_ticket_models.dart';
import 'e_ticket_controller.dart';
import 'ticket_status.dart';

/// Detail e-tiket + QR code (tiket 11) dengan aksi transfer (tiket 12).
class TicketDetailScreen extends ConsumerStatefulWidget {
  const TicketDetailScreen({required this.ticketCode, super.key});

  final String ticketCode;

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(eticketDetailControllerProvider.notifier)
          .load(widget.ticketCode);
    });
  }

  Future<void> _openFullscreenQr(EticketDetail ticket) async {
    await showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (ctx) => _QrFullscreenDialog(ticket: ticket),
    );
  }

  Future<void> _openTransferSheet(EticketDetail ticket) async {
    final l10n = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final transferred = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) =>
          _TransferSheetContent(initialName: ticket.resolvedOwnerName),
    );
    if (transferred == true && mounted) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(l10n.ticketDetailTransferSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(eticketDetailControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketDetailTitle)),
      body: switch (state) {
        EticketDetailLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        EticketDetailFailed(:final kind, :final serverMessage) => _ErrorView(
          kind: kind,
          serverMessage: serverMessage,
          onRetry: () =>
              ref.read(eticketDetailControllerProvider.notifier).retry(),
        ),
        EticketDetailReady(:final ticket) => _DetailBody(
          ticket: ticket,
          onExpandQr: () => _openFullscreenQr(ticket),
          onTransfer: () => _openTransferSheet(ticket),
          transferring: state.transferring,
        ),
      },
    );
  }
}

class _TransferSheetContent extends ConsumerStatefulWidget {
  const _TransferSheetContent({required this.initialName});

  final String initialName;

  @override
  ConsumerState<_TransferSheetContent> createState() =>
      _TransferSheetContentState();
}

class _TransferSheetContentState extends ConsumerState<_TransferSheetContent> {
  late final TextEditingController _controller;
  var _submitted = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eticketDetailControllerProvider);
    final ready = state is EticketDetailReady ? state : null;
    final transferring = ready?.transferring ?? false;
    final error = ready?.transferError;
    final localL10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localL10n.ticketDetailTransferTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('ticketTransferNameField'),
              controller: _controller,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: localL10n.ticketDetailTransferLabel,
                hintText: localL10n.ticketDetailTransferHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
            ),
            Builder(
              builder: (_) {
                // Validasi klien memakai batas kontrak API (2–100) —
                // aturan satu sumber di validators.dart (issue 04).
                final message = validateOwnerName(
                  _controller.text,
                  localL10n.ticketDetailTransferInvalid,
                  localL10n.ticketDetailTransferTooLong,
                );
                if (!_submitted || message == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ErrorMessage(message),
                );
              },
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              ErrorMessage(_transferErrorText(error, localL10n)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('ticketTransferSubmitButton'),
                onPressed: transferring
                    ? null
                    : () async {
                        final name = _controller.text.trim();
                        setState(() => _submitted = true);
                        // Submit diblokir saat tidak valid (2–100).
                        if (validateOwnerName(
                          name,
                          localL10n.ticketDetailTransferInvalid,
                          localL10n.ticketDetailTransferTooLong,
                        ) != null) {
                          return;
                        }
                        final ok = await ref
                            .read(eticketDetailControllerProvider.notifier)
                            .transferOwner(name);
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop(true);
                        }
                      },
                child: Text(
                  transferring
                      ? localL10n.ticketDetailTransferSubmitting
                      : localL10n.ticketDetailTransferSubmit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.ticket,
    required this.onExpandQr,
    required this.onTransfer,
    required this.transferring,
  });

  final EticketDetail ticket;
  final VoidCallback onExpandQr;
  final VoidCallback onTransfer;
  final bool transferring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final code = ticket.resolvedTicketCode;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _TicketCard(ticket: ticket, onExpandQr: onExpandQr),
        const SizedBox(height: 16),
        _InfoCard(
          icon: Icons.confirmation_number_outlined,
          label: l10n.ticketDetailCode,
          value: code,
          valueKey: const Key('ticketDetailCode'),
        ),
        const SizedBox(height: 8),
        _InfoCard(
          icon: Icons.person_outline,
          label: l10n.ticketDetailOwner,
          value: ticket.resolvedOwnerName.isEmpty
              ? '-'
              : ticket.resolvedOwnerName,
          valueKey: const Key('ticketDetailOwner'),
        ),
        const SizedBox(height: 8),
        _InfoCard(
          icon: Icons.info_outline,
          label: l10n.ticketDetailStatus,
          value: ticketStatusLabel(ticket.status, l10n),
        ),
        if (ticket.usedAt != null) ...[
          const SizedBox(height: 8),
          _InfoCard(
            icon: Icons.check_circle_outline,
            label: l10n.ticketDetailUsedAt,
            value: DateFormat.yMMMMd(l10n.localeName)
                .add_Hm()
                .format(ticket.usedAt!.toLocal()),
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('ticketDetailTransferButton'),
            onPressed: !ticket.isActive || transferring ? null : onTransfer,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(
              transferring
                  ? l10n.ticketDetailTransferSubmitting
                  : l10n.ticketDetailTransfer,
            ),
          ),
        ),
        if (!ticket.isActive) ...[
          const SizedBox(height: 8),
          Text(
            // Periksa field status, bukan label terjemahan: tiket `used`
            // dapat pesan khusus, sisanya hint umum non-aktif.
            ticket.isUsed
                ? l10n.ticketDetailUsedHint
                : l10n.ticketDetailTransferDisabledHint,
            key: const Key('ticketDetailInactiveHint'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Kartu tiket ala mockup (bagian 03): surface ber-notch punch-hole,
/// wordmark di atas, info event di dalam kartu, dan QR pada panel putih —
/// scanner butuh latar putih, sehingga QR tidak mengikuti warna tema.
class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onExpandQr});

  final EticketDetail ticket;
  final VoidCallback onExpandQr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final payload = ticket.qrPayload;
    final infoStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Stack(
      key: const Key('ticketDetailQrCard'),
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              const AfterglowWordmark(height: 24),
              const SizedBox(height: 16),
              Text(
                ticket.resolvedEventName.isEmpty
                    ? '-'
                    : ticket.resolvedEventName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _TicketInfoRow(
                icon: Icons.local_activity_outlined,
                text: ticket.resolvedCategoryName.isEmpty
                    ? '-'
                    : ticket.resolvedCategoryName,
                style: infoStyle,
              ),
              if (ticket.resolvedEventStart != null) ...[
                const SizedBox(height: 6),
                _TicketInfoRow(
                  icon: Icons.calendar_today_outlined,
                  text: DateFormat.yMMMMd(l10n.localeName)
                      .add_Hm()
                      .format(ticket.resolvedEventStart!.toLocal()),
                  style: infoStyle,
                ),
              ],
              if (ticket.resolvedVenue.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                _TicketInfoRow(
                  icon: Icons.place_outlined,
                  text: ticket.resolvedVenue,
                  style: infoStyle,
                ),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    if (payload.isNotEmpty)
                      QrImageView(
                        key: const Key('ticketDetailQr'),
                        data: payload,
                        version: QrVersions.auto,
                        size: 200,
                        backgroundColor: Colors.white,
                      )
                    else
                      const SizedBox(
                        width: 200,
                        height: 200,
                        child: Center(child: Icon(Icons.qr_code_2, size: 64)),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.ticketDetailQrHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        // Panel QR selalu putih; teks harus tetap terbaca
                        // di kedua tema.
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('ticketDetailExpandQrButton'),
                      onPressed: onExpandQr,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black87,
                        side: BorderSide(
                          color: Colors.black.withValues(alpha: 0.25),
                        ),
                      ),
                      icon: const Icon(Icons.fullscreen),
                      label: Text(l10n.ticketDetailExpandQr),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      '${l10n.ticketDetailQrPayloadLabel}: $payload',
                      key: const Key('ticketDetailQrPayload'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: -12,
          top: 0,
          bottom: 0,
          child: Center(child: _NotchCircle(color: theme.colorScheme.surface)),
        ),
        Positioned(
          right: -12,
          top: 0,
          bottom: 0,
          child: Center(child: _NotchCircle(color: theme.colorScheme.surface)),
        ),
      ],
    );
  }
}

class _TicketInfoRow extends StatelessWidget {
  const _TicketInfoRow({
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _NotchCircle extends StatelessWidget {
  const _NotchCircle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  key: valueKey,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrFullscreenDialog extends StatelessWidget {
  const _QrFullscreenDialog({required this.ticket});

  final EticketDetail ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payload = ticket.qrPayload;

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.ticketDetailQrFullscreenTitle),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: QrImageView(
              key: const Key('ticketDetailQrFullscreen'),
              data: payload.isEmpty ? ticket.resolvedTicketCode : payload,
              version: QrVersions.auto,
              size: 320,
              backgroundColor: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.kind,
    this.serverMessage,
    required this.onRetry,
  });

  final ApiExceptionKind kind;
  final String? serverMessage;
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
            ErrorMessage(serverMessage ?? apiErrorText(kind, l10n)),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('ticketDetailRetryButton'),
              onPressed: onRetry,
              child: Text(l10n.ticketDetailRetry),
            ),
          ],
        ),
      ),
    );
  }
}

String _transferErrorText(EticketRejection r, AppLocalizations l10n) =>
    r.serverMessage ?? apiErrorText(r.kind, l10n);
