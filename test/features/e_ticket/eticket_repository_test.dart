import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/features/e_ticket/data/e_ticket_models.dart';
import 'package:afterglow_mobile/features/e_ticket/data/e_ticket_repository.dart';

import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';

void main() {
  group('EticketRepository lewat seam HTTP', () {
    test('fetchTickets parsing daftar tiket', () async {
      final adapter = FakeHttpAdapter(200, ticketListResponse());
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final tickets = await repo.fetchTickets();

      expect(tickets.length, 2);
      expect(tickets.first.resolvedTicketCode, contains('TKT-'));
      expect(tickets.first.isActive, isTrue);
      final req = adapter.requests.single;
      expect(req.url, contains('/tickets/'));
      expect(req.method, 'GET');
    });

    test('fetchTickets kosong bila belum ada tiket', () async {
      final adapter = FakeHttpAdapter(200, ticketListEmptyResponse());
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final tickets = await repo.fetchTickets();

      expect(tickets, isEmpty);
    });

    test('fetchTicketDetail parsing QR secret + info lengkap', () async {
      final adapter = FakeHttpAdapter(200, ticketDetailResponse());
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final ticket = await repo.fetchTicketDetail('TKT-0123456789ABCDEF01234567');

      expect(ticket.resolvedTicketCode, 'TKT-0123456789ABCDEF01234567');
      expect(ticket.qrPayload, '1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d');
      expect(ticket.resolvedEventName, contains('Soundtix'));
      expect(ticket.isActive, isTrue);
      final req = adapter.requests.single;
      expect(req.url, contains('/tickets/TKT-'));
      expect(req.method, 'GET');
    });

    test('fetchTicketDetail QR fallback ke kode tiket bila secret kosong', () async {
      final detail = eticketDetailJson(
        ticketCode: 'TKT-AAA',
        qrSecret: '',
        qrCode: null,
        qrData: null,
      );
      final adapter = FakeHttpAdapter(200, ticketDetailResponse(detail));
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      final ticket = await repo.fetchTicketDetail('TKT-AAA');

      expect(ticket.qrPayload, 'TKT-AAA');
      expect(ticket.resolvedTicketCode, 'TKT-AAA');
    });

    test('transferOwner PATCH owner name; body respons PATCH tidak diparsing', () async {
      // Respons parsial (bukan detail penuh) tidak boleh membuat transfer
      // sukses gagal — PATCH tidak dipercaya sebagai sumber truth layar.
      final adapter = FakeHttpAdapter(200, {
        'success': true,
        'message': 'Pemegang tiket diperbarui',
        'data': {'owner_name': 'Ahmad Dahlan'},
      });
      final repo = EticketRepository(client: ApiClient(adapter: adapter));

      await repo.transferOwner(
        ticketCode: 'TKT-0123456789ABCDEF01234567',
        ownerName: 'Ahmad Dahlan',
      );

      final req = adapter.requests.single;
      expect(req.method, 'PATCH');
      expect(req.url, contains('/owner'));
      expect((req.body as Map)['owner_name'], 'Ahmad Dahlan');
    });
  });
}
