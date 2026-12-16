import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/status_pill.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  group('Alur Status Refund lewat seam HTTP (issue 14)', () {
    testWidgets('tombol di riwayat membuka daftar refund dari API', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, historyListResponse()),
        FakeResponse(200, refundListResponse()),
      ]);
      await pumpAfterglowApp(tester, adapter: adapter, location: '/history');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('historyRefundsButton')));
      await tester.pumpAndSettle();

      expect(find.text('Status refund'), findsOneWidget);
      expect(find.byKey(const Key('refundListView')), findsOneWidget);
      expect(
        find.byKey(const Key('refundCard_ORD-20261128-A1B2C3D4')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('refundCard_ORD-20261129-X9Y8Z7W6')),
        findsOneWidget,
      );
      // Menunggu diproses vs selesai dibedakan jelas.
      expect(find.text('Menunggu diproses'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      // Redesign-03: StatusPill per tahap — pending→warning (ThemeExtension
      // AppSemanticColors), completed→success (urutan fixture daftar).
      final pills = tester
          .widgetList<StatusPill>(find.byType(StatusPill))
          .toList();
      expect(pills.map((p) => p.variant), [
        StatusPillVariant.warning,
        StatusPillVariant.success,
      ]);
      expect(adapter.requests.last.url, contains('/users/refunds'));
    });

    testWidgets('empty state saat tidak ada refund', (tester) async {
      final adapter = FakeHttpAdapter(200, refundEmptyResponse());
      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history/refunds',
      );
      await tester.pumpAndSettle();

      // Empty state redesign-03: judul display uppercase (pola redesign-02).
      expect(find.text('BELUM ADA REFUND'), findsOneWidget);
      expect(find.text('HUB PENONTON'), findsOneWidget);
      expect(find.byKey(const Key('refundListView')), findsNothing);
    });

    testWidgets('error state refund bisa retry', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(500, {'success': false, 'message': 'Server error'}),
        FakeResponse(200, refundListResponse()),
      ]);
      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/history/refunds',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('refundRetryButton')), findsOneWidget);
      await tester.tap(find.byKey(const Key('refundRetryButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('refundListView')), findsOneWidget);
      expect(find.text('Menunggu diproses'), findsOneWidget);
    });
  });
}
