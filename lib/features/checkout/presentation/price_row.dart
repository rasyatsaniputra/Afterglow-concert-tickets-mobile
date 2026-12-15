import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/currency_format.dart';

/// Satu baris ringkasan harga (label + nilai rupiah) — dipakai layar
/// checkout dan layar ringkasan pesanan agar bentuknya konsisten.
class PriceRow extends StatelessWidget {
  const PriceRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    this.prefixed = false,
    this.color,
    super.key,
  });

  final String label;

  /// Nilai rupiah dalam angka (boleh ditampilkan dengan tanda kurang via
  /// [prefixed], mis. baris potongan voucher). `null` = nilai tidak
  /// terbaca dari respons — ditandai strip, bukan dinolkan (temuan
  /// audit 06).
  final int? value;

  /// Tebal — untuk baris penting seperti total.
  final bool emphasized;

  /// Tanda kurang (−) sebelum angka — untuk baris potongan.
  final bool prefixed;

  /// Warna teks khusus (mis. warna primary untuk potongan); null = warna
  /// teks standar dari tema.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
      color: color,
    );
    final amount = value;
    // Nilai tak terbaca dari respons ditandai via key l10n, bukan dinolkan
    // (temuan audit 06).
    final formatted = amount == null
        ? AppLocalizations.of(context)!.amountUnknown
        : prefixed
        ? '− ${formatRupiah(amount)}'
        : formatRupiah(amount);

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(formatted, style: style),
      ],
    );
  }
}
