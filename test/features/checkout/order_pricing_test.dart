import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/features/checkout/data/order_pricing.dart';

/// Perhitungan harga checkout (tiket 09): subtotal − potongan = total.
///
/// Rumus mengikuti backend Soundtix (`Backend-Ukk12/src/repositories/
/// orderRepositories.ts`): potongan dibatasi maksimal sebesar subtotal,
/// biaya layanan 5% dihitung dari nilai tiket setelah potongan, dan total
/// adalah nilai tiket bersih + biaya layanan.
void main() {
  group('computeOrderTotals — subtotal − potongan = total', () {
    test('tanpa voucher: total = subtotal + biaya layanan 5%', () {
      final totals = computeOrderTotals(subtotal: 350000);

      expect(totals.subtotal, 350000);
      expect(totals.discount, 0);
      expect(totals.netTicketAmount, 350000);
      expect(totals.platformFee, 17500);
      expect(totals.finalAmount, 367500);
    });

    test('dengan voucher: potongan mengurangi nilai tiket sebelum biaya', () {
      final totals = computeOrderTotals(subtotal: 1500000, discount: 150000);

      expect(totals.netTicketAmount, 1350000);
      expect(totals.platformFee, 67500);
      expect(totals.finalAmount, 1417500);
    });

    test('potongan lebih besar dari subtotal dibatasi sebesar subtotal', () {
      final totals = computeOrderTotals(subtotal: 100000, discount: 500000);

      expect(totals.discount, 100000);
      expect(totals.netTicketAmount, 0);
      expect(totals.platformFee, 0);
      expect(totals.finalAmount, 0);
    });

    test('potongan negatif diperlakukan sebagai nol', () {
      final totals = computeOrderTotals(subtotal: 200000, discount: -5000);

      expect(totals.discount, 0);
      expect(totals.finalAmount, 210000);
    });

    test('biaya layanan dibulatkan ke rupiah terdekat', () {
      // 333.350 − 0 = 333.350 → 5% = 16.667,5 → dibulatkan 16.668.
      final totals = computeOrderTotals(subtotal: 333350);

      expect(totals.platformFee, 16668);
      expect(totals.finalAmount, 350018);
    });

    test('subtotal dari pilihan tiket dihitung per kategori', () {
      final subtotal = orderSubtotal([
        (price: 1500000, qty: 2),
        (price: 350000, qty: 3),
      ]);

      expect(subtotal, 4050000);
    });
  });
}
