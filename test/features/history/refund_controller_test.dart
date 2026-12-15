import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/history/data/history_models.dart';
import 'package:afterglow_mobile/features/history/presentation/history_controllers.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';

void main() {
  group('RefundListController lewat seam HTTP', () {
    test('load sukses memisahkan refund menunggu dan selesai', () async {
      final adapter = FakeHttpAdapter(200, refundListResponse());
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(refundListControllerProvider.notifier).load();

      final state = container.read(refundListControllerProvider);
      expect(state, isA<RefundListReady>());
      final ready = state as RefundListReady;
      expect(ready.refunds.length, 2);
      expect(ready.refunds.first.isPending, isTrue);
      expect(ready.refunds.last.isCompleted, isTrue);
    });

    test('load tanpa refund menghasilkan daftar kosong', () async {
      final adapter = FakeHttpAdapter(200, refundEmptyResponse());
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(refundListControllerProvider.notifier).load();

      final ready = container.read(refundListControllerProvider);
      expect(ready, isA<RefundListReady>());
      expect((ready as RefundListReady).refunds, isEmpty);
    });

    test('load gagal menampilkan error lalu retry berhasil', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(500, {'success': false, 'message': 'Server error'}),
        FakeResponse(200, refundListResponse()),
      ]);
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(refundListControllerProvider.notifier).load();
      final state = container.read(refundListControllerProvider);
      expect(state, isA<RefundListFailed>());
      final failed = state as RefundListFailed;
      expect(failed.kind, ApiExceptionKind.server);

      await container.read(refundListControllerProvider.notifier).retry();
      final retried = container.read(refundListControllerProvider);
      expect(retried, isA<RefundListReady>());
      expect((retried as RefundListReady).refunds, hasLength(2));
    });
  });
}
