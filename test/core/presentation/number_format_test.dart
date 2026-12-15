import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/currency_format.dart';

/// Issue 09: satu keputusan pemisah ribuan lintas layar — angka biasa
/// (statistik katalog) dan harga rupiah memakai konvensi yang sama
/// (titik, locale `id`) apa pun bahasa UI, sehingga mode EN tidak lagi
/// mencampur `3,450` dengan `Rp 350.000` di layar yang sama.
void main() {
  test('formatGroupedNumber memakai pemisah ribuan titik', () {
    expect(formatGroupedNumber(3450), '3.450');
    expect(formatGroupedNumber(1500000), '1.500.000');
    expect(formatGroupedNumber(12), '12');
  });

  test('formatRupiah tetap berpola titik dengan simbol Rp', () {
    expect(formatRupiah(350000), 'Rp 350.000');
    expect(formatRupiah(1500000), 'Rp 1.500.000');
  });
}
