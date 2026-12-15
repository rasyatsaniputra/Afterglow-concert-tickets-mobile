import 'package:freezed_annotation/freezed_annotation.dart';

import '../../catalog/data/json_parsing.dart';

part 'checkout_models.freezed.dart';
part 'checkout_models.g.dart';

/// Item pilihan tiket untuk checkout — id kategori dari detail event
/// (tiket 07) beserta jumlah tiket yang dipesan (1–10 per backend).
class CheckoutItem {
  const CheckoutItem({required this.categoryId, required this.qty});

  final String categoryId;
  final int qty;

  Map<String, Object?> toJson() => {'category_id': categoryId, 'qty': qty};
}

/// Pratinjau potongan voucher dari `POST /vouchers/validate` — tampil di
/// layar checkout bila voucher valid, sebelum checkout dilakukan.
@freezed
abstract class VoucherPreview with _$VoucherPreview {
  const factory VoucherPreview({
    @JsonKey(name: 'voucher_id', fromJson: idFromJson) String? voucherId,
    @JsonKey(name: 'kode_voucher') @Default('') String code,
    @JsonKey(name: 'diskon_amount', fromJson: intFromJson) @Default(0)
    int discountAmount,
    @JsonKey(name: 'platform_fee', fromJson: intFromJson) @Default(0)
    int platformFee,
    @JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) @Default(0)
    int netTicketAmount,
    @JsonKey(name: 'final_amount', fromJson: intFromJson) @Default(0)
    int finalAmount,
  }) = _VoucherPreview;

  factory VoucherPreview.fromJson(Map<String, Object?> json) =>
      _$VoucherPreviewFromJson(json);
}

/// Pesanan hasil `POST /orders/checkout` — kode order resmi beserta
/// ringkasan total (subtotal − potongan + biaya = total) dan tautan
/// pembayaran untuk tiket berikutnya.
///
/// Field tanpa default: respons yang menyimpang (field hilang/tak terbaca)
/// tetap `null` dan dilaporkan sebagai kegagalan di repository — bukan
/// pesanan berkode kosong atau total Rp0 (temuan audit 06).
@freezed
abstract class CheckoutOrder with _$CheckoutOrder {
  const factory CheckoutOrder({
    @JsonKey(name: 'order_code') String? orderCode,
    @JsonKey(name: 'total_amount', fromJson: intOrNullFromJson)
    int? totalAmount,
    @JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson)
    int? discountAmount,
    @JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson)
    int? platformFee,
    @JsonKey(name: 'final_amount', fromJson: intOrNullFromJson)
    int? finalAmount,
    String? status,
    @JsonKey(name: 'payment_url') String? paymentUrl,
    @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)
    DateTime? paymentExpiresAt,
  }) = _CheckoutOrder;

  factory CheckoutOrder.fromJson(Map<String, Object?> json) =>
      _$CheckoutOrderFromJson(json);
}
