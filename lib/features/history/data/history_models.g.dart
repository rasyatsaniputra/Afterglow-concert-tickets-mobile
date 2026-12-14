// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HistoryLineItem _$HistoryLineItemFromJson(Map<String, dynamic> json) =>
    _HistoryLineItem(
      categoryId: idFromJson(json['categoryId']),
      categoryIdAlt: idFromJson(json['category_id']),
      qty: json['qty'] == null ? 0 : intFromJson(json['qty']),
      price: json['harga'] == null ? 0 : intFromJson(json['harga']),
      priceAlt: json['harga_per_tiket'] == null
          ? 0
          : intFromJson(json['harga_per_tiket']),
      itemSubtotal: json['itemSubtotal'] == null
          ? 0
          : intFromJson(json['itemSubtotal']),
      itemSubtotalAlt: json['subtotal'] == null
          ? 0
          : intFromJson(json['subtotal']),
      categoryName: json['namaKategori'] as String? ?? '',
      categoryNameAlt: json['nama_kategori'] as String? ?? '',
    );

Map<String, dynamic> _$HistoryLineItemToJson(_HistoryLineItem instance) =>
    <String, dynamic>{
      'categoryId': instance.categoryId,
      'category_id': instance.categoryIdAlt,
      'qty': instance.qty,
      'harga': instance.price,
      'harga_per_tiket': instance.priceAlt,
      'itemSubtotal': instance.itemSubtotal,
      'subtotal': instance.itemSubtotalAlt,
      'namaKategori': instance.categoryName,
      'nama_kategori': instance.categoryNameAlt,
    };

_HistoryOrderSummary _$HistoryOrderSummaryFromJson(Map<String, dynamic> json) =>
    _HistoryOrderSummary(
      orderCode: json['order_code'] as String? ?? '',
      eventId: idFromJson(json['event_id']),
      eventName: json['event_name'] as String?,
      eventNameAlt: json['nama_event'] as String?,
      totalAmount: json['total_amount'] == null
          ? 0
          : intFromJson(json['total_amount']),
      discountAmount: json['diskon_amount'] == null
          ? 0
          : intFromJson(json['diskon_amount']),
      platformFee: json['platform_fee'] == null
          ? 0
          : intFromJson(json['platform_fee']),
      finalAmount: json['final_amount'] == null
          ? 0
          : intFromJson(json['final_amount']),
      status: json['status'] as String? ?? '',
      paymentExpiresAt: dateFromJson(json['payment_expires_at']),
      createdAt: dateFromJson(json['created_at']),
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => HistoryLineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HistoryLineItem>[],
    );

Map<String, dynamic> _$HistoryOrderSummaryToJson(
  _HistoryOrderSummary instance,
) => <String, dynamic>{
  'order_code': instance.orderCode,
  'event_id': instance.eventId,
  'event_name': instance.eventName,
  'nama_event': instance.eventNameAlt,
  'total_amount': instance.totalAmount,
  'diskon_amount': instance.discountAmount,
  'platform_fee': instance.platformFee,
  'final_amount': instance.finalAmount,
  'status': instance.status,
  'payment_expires_at': instance.paymentExpiresAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'items': instance.items,
};

_HistoryOrderDetail _$HistoryOrderDetailFromJson(Map<String, dynamic> json) =>
    _HistoryOrderDetail(
      orderCode: json['order_code'] as String? ?? '',
      eventId: idFromJson(json['event_id']),
      eventName: json['event_name'] as String?,
      eventNameAlt: json['nama_event'] as String?,
      totalAmount: json['total_amount'] == null
          ? 0
          : intFromJson(json['total_amount']),
      discountAmount: json['diskon_amount'] == null
          ? 0
          : intFromJson(json['diskon_amount']),
      platformFee: json['platform_fee'] == null
          ? 0
          : intFromJson(json['platform_fee']),
      finalAmount: json['final_amount'] == null
          ? 0
          : intFromJson(json['final_amount']),
      status: json['status'] as String? ?? '',
      paymentExpiresAt: dateFromJson(json['payment_expires_at']),
      createdAt: dateFromJson(json['created_at']),
      paymentMethod: json['payment_method'] as String?,
      paymentChannel: json['payment_channel'] as String?,
      paidAt: dateFromJson(json['paid_at']),
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => HistoryLineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HistoryLineItem>[],
    );

