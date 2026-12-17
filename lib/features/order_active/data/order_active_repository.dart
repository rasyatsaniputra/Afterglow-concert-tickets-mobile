import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'order_active_models.dart';

/// Contract data order aktif + bayar mock + sinkronisasi + kuitansi + batal
/// (tiket 10) — semua endpoint lewat [ApiClient] (seam HTTP).
///
/// Backend:
/// - aktif: `GET /users/active-order`
/// - detail order: `GET /orders/{code}` (opsional fallback / dipakai polling)
/// - mock pay: `POST /payments/mock-pay/{code}`
/// - sinkronisasi: `POST /orders/{code}/sync-payment`
/// - kuitansi: `GET /payments/receipt/{code}` alias `GET /orders/{code}/receipt`
/// - batal: `POST /orders/{code}/cancel`
class OrderActiveRepository {
  OrderActiveRepository({required this.client});

  final ApiClient client;

  /// Order aktif (pending, 15 menit) milik customer — untuk floating banner
  /// dan layar order aktif. Null bila tidak ada pesanan pending.
  ///
  /// Endpoint ringkasan `/users/active-order` tidak memuat `platform_fee`,
  /// `diskon_amount`, maupun `items` — rincian dihidrasi dari
  /// `GET /orders/{code}`; bila detail gagal, ringkasan tetap dipakai.
  Future<ActiveOrder?> fetchActiveOrder() async {
    final response = await client.get<Object?>('/users/active-order');
    final data = _envelopeDataNullable(response);
    if (data == null) return null;
    try {
      final summary = ActiveOrder.fromJson(data);
      // Guard di sumbernya (temuan audit 06): order tanpa kode tidak bisa
      // dilacak — jangan biarkan tersandung ke `/orders/` dengan segmen
      // path kosong; diperlakukan sebagai tidak ada pesanan aktif.
      if (summary.orderCode.trim().isEmpty) return null;
      try {
        return await fetchOrderDetail(summary.orderCode);
      } on Exception {
        return summary;
      }
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// Guard segmen path (temuan audit 06): endpoint order aktif memakai
  /// kode order sebagai segmen path — kode kosong berarti salah endpoint
  /// (404 senyap), jadi ditolak di sumbernya sebelum request dibentuk.
  void _ensureOrderCode(String orderCode) {
    if (orderCode.trim().isEmpty) {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// Detail pesanan berdasar kode order — untuk sinkronisasi status dan
  /// polling setelah mock-pay.
  Future<ActiveOrder> fetchOrderDetail(String orderCode) async {
    _ensureOrderCode(orderCode);
    final response = await client.get<Object?>(
      '/orders/${Uri.encodeComponent(orderCode)}',
    );
    return _mapData(response, ActiveOrder.fromJson);
  }

  /// Memproses pelunasan mock secara instan (tiket 10, dev mode).
  Future<MockPayResult> mockPay(String orderCode) async {
    _ensureOrderCode(orderCode);
    final response = await client.post<Object?>(
      '/payments/mock-pay/${Uri.encodeComponent(orderCode)}',
    );
    return _mapData(response, MockPayResult.fromJson);
  }

  /// Sinkronisasi ulang status pembayaran — memeriksa invoice Xendit dan
  /// memperbarui order/tiket/refund bila webhook tertinggal.
  ///
  /// Backend mengembalikan `data` berupa
  /// `{sync_status, invoice_status, order: {…detail order…}}` — order
  /// dihidrasi dari `data.order`; bentuk order langsung di level atas tetap
  /// diterima (payload dev/mock).
  Future<ActiveOrder> syncPayment(String orderCode) async {
    _ensureOrderCode(orderCode);
    final response = await client.post<Object?>(
      '/orders/${Uri.encodeComponent(orderCode)}/sync-payment',
    );
    final data = envelopeDataMap(response);
    final nestedOrder = data['order'];
    final orderJson =
        nestedOrder is Map<String, Object?> ? nestedOrder : data;
    try {
      return ActiveOrder.fromJson(orderJson);
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// Kuitansi resmi — dicoba dari alias payments dulu; bila 404 dicoba alias
  /// orders (backend punya dua rute).
  Future<OrderReceipt> fetchReceipt(String orderCode) async {
    _ensureOrderCode(orderCode);
    final encoded = Uri.encodeComponent(orderCode);
    ApiException? firstNotFound;
    Object? paymentsResponse;
    try {
      paymentsResponse = await client.get<Object?>(
        '/payments/receipt/$encoded',
      );
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow;
      firstNotFound = e;
    }
    if (paymentsResponse != null) {
      return _mapData(paymentsResponse, _normalizedReceipt);
    }
    Object? ordersResponse;
    try {
      ordersResponse = await client.get<Object?>('/orders/$encoded/receipt');
    } on ApiException catch (e) {
      if (e.statusCode == 404 && firstNotFound != null) throw firstNotFound;
      rethrow;
    }
    return _mapData(ordersResponse, _normalizedReceipt);
  }

  /// Membatalkan pesanan pending — mengembalikan kuota hold dan kuota voucher.
  Future<void> cancelOrder(String orderCode) async {
    _ensureOrderCode(orderCode);
    await client.post<Object?>(
      '/orders/${Uri.encodeComponent(orderCode)}/cancel',
    );
  }

  Map<String, Object?>? _envelopeDataNullable(Object? response) {
    if (response is! Map<String, Object?>) {
      throw ApiException(ApiExceptionKind.server);
    }
    final data = response['data'];
    if (data == null) return null;
    if (data is! Map<String, Object?>) {
      throw ApiException(ApiExceptionKind.server);
    }
    return data;
  }

  T _mapData<T>(Object? response, T Function(Map<String, Object?> json) parse) {
    final data = envelopeDataMap(response);
    try {
      return parse(data);
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }

  /// Backend kuitansi menyarangkan rincian di `pricing`, `payment`, dan
  /// `event` — diratakan ke level atas agar cocok dengan parsing model.
  static OrderReceipt _normalizedReceipt(Map<String, Object?> json) {
    final pricing = json['pricing'];
    final payment = json['payment'];
    final event = json['event'];
    return OrderReceipt.fromJson({
      ...json,
      if (pricing is Map<String, Object?>)
        ...pricing.map((k, v) => MapEntry(k.toString(), v)),
      if (payment is Map<String, Object?>) ...{
        'payment_method': payment['payment_method'] ?? payment['method'],
        'payment_channel': payment['channel'] ?? payment['payment_channel'],
        if (payment['paid_at'] != null) 'paid_at': payment['paid_at'],
      },
      if (event is Map<String, Object?> &&
          event['nama_event'] is String &&
          (event['nama_event'] as String).isNotEmpty)
        'nama_event': event['nama_event'],
    });
  }
}

final orderActiveRepositoryProvider = Provider<OrderActiveRepository>(
  (ref) => OrderActiveRepository(client: ref.watch(apiClientProvider)),
);
