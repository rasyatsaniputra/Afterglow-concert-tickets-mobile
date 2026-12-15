import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';

/// Format harga rupiah untuk katalog dan detail event.
///
/// Harga dari backend selalu dalam rupiah, jadi locale pemformatan dikunci
/// `id` (pemisah ribuan titik) apa pun bahasa UI yang dipilih pengguna.
final _rupiah = NumberFormat.currency(
  locale: 'id',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatRupiah(num amount) => _rupiah.format(amount);

/// Angka biasa (statistik katalog, dst.) dengan pemisah ribuan yang sama
/// dengan [formatRupiah] — satu keputusan separator di semua layar
/// (issue 09): di mode EN, statistik tidak lagi memakai koma sementara
/// harga di sebelahnya memakai titik.
final _grouped = NumberFormat.decimalPattern('id');

String formatGroupedNumber(num value) => _grouped.format(value);

/// Format metode·channel pembayaran dengan satu key l10n di semua layar
/// (issue 09, pola `{method} • {channel}`). Nilai tunggal tampil apa
/// adanya tanpa pemisah menggantung.
String formatPaymentMethod(
  AppLocalizations l10n,
  String? method,
  String? channel,
) {
  final m = method?.trim() ?? '';
  final c = channel?.trim() ?? '';
  if (m.isNotEmpty && c.isNotEmpty) {
    return l10n.historyDetailPaymentMethod(m, c);
  }
  if (m.isNotEmpty) return m;
  if (c.isNotEmpty) return c;
  return '';
}