Map<String, dynamic> _$HistoryOrderDetailToJson(_HistoryOrderDetail instance) =>
    <String, dynamic>{
      'order_code': instance.orderCode,
      'event_id': instance.eventId,
      'event_name': instance.eventName,
      'nama_event': instance.eventNameAlt,
      'total_amount': instance.totalAmount,
      'diskon_amount': instance.discountAmount,
      'platform_fee': instance.platformFee,
      'final_amount': instance.finalAmount,
      'status': instance.status,
      'payment_expires_at': instance.paymentExpiresAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'payment_method': instance.paymentMethod,
      'payment_channel': instance.paymentChannel,
      'paid_at': instance.paidAt?.toIso8601String(),
      'items': instance.items,
    };

_HistoryReceipt _$HistoryReceiptFromJson(Map<String, dynamic> json) =>
    _HistoryReceipt(
      orderCode: json['order_code'] as String? ?? '',
      status: json['status'] as String? ?? '',
      totalAmount: json['total_amount'] == null
          ? 0
          : intFromJson(json['total_amount']),
      discountAmount: json['diskon_amount'] == null
          ? 0
          : intFromJson(json['diskon_amount']),
      platformFee: json['platform_fee'] == null
          ? 0
          : intFromJson(json['platform_fee']),
      finalAmount: json['final_amount'] == null
          ? 0
          : intFromJson(json['final_amount']),
      paymentMethod: json['payment_method'] as String?,
      paymentChannel: json['payment_channel'] as String?,
      paidAt: dateFromJson(json['paid_at']),
      eventName: json['event_name'] as String?,
      eventNameAlt: json['nama_event'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => HistoryLineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HistoryLineItem>[],
    );

Map<String, dynamic> _$HistoryReceiptToJson(_HistoryReceipt instance) =>
    <String, dynamic>{
      'order_code': instance.orderCode,
      'status': instance.status,
      'total_amount': instance.totalAmount,
      'diskon_amount': instance.discountAmount,
      'platform_fee': instance.platformFee,
      'final_amount': instance.finalAmount,
      'payment_method': instance.paymentMethod,
      'payment_channel': instance.paymentChannel,
      'paid_at': instance.paidAt?.toIso8601String(),
      'event_name': instance.eventName,
      'nama_event': instance.eventNameAlt,
      'items': instance.items,
    };

_RefundItem _$RefundItemFromJson(Map<String, dynamic> json) => _RefundItem(
  id: idFromJson(json['id']),
  orderCode: json['order_code'] as String? ?? '',
  eventName: json['event_name'] as String?,
  eventNameAlt: json['nama_event'] as String?,
  amount: json['amount'] == null ? 0 : intFromJson(json['amount']),
  refundAmountAlt: json['refund_amount'] == null
      ? 0
      : intFromJson(json['refund_amount']),
  status: json['status'] as String? ?? '',
  createdAt: dateFromJson(json['created_at']),
  processedAt: dateFromJson(json['processed_at']),
  completedAt: dateFromJson(json['completed_at']),
);

Map<String, dynamic> _$RefundItemToJson(_RefundItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_code': instance.orderCode,
      'event_name': instance.eventName,
      'nama_event': instance.eventNameAlt,
      'amount': instance.amount,
      'refund_amount': instance.refundAmountAlt,
      'status': instance.status,
      'created_at': instance.createdAt?.toIso8601String(),
      'processed_at': instance.processedAt?.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
    };

_HistoryResendResult _$HistoryResendResultFromJson(Map<String, dynamic> json) =>
    _HistoryResendResult(
      orderCode: json['order_code'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );

Map<String, dynamic> _$HistoryResendResultToJson(
  _HistoryResendResult instance,
) => <String, dynamic>{
  'order_code': instance.orderCode,
  'message': instance.message,
};
