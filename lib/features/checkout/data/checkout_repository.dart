import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'checkout_models.dart';

/// Kontrak data checkout (tiket 09): `POST /vouchers/validate` untuk
/// pratinjau potongan voucher sebelum pesanan dibuat, dan
/// `POST /orders/checkout` untuk membuat pesanan. Semua respons berbentuk
/// envelope `{success, message, data}` dan lewat [ApiClient] (seam HTTP).
class CheckoutRepository {
  CheckoutRepository({required this.client});

  final ApiClient client;

  /// Mengecek voucher untuk event dan subtotal tertentu. Bila voucher
  /// ditolak (kedaluwarsa, kuota habis, minimum belanja), backend menjawab
  /// 4xx berisi alasan — dilempar sebagai [ApiException] dengan
  /// [ApiException.serverMessage] terisi agar layar menampilkan alasannya.
  Future<VoucherPreview> validateVoucher({
    required String code,
    required String eventId,
    required int subtotal,
  }) async {
    final response = await client.post<Object?>(
      '/vouchers/validate',
      body: {'kode_voucher': code, 'event_id': eventId, 'subtotal': subtotal},
    );
    return _mapData(response, VoucherPreview.fromJson);
  }

  /// Membuat pesanan dari pilihan tiket per kategori (dan kode voucher
  /// bila ada). Backend menahan kuota 15 menit; kunci idempotensi dibuat
  /// di sini agar tombol checkout yang tertekan dua kali tidak membuat
  /// dua pesanan.
  ///
  /// Guard di sumbernya (temuan audit 06): respons tanpa `order_code`
  /// valid dilaporkan sebagai kegagalan server — bukan pesanan berkode
  /// kosong yang menyandera layar sukses dan modul order aktif.
  Future<CheckoutOrder> checkout({
    required String eventId,
    required List<CheckoutItem> items,
    String? voucherCode,
  }) async {
    final response = await client.post<Object?>(
      '/orders/checkout',
      body: {
        'event_id': eventId,
        'items': [for (final item in items) item.toJson()],
        if (voucherCode != null && voucherCode.isNotEmpty)
          'voucher_code': voucherCode,
        'idempotency_key': _generateIdempotencyKey(),
      },
    );
    final order = _mapData(response, CheckoutOrder.fromJson);
    if (order.orderCode?.trim().isEmpty ?? true) {
      throw ApiException(ApiExceptionKind.server);
    }
    return order;
  }

  /// Isi `data` dari envelope lalu parse; bentuk menyimpang dilaporkan
  /// sebagai kesalahan server, bukan crash parse.
  T _mapData<T>(Object? response, T Function(Map<String, Object?> json) parse) {
    final data = envelopeDataMap(response);
    try {
      return parse(data);
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// UUID v4 dari `Random.secure` — bentuk yang diminta backend untuk
  /// kunci idempotensi (bekerja tanpa paket tambahan).
  String _generateIdempotencyKey() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(client: ref.watch(apiClientProvider)),
);
