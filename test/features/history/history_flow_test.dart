import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/status_pill.dart';
import 'package:afterglow_mobile/core/presentation/ticket_stub_card.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  group('Alur Riwayat + Kuitansi + Resend lewat seam HTTP (issue 13)', () {
    testWidgets(
      'daftar riwayat menampilkan status paid/cancelled lalu tap detail',
      (tester) async {
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, historyListResponse()),
          FakeResponse(200, orderHistoryDetailResponse()),
          FakeResponse(200, historyReceiptResponse()),
        ]);
        await pumpAfterglowApp(tester, adapter: adapter, location: '/history');
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('historyListView')), findsOneWidget);
        expect(find.text('ORD-20261128-A1B2C3D4'), findsWidgets);
        expect(find.text('Riwayat pesanan'), findsWidgets);
        // Redesign-03: header eyebrow mono "Hub Penonton" di atas daftar.
        expect(find.text('HUB PENONTON'), findsOneWidget);
        // StatusPill per status order fixture: paid→success,
        // cancelled→error, expired→error (urutan daftar).
        final pills = tester
            .widgetList<StatusPill>(find.byType(StatusPill))
            .toList();
        expect(pills.map((p) => p.variant), [
          StatusPillVariant.success,
          StatusPillVariant.error,
          StatusPillVariant.error,
        ]);
        // Total order pertama tampil magenta (primary) — peran harga.
        final total = tester.widget<Text>(find.text('Rp 1.417.500').first);
        expect(total.style?.color, AppPalette.electricMagenta);

        // Tap kartu pertama
        await tester.tap(
          find.byKey(const Key('historyOrderCard_ORD-20261128-A1B2C3D4')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Detail pesanan'), findsOneWidget);
        expect(find.byKey(const Key('historyDetailOrderCode')), findsOneWidget);
        expect(find.textContaining('Rincian tiket'), findsWidgets);
      },
    );

    testWidgets('detail order paid menampilkan kuitansi dan resend flow', (
      tester,
    ) async {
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
      expect(
        find.byKey(const Key('historyDetailReceiptButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('historyDetailReceiptCard')), findsOneWidget);

      // Resend dengan konfirmasi (tombol di bawah kuitansi — scroll dulu;
      // kartu kuitansi redesign-03 lebih tinggi sehingga tombolnya di luar
      // cache extent daftar dan harus digulir sampai dibangun).
      await tester.scrollUntilVisible(
        find.byKey(const Key('historyDetailResendButton')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('historyDetailResendButton')));
      await tester.pumpAndSettle();
      expect(find.text('Kirim ulang e-tiket?'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('historyDetailConfirmResendButton')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('E-tiket berhasil dikirim ulang ke email kamu.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'kuitansi dengan metode pembayaran saja: tanpa pemisah menggantung '
      '(issue 09)',
      (tester) async {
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
      },
    );

    testWidgets(
      'kuitansi redesign-03: stub berperforasi + bagikan menyalin ringkasan',
      (tester) async {
        String? copiedText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                copiedText =
                    (call.arguments as Map<dynamic, dynamic>)['text']
                        as String?;
              }
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, orderHistoryDetailResponse()),
          FakeResponse(200, historyReceiptResponse()),
        ]);

        await pumpAfterglowApp(
          tester,
          adapter: adapter,
          location: '/history/detail/ORD-20261128-A1B2C3D4',
        );
        await tester.pumpAndSettle();

        // Kartu kuitansi kini TicketStubCard (key lama dipertahankan) dengan
        // notch bawaan mati — perforasinya sendiri yang CustomPainter.
        expect(
          find.byKey(const Key('historyDetailReceiptCard')),
          findsOneWidget,
        );
        final stub = tester.widget<TicketStubCard>(
          find.byKey(const Key('historyDetailReceiptCard')),
        );
        expect(stub.showNotches, isFalse);
        expect(
          find.descendant(
            of: find.byKey(const Key('historyDetailReceiptCard')),
            matching: find.byKey(const Key('historyDetailReceiptPerforation')),
          ),
          findsOneWidget,
        );
        // Kop wordmark kecil tampil di atas perforasi.
        expect(find.byType(Image), findsWidgets);

        // Tombol bagikan di bawah kartu menyalin ringkasan kuitansi.
        await tester.scrollUntilVisible(
          find.byKey(const Key('historyDetailReceiptShareButton')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('historyDetailReceiptShareButton')),
        );
        await tester.pumpAndSettle();

        expect(copiedText, contains('ORD-20261128-A1B2C3D4'));
        expect(copiedText, contains('Rp 1.417.500'));
        expect(
          find.text('Ringkasan kuitansi disalin ke papan klip.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('empty state riwayat terlihat jelas', (tester) async {
      final adapter = FakeHttpAdapter(200, historyEmptyResponse());
      await pumpAfterglowApp(tester, adapter: adapter, location: '/history');
      await tester.pumpAndSettle();

      // Empty state redesign-03: judul display uppercase (pola redesign-02).
      expect(find.text('BELUM ADA PESANAN'), findsOneWidget);
      expect(find.text('HUB PENONTON'), findsOneWidget);
    });

    testWidgets('error state riwayat bisa retry', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(500, {'success': false, 'message': 'Server error'}),
        FakeResponse(200, historyListResponse()),
      ]);

      await pumpAfterglowApp(tester, adapter: adapter, location: '/history');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyRetryButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('historyRetryButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyListView')), findsOneWidget);
    });
  });
}
