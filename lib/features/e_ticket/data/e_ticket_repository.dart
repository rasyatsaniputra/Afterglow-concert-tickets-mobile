import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'e_ticket_models.dart';

/// Kontrak data e-tiket (tiket 11): `GET /tickets/` daftar tiket milik Penonton
/// dan `GET /tickets/{ticket_code}` detail + QR secret. Semua lewat
/// [ApiClient] (seam HTTP tunggal).
class EticketRepository {
  EticketRepository({required this.client});

  final ApiClient client;

  /// Daftar tiket milik Penonton yang sedang Sign in.
  ///
  /// Backend: `GET /tickets/` — optional filter `status`, `event_id`, tetapi
  /// untuk daftar "tiket saya" tidak diberi filter (semua status).
  Future<List<EticketSummary>> fetchTickets({String status = ''}) async {
    final query = <String, dynamic>{};
    if (status.trim().isNotEmpty) query['status'] = status.trim();
    final response = await client.get<Object?>(
      '/tickets/',
      query: query.isEmpty ? null : query,
    );
    final data = envelopeData(response);
    if (data is! List) throw ApiException(ApiExceptionKind.server);
    try {
      return [
        for (final item in data)
          EticketSummary.fromJson(item as Map<String, Object?>),
      ];
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// Detail tiket berdasar kode tiket (QR secret).
  Future<EticketDetail> fetchTicketDetail(String ticketCode) async {
    final encoded = Uri.encodeComponent(ticketCode.trim());
    final response = await client.get<Object?>('/tickets/$encoded');
    return _mapData(response, EticketDetail.fromJson);
  }

  /// Transfer kepemilikan tiket — mengubah owner name (tiket 12, tapi di sini
  /// dipakai oleh modul e-tiket agar dapat dipanggil dari layar detail).
  /// Endpoint: `PATCH /tickets/{ticket_code}/owner` body `{owner_name}`.
  ///
  /// Body respons PATCH TIDAK dipercaya sebagai sumber truth layar: respons
  /// parsial/berbeda bentuk tidak boleh membuat transfer sukses tampil gagal
  /// atau QR/nama event hilang. Pemanggil memuat ulang detail lewat
  /// [fetchTicketDetail] setelah PATCH sukses (issue 04).
  Future<void> transferOwner({
    required String ticketCode,
    required String ownerName,
  }) async {
    final encoded = Uri.encodeComponent(ticketCode.trim());
    await client.patch<Object?>(
      '/tickets/$encoded/owner',
      body: {'owner_name': ownerName.trim()},
    );
  }

  T _mapData<T>(
    Object? response,
    T Function(Map<String, Object?> json) parse,
  ) {
    final data = envelopeDataMap(response);
    try {
      return parse(data);
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }
}

final eticketRepositoryProvider = Provider<EticketRepository>(
  (ref) => EticketRepository(client: ref.watch(apiClientProvider)),
);
