import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  group('Alur Riwayat + Kuitansi + Resend lewat seam HTTP (issue 13)', () {
    testWidgets('daftar riwayat menampilkan status paid/cancelled lalu tap detail',
        (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, historyListResponse()),
        FakeResponse(200, orderHistoryDetailResponse()),
        FakeResponse(200, historyReceiptResponse()),
      ]);
      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyListView')), findsOneWidget);
      expect(find.text('ORD-20261128-A1B2C3D4'), findsWidgets);
      expect(find.text('Riwayat pesanan'), findsWidgets);

      // Tap kartu pertama
      await tester.tap(find.byKey(const Key('historyOrderCard_ORD-20261128-A1B2C3D4')));
      await tester.pumpAndSettle();

      expect(find.text('Detail pesanan'), findsOneWidget);
      expect(find.byKey(const Key('historyDetailOrderCode')), findsOneWidget);
      expect(find.textContaining('Rincian tiket'), findsWidgets);
    });

    testWidgets('detail order paid menampilkan kuitansi dan resend flow', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, orderHistoryDetailResponse()),
        FakeResponse(200, historyReceiptResponse()),
        FakeResponse(200, resendResponse()),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history/detail/ORD-20261128-A1B2C3D4',
      );

      // Biarkan load detail + auto kuitansi selesai.
      await tester.pumpAndSettle();

      expect(find.text('Detail pesanan'), findsOneWidget);
      expect(find.byKey(const Key('historyDetailReceiptButton')), findsOneWidget);
      expect(find.byKey(const Key('historyDetailReceiptCard')), findsOneWidget);

      // Resend dengan konfirmasi (tombol di bawah kuitansi — scroll dulu)
      await tester.ensureVisible(
        find.byKey(const Key('historyDetailResendButton'), skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('historyDetailResendButton')));
      await tester.pumpAndSettle();
      expect(find.text('Kirim ulang e-tiket?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('historyDetailConfirmResendButton')));
      await tester.pumpAndSettle();

      expect(
        find.text('E-tiket berhasil dikirim ulang ke email kamu.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'kuitansi dengan metode pembayaran saja: tanpa pemisah menggantung '
        '(issue 09)', (tester) async {
      final receipt = <String, Object?>{
        ...historyReceiptJson(),
        'payment_method': 'QRIS',
        'payment_channel': null,
      };
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, orderHistoryDetailResponse()),
        FakeResponse(200, historyReceiptResponse(receipt)),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history/detail/ORD-20261128-A1B2C3D4',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('historyDetailReceiptCard')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      // Penggabungan metode·channel memakai satu key l10n di semua layar;
      // nilai tunggal tampil apa adanya tanpa "QRIS • " menggantung.
      expect(find.text('QRIS'), findsOneWidget);
      expect(find.textContaining('•'), findsNothing);
    });

    testWidgets('empty state riwayat terlihat jelas', (tester) async {
      final adapter = FakeHttpAdapter(200, historyEmptyResponse());
      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history',
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada pesanan'), findsOneWidget);
    });

    testWidgets('error state riwayat bisa retry', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(500, {'success': false, 'message': 'Server error'}),
        FakeResponse(200, historyListResponse()),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyRetryButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('historyRetryButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyListView')), findsOneWidget);
    });
  });
}
