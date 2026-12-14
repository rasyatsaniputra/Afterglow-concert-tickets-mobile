// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_active_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderLineItem _$OrderLineItemFromJson(Map<String, dynamic> json) =>
    _OrderLineItem(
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

Map<String, dynamic> _$OrderLineItemToJson(_OrderLineItem instance) =>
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

_ActiveOrder _$ActiveOrderFromJson(Map<String, dynamic> json) => _ActiveOrder(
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
  paymentUrl: json['payment_url'] as String?,
  paymentExpiresAt: dateFromJson(json['payment_expires_at']),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderLineItem>[],
);

Map<String, dynamic> _$ActiveOrderToJson(_ActiveOrder instance) =>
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
      'payment_url': instance.paymentUrl,
      'payment_expires_at': instance.paymentExpiresAt?.toIso8601String(),
      'items': instance.items,
    };

_OrderReceipt _$OrderReceiptFromJson(Map<String, dynamic> json) =>
    _OrderReceipt(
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
              ?.map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrderLineItem>[],
    );

Map<String, dynamic> _$OrderReceiptToJson(_OrderReceipt instance) =>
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

_MockPayResult _$MockPayResultFromJson(Map<String, dynamic> json) =>
    _MockPayResult(
      orderCode: json['order_code'] as String? ?? '',
      status: json['status'] as String? ?? '',
      finalAmount: json['final_amount'] == null
          ? 0
          : intFromJson(json['final_amount']),
    );

Map<String, dynamic> _$MockPayResultToJson(_MockPayResult instance) =>
    <String, dynamic>{
      'order_code': instance.orderCode,
      'status': instance.status,
      'final_amount': instance.finalAmount,
    };
