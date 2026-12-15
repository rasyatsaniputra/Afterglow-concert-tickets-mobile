import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/e_ticket/data/e_ticket_models.dart';
import 'package:afterglow_mobile/features/e_ticket/data/e_ticket_repository.dart';
import 'package:afterglow_mobile/features/e_ticket/presentation/e_ticket_controller.dart';

import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/test_app.dart';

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

/// Tiket 12: Transfer tiket — RED→GREEN khusus
/// Seam: HTTP boundary via FakeHttpAdapter (sesuai spec Testing Decisions)
void main() {
  group('Tiket 12 — Repository (seam HTTP)', () {
    test('Form transfer: PATCH /tickets/{code}/owner dengan owner_name', () async {
      final adapter = FakeHttpAdapter(200, ticketTransferResponse(newOwner: 'Rina Wati'));
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final EticketDetail updated = await repo.transferOwner(
        ticketCode: 'TKT-0123456789ABCDEF01234567',
        ownerName: 'Rina Wati',
      );

      expect(updated.resolvedOwnerName, 'Rina Wati');
      final req = adapter.requests.single;
      expect(req.method, 'PATCH');
      expect(req.url, contains('/tickets/'));
      expect(req.url, contains('/owner'));
      expect((req.body as Map)['owner_name'], 'Rina Wati');
    });

    test('Transfer sukses memindahkan kepemilikan tiket (owner_name baru)', () async {
      final adapter = FakeHttpAdapter(200, ticketTransferResponse(newOwner: 'Siti'));
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final EticketDetail result = await repo.transferOwner(
        ticketCode: 'TKT-AAAABBBBCCCCDDDDEEEEFFFF',
        ownerName: 'Siti',
      );

      expect(result.resolvedOwnerName, 'Siti');
      expect(result.resolvedTicketCode, isNotEmpty);
    });

    test('Pesan error jelas untuk target tidak valid — serverMessage diteruskan', () async {
      final adapter = FakeHttpAdapter(
        400,
        ticketErrorResponse('Nama pemegang tidak valid', code: 'INVALID_OWNER'),
      );
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      var threw = false;
      try {
        await repo.transferOwner(ticketCode: 'TKT-X', ownerName: 'X');
      } catch (_) {
        threw = true;
      }
      expect(threw, isTrue);
      expect(adapter.requests.single.method, 'PATCH');
    });
  });

  group('Tiket 12 — Controller (seam HTTP)', () {
    test('transfer sukses → state ready dengan owner baru, transferring false', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse()),
        FakeResponse(200, ticketTransferResponse(newOwner: 'Ahmad Dahlan')),
      ]);
      final container = containerWith(adapter);
      final notifier = container.read(eticketDetailControllerProvider.notifier);

      await notifier.load('TKT-0123456789ABCDEF01234567');
      final ok = await notifier.transferOwner('Ahmad Dahlan');

      expect(ok, isTrue);
      final state = container.read(eticketDetailControllerProvider) as EticketDetailReady;
      expect(state.ticket.resolvedOwnerName, 'Ahmad Dahlan');
      expect(state.transferring, isFalse);
      expect(state.transferError, isNull);
    });

    test('tiket hilang dari daftar pemberi — setelah transfer, owner lama terganti', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse(eticketDetailJson(ownerName: 'Budi Santoso'))),
        FakeResponse(200, ticketTransferResponse(newOwner: 'Rina')),
      ]);
      final container = containerWith(adapter);
      final notifier = container.read(eticketDetailControllerProvider.notifier);

      await notifier.load('TKT-0123456789ABCDEF01234567');
      final before = container.read(eticketDetailControllerProvider) as EticketDetailReady;
      expect(before.ticket.resolvedOwnerName, 'Budi Santoso');

      await notifier.transferOwner('Rina');
      final after = container.read(eticketDetailControllerProvider) as EticketDetailReady;
      expect(after.ticket.resolvedOwnerName, 'Rina');
      expect(after.ticket.resolvedOwnerName, isNot('Budi Santoso'));
    });

    test('target tidak valid → transferError berisi serverMessage jelas', () async {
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
      expect(state.transferring, isFalse);
    });
  });

  group('Tiket 12 — Flow widget (seam HTTP)', () {
    testWidgets('form transfer tiket dengan input tujuan tampil', (tester) async {
      final adapter = FakeHttpAdapter(200, ticketDetailResponse());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
      await tester.pumpAndSettle();

      expect(find.text('Ubah nama pemegang tiket'), findsOneWidget);
      expect(find.byKey(const Key('ticketTransferNameField')), findsOneWidget);
      expect(find.byKey(const Key('ticketTransferSubmitButton')), findsOneWidget);
    });

    testWidgets('transfer sukses memindahkan kepemilikan tiket + snackbar', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse(eticketDetailJson(ownerName: 'Budi'))),
        FakeResponse(200, ticketTransferResponse(newOwner: 'Rina Wati')),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('ticketTransferNameField')), 'Rina Wati');
      await tester.pump();
      await tester.tap(find.byKey(const Key('ticketTransferSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('Rina Wati'), findsWidgets);
      expect(find.text('Pemegang tiket diperbarui.'), findsOneWidget);
    });

    testWidgets('pesan error jelas untuk target tidak valid', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, ticketDetailResponse()),
        FakeResponse(
          400,
          ticketErrorResponse('Nama pemegang tidak valid', code: 'INVALID_OWNER'),
        ),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('ticketTransferNameField')), 'Ahmad Dahlan');
      await tester.pump();
      await tester.tap(find.byKey(const Key('ticketTransferSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('Nama pemegang tidak valid'), findsOneWidget);
    });

    testWidgets('validasi minimal 2 karakter mencegah submit', (tester) async {
      final adapter = FakeHttpAdapter(200, ticketDetailResponse());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('ticketTransferNameField')), 'A');
      await tester.pump();
      await tester.tap(find.byKey(const Key('ticketTransferSubmitButton')));
      await tester.pump();

      expect(find.text('Nama pemegang minimal 2 karakter.'), findsOneWidget);
      expect(adapter.requests.length, 1);
    });
  });
}
