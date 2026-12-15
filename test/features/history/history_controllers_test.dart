import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/history/data/history_models.dart';
import 'package:afterglow_mobile/features/history/presentation/history_controllers.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';

void main() {
  group('HistoryListController lewat seam HTTP', () {
    test('load sukses menampilkan daftar riwayat', () async {
      final adapter = FakeHttpAdapter(200, historyListResponse());
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(historyListControllerProvider.notifier);
      await controller.load();

      final state = container.read(historyListControllerProvider);
      expect(state, isA<HistoryListReady>());
      final ready = state as HistoryListReady;
      expect(ready.orders.length, 3);
    });

    test('load empty daftar kosong', () async {
      final adapter = FakeHttpAdapter(200, historyEmptyResponse());
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(historyListControllerProvider.notifier).load();

      final state = container.read(historyListControllerProvider);
      final ready = state as HistoryListReady;
      expect(ready.orders, isEmpty);
    });
  });

  group('HistoryDetailController lewat seam HTTP', () {
    test('load detail + kuitansi + resend flow', () async {
      // Antrian: detail order → kuitansi (auto) → resend
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, orderHistoryDetailResponse()),
        FakeResponse(200, historyReceiptResponse()),
        FakeResponse(200, resendResponse()),
      ]);
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(historyDetailControllerProvider.notifier);
      await controller.load('ORD-20261128-A1B2C3D4');

      final state = container.read(historyDetailControllerProvider);
      expect(state, isA<HistoryDetailReady>());
      final ready = state as HistoryDetailReady;
      expect(ready.order.orderCode, 'ORD-20261128-A1B2C3D4');

      // Kuitansi auto dimuat
      await Future.delayed(const Duration(milliseconds: 50));
      final afterReceipt = container.read(historyDetailControllerProvider);
      expect(afterReceipt, isA<HistoryDetailReady>());
      final readyAfter = afterReceipt as HistoryDetailReady;
      expect(readyAfter.receipt, isNotNull);
      expect(readyAfter.receipt!.finalAmount, 1417500);

      // Resend e-tiket
      final ok = await controller.resend();
      expect(ok, isTrue);
      final afterResend = container.read(historyDetailControllerProvider);
      expect((afterResend as HistoryDetailReady).resendSuccess, isTrue);
    });
  });

  group('HistoryDetailController — order refunded', () {
    test('kuitansi tetap dimuat untuk order refunded', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, orderHistoryDetailResponse(status: 'refunded')),
        FakeResponse(200, historyReceiptResponse()),
      ]);
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(historyDetailControllerProvider.notifier).load(
            'ORD-20261128-A1B2C3D4',
          );
      await Future.delayed(const Duration(milliseconds: 50));

      final state = container.read(historyDetailControllerProvider);
      final ready = state as HistoryDetailReady;
      expect(ready.order.canViewReceipt, isTrue);
      expect(ready.receipt, isNotNull);
    });
  });
}
