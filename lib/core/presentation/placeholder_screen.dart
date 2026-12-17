import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/app_localizations.dart';
import '../router/app_routes.dart';
import 'eyebrow_label.dart';
import 'gradient_cta.dart';

/// Isi template empty/error state hasil redesign-07 (rujukan
/// `empty-404-01..02.png`): eyebrow mono + judul display + CTA gradien +
/// text-button sekunder. Dipakai bersama oleh [PlaceholderScreen] dan
/// empty state layar lain (mis. bookmark) supaya satu pola visual.
class PlaceholderContent extends StatelessWidget {
  const PlaceholderContent({
    required this.title,
    this.eyebrow,
    this.body,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryKey,
    this.compact = false,
    super.key,
  });

  /// Judul display (Anton) — dicetak kapital gaya web.
  final String title;

  /// Label eyebrow mono; `null` berarti tanpa eyebrow.
  final String? eyebrow;

  /// Teks penjelas di bawah judul (opsional).
  final String? body;

  /// CTA gradien utama; `null` berarti tanpa CTA.
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  /// Text-button sekunder di bawah CTA (opsional).
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;

  /// `true` untuk pemakaian di dalam body layar lain (tanpa padding
  /// layar-penuh) — dipakai empty state bookmark.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(compact ? 0 : 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (eyebrow != null) ...[
            EyebrowLabel(eyebrow!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ],
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall,
          ),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            GradientCta(
              key: actionKey,
              label: actionLabel!,
              onPressed: onAction,
              expand: !compact,
            ),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: 8),
            TextButton(
              key: secondaryKey,
              onPressed: onSecondary,
              child: Text(secondaryLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Layar placeholder generik: kini template [PlaceholderContent] penuh di
/// dalam Scaffold + AppBar. Dipakai fallback route (mis. checkout sukses
/// tanpa argumen); teks via ARB dan `Key` tidak diubah.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          child: PlaceholderContent(
            eyebrow: l10n.placeholderEyebrow,
            title: title,
            body: l10n.placeholderComingSoon,
            // CTA gradien kembali ke Katalog; text-button sekunder tidak
            // relevan untuk fallback route tanpa konteks — dibiarkan kosong.
            actionLabel: l10n.checkoutSuccessBack,
            onAction: () => context.go(AppRoutes.catalog),
          ),
        ),
      ),
    );
  }
}
