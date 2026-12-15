import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/features/history/data/history_models.dart';
import 'package:afterglow_mobile/features/history/data/history_repository.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';

void main() {
  group('HistoryRepository.fetchRefunds lewat seam HTTP (issue 14)', () {
    test('fetchRefunds memuat daftar dari GET /users/refunds beserta statusnya',
        () async {
      final adapter = FakeHttpAdapter(200, refundListResponse());
      final repo = HistoryRepository(client: ApiClient(adapter: adapter));

      final refunds = await repo.fetchRefunds();

      expect(refunds.length, 2);
      expect(refunds.first.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(refunds.first.amount, 1417500);
      expect(refunds.first.isPending, isTrue);
      expect(refunds.first.isCompleted, isFalse);
      expect(refunds[1].orderCode, 'ORD-20261129-X9Y8Z7W6');
      expect(refunds[1].amount, 800000);
      expect(refunds[1].isCompleted, isTrue);
      expect(refunds[1].processedAt, isNotNull);
      expect(refunds[1].resolvedEventName, contains('AFTERGLOW'));

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.url, contains('/users/refunds'));
    });

    test('fetchRefunds mengembalikan daftar kosong saat tidak ada refund',
        () async {
      final adapter = FakeHttpAdapter(200, refundEmptyResponse());
      final repo = HistoryRepository(client: ApiClient(adapter: adapter));

      final refunds = await repo.fetchRefunds();

      expect(refunds, isEmpty);
    });

    test('fetchRefunds menerima daftar yang dibungkus field refunds', () async {
      final adapter = FakeHttpAdapter(200, {
        'success': true,
        'message': 'Riwayat pengembalian dana',
        'data': {'refunds': [refundJson(status: 'processed')]},
      });
      final repo = HistoryRepository(client: ApiClient(adapter: adapter));

      final refunds = await repo.fetchRefunds();

      expect(refunds.length, 1);
      expect(refunds.single.isCompleted, isTrue);
    });

    test('fetchRefunds menolak envelope success:false meski HTTP 200', () async {
      final adapter = FakeHttpAdapter(200, {
        'success': false,
        'message': 'Gagal memuat refund',
        'data': null,
      });
      final repo = HistoryRepository(client: ApiClient(adapter: adapter));

      await expectLater(
        repo.fetchRefunds(),
        throwsA(isA<ApiException>().having(
          (e) => e.serverMessage,
          'serverMessage',
          'Gagal memuat refund',
        )),
      );
    });

    test('fetchRefunds melempar ApiException saat server gagal', () async {
      final adapter = FakeHttpAdapter(500, {
        'success': false,
        'message': 'Server error',
      });
      final repo = HistoryRepository(client: ApiClient(adapter: adapter));

      await expectLater(
        repo.fetchRefunds(),
        throwsA(isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiExceptionKind.server,
        )),
      );
    });
  });
}
