// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VoucherPreview _$VoucherPreviewFromJson(Map<String, dynamic> json) =>
    _VoucherPreview(
      voucherId: idFromJson(json['voucher_id']),
      code: json['kode_voucher'] as String? ?? '',
      discountAmount: json['diskon_amount'] == null
          ? 0
          : intFromJson(json['diskon_amount']),
      platformFee: json['platform_fee'] == null
          ? 0
          : intFromJson(json['platform_fee']),
      netTicketAmount: json['net_ticket_amount'] == null
          ? 0
          : intFromJson(json['net_ticket_amount']),
      finalAmount: json['final_amount'] == null
          ? 0
          : intFromJson(json['final_amount']),
    );

Map<String, dynamic> _$VoucherPreviewToJson(_VoucherPreview instance) =>
    <String, dynamic>{
      'voucher_id': instance.voucherId,
      'kode_voucher': instance.code,
      'diskon_amount': instance.discountAmount,
      'platform_fee': instance.platformFee,
      'net_ticket_amount': instance.netTicketAmount,
      'final_amount': instance.finalAmount,
    };

_CheckoutOrder _$CheckoutOrderFromJson(Map<String, dynamic> json) =>
    _CheckoutOrder(
      orderCode: json['order_code'] as String?,
      totalAmount: intOrNullFromJson(json['total_amount']),
      discountAmount: intOrNullFromJson(json['diskon_amount']),
      platformFee: intOrNullFromJson(json['platform_fee']),
      finalAmount: intOrNullFromJson(json['final_amount']),
      status: json['status'] as String?,
      paymentUrl: json['payment_url'] as String?,
      paymentExpiresAt: dateFromJson(json['payment_expires_at']),
    );

Map<String, dynamic> _$CheckoutOrderToJson(_CheckoutOrder instance) =>
    <String, dynamic>{
      'order_code': instance.orderCode,
      'total_amount': instance.totalAmount,
      'diskon_amount': instance.discountAmount,
      'platform_fee': instance.platformFee,
      'final_amount': instance.finalAmount,
      'status': instance.status,
      'payment_url': instance.paymentUrl,
      'payment_expires_at': instance.paymentExpiresAt?.toIso8601String(),
    };
