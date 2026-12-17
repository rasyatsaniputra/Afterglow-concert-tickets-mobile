import 'package:freezed_annotation/freezed_annotation.dart';

import '../../catalog/data/json_parsing.dart';

part 'order_active_models.freezed.dart';
part 'order_active_models.g.dart';

/// Item tiket dalam order aktif — bentuk yang dikembalikan
/// `GET /users/active-order` dan `GET /orders/{code}` (backend menyisipkan
/// ringkasan kategori serupa `checkoutOrderJson.items`).
@freezed
abstract class OrderLineItem with _$OrderLineItem {
  const factory OrderLineItem({
    @JsonKey(name: 'categoryId', fromJson: idFromJson) String? categoryId,
    @JsonKey(name: 'category_id', fromJson: idFromJson) String? categoryIdAlt,
    @JsonKey(fromJson: intFromJson) @Default(0) int qty,
    @JsonKey(name: 'harga', fromJson: intFromJson) @Default(0) int price,
    @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) @Default(0)
    int priceAlt,
    @JsonKey(name: 'itemSubtotal', fromJson: intFromJson) @Default(0)
    int itemSubtotal,
    @JsonKey(name: 'subtotal', fromJson: intFromJson) @Default(0)
    int itemSubtotalAlt,
    @JsonKey(name: 'namaKategori') @Default('') String categoryName,
    @JsonKey(name: 'nama_kategori') @Default('') String categoryNameAlt,
  }) = _OrderLineItem;

  factory OrderLineItem.fromJson(Map<String, Object?> json) =>
      _$OrderLineItemFromJson(json);
}

extension OrderLineItemX on OrderLineItem {
  String get resolvedCategoryId => categoryId ?? categoryIdAlt ?? '';
  String get resolvedCategoryName {
    if (categoryName.trim().isNotEmpty) return categoryName;
    if (categoryNameAlt.trim().isNotEmpty) return categoryNameAlt;
    return resolvedCategoryId;
  }

  int get resolvedPrice {
    if (price > 0) return price;
    return priceAlt;
  }

  int get resolvedSubtotal {
    if (itemSubtotal > 0) return itemSubtotal;
    if (itemSubtotalAlt > 0) return itemSubtotalAlt;
    return resolvedPrice * qty;
  }
}

/// Order aktif dari `GET /users/active-order` — serupa CheckoutOrder namun
/// dilengkapi items dan nama event bila tersedia.
@freezed
abstract class ActiveOrder with _$ActiveOrder {
  const factory ActiveOrder({
    @JsonKey(name: 'order_code') @Default('') String orderCode,
    @JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,
    @JsonKey(name: 'event_name') String? eventName,
    @JsonKey(name: 'nama_event') String? eventNameAlt,
    @JsonKey(name: 'total_amount', fromJson: intFromJson) @Default(0)
    int totalAmount,
    @JsonKey(name: 'diskon_amount', fromJson: intFromJson) @Default(0)
    int discountAmount,
    @JsonKey(name: 'platform_fee', fromJson: intFromJson) @Default(0)
    int platformFee,
    @JsonKey(name: 'final_amount', fromJson: intFromJson) @Default(0)
    int finalAmount,
    @Default('') String status,
    @JsonKey(name: 'payment_url') String? paymentUrl,
    @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)
    DateTime? paymentExpiresAt,
    @Default(<OrderLineItem>[]) List<OrderLineItem> items,
  }) = _ActiveOrder;

  factory ActiveOrder.fromJson(Map<String, Object?> json) =>
      _$ActiveOrderFromJson(json);
}

extension ActiveOrderX on ActiveOrder {
  String get resolvedEventName {
    if (eventName != null && eventName!.trim().isNotEmpty) return eventName!;
    if (eventNameAlt != null && eventNameAlt!.trim().isNotEmpty) {
      return eventNameAlt!;
    }
    return '';
  }

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isPaid => status.toLowerCase() == 'paid';
  bool get isExpired => status.toLowerCase() == 'expired';
  bool get isRefunded => status.toLowerCase() == 'refunded';

  /// True for any terminal status where polling should stop.
  bool get isTerminal => isPaid || isExpired || isRefunded;

  /// True when `payment_url` is an absolute URL (Xendit hosted checkout).
  bool get hasAbsolutePaymentUrl {
    final url = paymentUrl;
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }
}

/// Kuitansi dari `GET /payments/receipt/{order_code}` atau
/// `GET /orders/{order_code}/receipt` — sah lunas berisi rincian tiket,
/// diskon voucher, biaya layanan, metode pembayaran.
@freezed
abstract class OrderReceipt with _$OrderReceipt {
  const factory OrderReceipt({
    @JsonKey(name: 'order_code') @Default('') String orderCode,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'total_amount', fromJson: intFromJson) @Default(0)
    int totalAmount,
    @JsonKey(name: 'diskon_amount', fromJson: intFromJson) @Default(0)
    int discountAmount,
    @JsonKey(name: 'platform_fee', fromJson: intFromJson) @Default(0)
    int platformFee,
    @JsonKey(name: 'final_amount', fromJson: intFromJson) @Default(0)
    int finalAmount,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    @JsonKey(name: 'payment_channel') String? paymentChannel,
    @JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt,
    @JsonKey(name: 'event_name') String? eventName,
    @JsonKey(name: 'nama_event') String? eventNameAlt,
    @Default(<OrderLineItem>[]) List<OrderLineItem> items,
  }) = _OrderReceipt;

  factory OrderReceipt.fromJson(Map<String, Object?> json) =>
      _$OrderReceiptFromJson(json);
}

extension OrderReceiptX on OrderReceipt {
  String get resolvedEventName {
    if (eventName != null && eventName!.trim().isNotEmpty) return eventName!;
    if (eventNameAlt != null && eventNameAlt!.trim().isNotEmpty) {
      return eventNameAlt!;
    }
    return '';
  }
}

/// Respons `POST /payments/mock-pay/{order_code}` — minimal berisi status
/// baru. Backend menerbitkan tiket dan memindah `hold` → `terjual` secara
/// atomik (deskripsi endpoint).
@freezed
abstract class MockPayResult with _$MockPayResult {
  const factory MockPayResult({
    @JsonKey(name: 'order_code') @Default('') String orderCode,
    @Default('') String status,
    @JsonKey(name: 'final_amount', fromJson: intFromJson) @Default(0)
    int finalAmount,
  }) = _MockPayResult;

  factory MockPayResult.fromJson(Map<String, Object?> json) =>
      _$MockPayResultFromJson(json);
}
