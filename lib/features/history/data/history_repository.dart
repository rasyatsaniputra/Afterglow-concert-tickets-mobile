import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'history_models.dart';

/// Contract data riwayat order (issue 13) + refund (issue 14).
///
/// Endpoints:
/// - `GET /orders/` — daftar seluruh order customer (filter status opsional)
/// - `GET /orders/{order_code}` — detail order lama
/// - `GET /orders/{code}/receipt` + alias `/payments/receipt/{code}` — kuitansi
/// - `POST /orders/{code}/resend` — kirim ulang e-tiket ke email
/// - `GET /users/refunds` — daftar refund
class HistoryRepository {
  HistoryRepository({required this.client});

  final ApiClient client;

  /// Daftar seluruh riwayat order customer.
  Future<List<HistoryOrderSummary>> fetchHistory() async {
    final response = await client.get<Object?>('/orders/');
    final data = envelopeData(response);
    final list = _asList(data);
    return _parseList(list, HistoryOrderSummary.fromJson);
  }

  /// Detail order lama berdasar kode order.
  Future<HistoryOrderDetail> fetchOrderDetail(String orderCode) async {
    final response = await client.get<Object?>(
      '/orders/${Uri.encodeComponent(orderCode)}',
    );
    return _mapData(response, HistoryOrderDetail.fromJson);
  }

  /// Kuitansi — coba dari `/orders/.../receipt` dulu, fallback ke payments
  /// alias agar tahan format backend yang bervariasi.
  Future<HistoryReceipt> fetchReceipt(String orderCode) async {
    final encoded = Uri.encodeComponent(orderCode);
    Object? ordersResponse;
    ApiException? ordersNotFound;
    try {
      ordersResponse = await client.get<Object?>('/orders/$encoded/receipt');
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow;
      ordersNotFound = e;
    }
    if (ordersResponse != null) {
      return _mapData(ordersResponse, _normalizedReceipt);
    }
    Object? paymentsResponse;
    try {
      paymentsResponse = await client.get<Object?>('/payments/receipt/$encoded');
    } on ApiException catch (e) {
      if (e.statusCode == 404 && ordersNotFound != null) throw ordersNotFound;
      rethrow;
    }
    if (paymentsResponse != null) {
      return _mapData(paymentsResponse, _normalizedReceipt);
    }
    // Seharusnya tidak tercapai — fetchReceipt dipanggil dengan order paid.
    throw ApiException(ApiExceptionKind.server);
  }

  /// Daftar refund customer — menunggu diproses maupun yang sudah selesai.
  Future<List<RefundItem>> fetchRefunds() async {
    final response = await client.get<Object?>('/users/refunds');
    // HTTP 200 dengan `success: false` adalah penolakan, bukan daftar kosong —
    // kalau tidak dicek, layar akan salah menampilkan empty state.
    if (response is Map<String, Object?> && response['success'] == false) {
      throw ApiException(
        ApiExceptionKind.request,
        serverMessage: response['message'] as String?,
      );
    }
    return _parseList(_asList(envelopeData(response)), RefundItem.fromJson);
  }

  /// Kirim ulang e-tiket ke email pembeli (POST resend).
  Future<HistoryResendResult> resendEticket(String orderCode) async {
    final response = await client.post<Object?>(
      '/orders/${Uri.encodeComponent(orderCode)}/resend',
    );
    if (response is! Map<String, Object?>) {
      throw ApiException(ApiExceptionKind.server);
    }
    // Envelope Soundtix `{success, message, data}` — HTTP 200 dengan
    // `success: false` tetap penolakan, bukan sukses.
    if (response['success'] == false) {
      throw ApiException(
        ApiExceptionKind.request,
        serverMessage: response['message'] as String?,
      );
    }
    final data = response['data'];
    final message = response['message'] as String?;
    if (data is Map<String, Object?>) {
      try {
        final result = HistoryResendResult.fromJson(data);
        return result.orderCode.isEmpty
            ? result.copyWith(orderCode: orderCode)
            : result;
      } on TypeError {
        return HistoryResendResult(orderCode: orderCode, message: message ?? '');
      }
    }
    return HistoryResendResult(orderCode: orderCode, message: message ?? '');
  }

  List<Object?> _asList(Object? data) {
    if (data == null) return const [];
    if (data is List<Object?>) return data;
    if (data is List) return data.cast<Object?>();
    if (data is Map<String, Object?>) {
      // Beberapa backend membungkus daftar di field `items`/`orders`/`refunds`.
      for (final key in const ['items', 'orders', 'refunds', 'data']) {
        final inner = data[key];
        if (inner is List) return inner.cast<Object?>();
        if (inner is List<Object?>) return inner;
      }
      throw ApiException(ApiExceptionKind.server);
    }
    throw ApiException(ApiExceptionKind.server);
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
  static HistoryReceipt _normalizedReceipt(Map<String, Object?> json) {
    final pricing = json['pricing'];
    final payment = json['payment'];
    final event = json['event'];
    return HistoryReceipt.fromJson({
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

  List<T> _parseList<T>(
    List<Object?> raw,
    T Function(Map<String, Object?> json) parse,
  ) {
    try {
      return raw
          .whereType<Map<String, Object?>>()
          .map((e) => parse(e))
          .toList();
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepository(client: ref.watch(apiClientProvider)),
);
