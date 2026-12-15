import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/e_ticket/data/e_ticket_models.dart';
import 'package:afterglow_mobile/features/e_ticket/presentation/e_ticket_controller.dart';

import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';

ProviderContainer containerWith(FakeHttpAdapter adapter) {
  final store = MemoryTokenStore();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(store),
      apiClientProvider.overrideWithValue(
        ApiClient(adapter: adapter, tokenStore: store),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('EticketListController lewat seam HTTP', () {
    test('load menampilkan daftar tiket', () async {
      final adapter = FakeHttpAdapter(200, ticketListResponse());
      final container = containerWith(adapter);

      await container.read(eticketListControllerProvider.notifier).load();

      final state = container.read(eticketListControllerProvider);
      expect(state, isA<EticketListReady>());
      final ready = state as EticketListReady;
      expect(ready.tickets.length, 2);
      expect(ready.tickets.first.resolvedTicketCode, contains('TKT-'));
    });

    test('load kosong bila belum ada tiket', () async {
      final adapter = FakeHttpAdapter(200, ticketListEmptyResponse());
      final container = containerWith(adapter);

      await container.read(eticketListControllerProvider.notifier).load();

      final state = container.read(eticketListControllerProvider) as EticketListReady;
      expect(state.tickets, isEmpty);
    });
  });

  group('EticketDetailController lewat seam HTTP', () {
    test('load menampilkan detail + QR payload', () async {
      final adapter = FakeHttpAdapter(200, ticketDetailResponse());
      final container = containerWith(adapter);

      await container
          .read(eticketDetailControllerProvider.notifier)
          .load('TKT-0123456789ABCDEF01234567');

      final state = container.read(eticketDetailControllerProvider);
      expect(state, isA<EticketDetailReady>());
      final ready = state as EticketDetailReady;
      expect(ready.ticket.qrPayload, '1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d');
      expect(ready.ticket.resolvedEventName, contains('Soundtix'));
    });

    test('transferOwner sukses memperbarui nama pemegang', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse()),
        FakeResponse(200, ticketTransferResponse(newOwner: 'Ahmad Dahlan')),
        FakeResponse(200, ticketDetailResponse(eticketDetailJson(ownerName: 'Ahmad Dahlan'))),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(eticketDetailControllerProvider.notifier);
      await notifier.load('TKT-0123456789ABCDEF01234567');
      final ok = await notifier.transferOwner('Ahmad Dahlan');

      expect(ok, isTrue);
      final state = container.read(eticketDetailControllerProvider) as EticketDetailReady;
      expect(state.ticket.resolvedOwnerName, 'Ahmad Dahlan');
    });

    test('transferOwner gagal menampilkan pesan server', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse()),
        FakeResponse(
          400,
          ticketErrorResponse('Nama pemegang tidak valid', code: 'INVALID_OWNER'),
        ),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(eticketDetailControllerProvider.notifier);
      await notifier.load('TKT-0123456789ABCDEF01234567');
      final ok = await notifier.transferOwner('A');

      expect(ok, isFalse);
      final state = container.read(eticketDetailControllerProvider) as EticketDetailReady;
      expect(state.transferError, isNotNull);
      expect(state.transferError!.serverMessage, contains('tidak valid'));
    });
  });
}
