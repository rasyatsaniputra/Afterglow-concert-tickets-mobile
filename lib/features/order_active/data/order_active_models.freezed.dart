// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_active_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderLineItem {

@JsonKey(name: 'categoryId', fromJson: idFromJson) String? get categoryId;@JsonKey(name: 'category_id', fromJson: idFromJson) String? get categoryIdAlt;@JsonKey(fromJson: intFromJson) int get qty;@JsonKey(name: 'harga', fromJson: intFromJson) int get price;@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int get priceAlt;@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int get itemSubtotal;@JsonKey(name: 'subtotal', fromJson: intFromJson) int get itemSubtotalAlt;@JsonKey(name: 'namaKategori') String get categoryName;@JsonKey(name: 'nama_kategori') String get categoryNameAlt;
/// Create a copy of OrderLineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineItemCopyWith<OrderLineItem> get copyWith => _$OrderLineItemCopyWithImpl<OrderLineItem>(this as OrderLineItem, _$identity);

  /// Serializes this OrderLineItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderLineItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLineItem&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.categoryIdAlt, _this.categoryIdAlt) || other.categoryIdAlt == _this.categoryIdAlt)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.priceAlt, _this.priceAlt) || other.priceAlt == _this.priceAlt)&&(identical(other.itemSubtotal, _this.itemSubtotal) || other.itemSubtotal == _this.itemSubtotal)&&(identical(other.itemSubtotalAlt, _this.itemSubtotalAlt) || other.itemSubtotalAlt == _this.itemSubtotalAlt)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryNameAlt, _this.categoryNameAlt) || other.categoryNameAlt == _this.categoryNameAlt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderLineItem;
  return Object.hash(runtimeType,_this.categoryId,_this.categoryIdAlt,_this.qty,_this.price,_this.priceAlt,_this.itemSubtotal,_this.itemSubtotalAlt,_this.categoryName,_this.categoryNameAlt);
}

@override
String toString() {
  final _this = this as OrderLineItem;
  return 'OrderLineItem(categoryId: ${_this.categoryId}, categoryIdAlt: ${_this.categoryIdAlt}, qty: ${_this.qty}, price: ${_this.price}, priceAlt: ${_this.priceAlt}, itemSubtotal: ${_this.itemSubtotal}, itemSubtotalAlt: ${_this.itemSubtotalAlt}, categoryName: ${_this.categoryName}, categoryNameAlt: ${_this.categoryNameAlt})';
}


}

/// @nodoc
abstract mixin class $OrderLineItemCopyWith<$Res>  {
  factory $OrderLineItemCopyWith(OrderLineItem value, $Res Function(OrderLineItem) _then) = _$OrderLineItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'categoryId', fromJson: idFromJson) String? categoryId,@JsonKey(name: 'category_id', fromJson: idFromJson) String? categoryIdAlt,@JsonKey(fromJson: intFromJson) int qty,@JsonKey(name: 'harga', fromJson: intFromJson) int price,@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int priceAlt,@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int itemSubtotal,@JsonKey(name: 'subtotal', fromJson: intFromJson) int itemSubtotalAlt,@JsonKey(name: 'namaKategori') String categoryName,@JsonKey(name: 'nama_kategori') String categoryNameAlt
});




}
/// @nodoc
class _$OrderLineItemCopyWithImpl<$Res>
    implements $OrderLineItemCopyWith<$Res> {
  _$OrderLineItemCopyWithImpl(this._self, this._then);

  final OrderLineItem _self;
  final $Res Function(OrderLineItem) _then;

/// Create a copy of OrderLineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = freezed,Object? categoryIdAlt = freezed,Object? qty = null,Object? price = null,Object? priceAlt = null,Object? itemSubtotal = null,Object? itemSubtotalAlt = null,Object? categoryName = null,Object? categoryNameAlt = null,}) {
  return _then(OrderLineItem(
categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryIdAlt: freezed == categoryIdAlt ? _self.categoryIdAlt : categoryIdAlt // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,priceAlt: null == priceAlt ? _self.priceAlt : priceAlt // ignore: cast_nullable_to_non_nullable
as int,itemSubtotal: null == itemSubtotal ? _self.itemSubtotal : itemSubtotal // ignore: cast_nullable_to_non_nullable
as int,itemSubtotalAlt: null == itemSubtotalAlt ? _self.itemSubtotalAlt : itemSubtotalAlt // ignore: cast_nullable_to_non_nullable
as int,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryNameAlt: null == categoryNameAlt ? _self.categoryNameAlt : categoryNameAlt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderLineItem].
extension OrderLineItemPatterns on OrderLineItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLineItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLineItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLineItem value)  $default,){
final _that = this;
switch (_that) {
case _OrderLineItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLineItem value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLineItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'categoryId', fromJson: idFromJson)  String? categoryId, @JsonKey(name: 'category_id', fromJson: idFromJson)  String? categoryIdAlt, @JsonKey(fromJson: intFromJson)  int qty, @JsonKey(name: 'harga', fromJson: intFromJson)  int price, @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson)  int priceAlt, @JsonKey(name: 'itemSubtotal', fromJson: intFromJson)  int itemSubtotal, @JsonKey(name: 'subtotal', fromJson: intFromJson)  int itemSubtotalAlt, @JsonKey(name: 'namaKategori')  String categoryName, @JsonKey(name: 'nama_kategori')  String categoryNameAlt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLineItem() when $default != null:
return $default(_that.categoryId,_that.categoryIdAlt,_that.qty,_that.price,_that.priceAlt,_that.itemSubtotal,_that.itemSubtotalAlt,_that.categoryName,_that.categoryNameAlt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'categoryId', fromJson: idFromJson)  String? categoryId, @JsonKey(name: 'category_id', fromJson: idFromJson)  String? categoryIdAlt, @JsonKey(fromJson: intFromJson)  int qty, @JsonKey(name: 'harga', fromJson: intFromJson)  int price, @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson)  int priceAlt, @JsonKey(name: 'itemSubtotal', fromJson: intFromJson)  int itemSubtotal, @JsonKey(name: 'subtotal', fromJson: intFromJson)  int itemSubtotalAlt, @JsonKey(name: 'namaKategori')  String categoryName, @JsonKey(name: 'nama_kategori')  String categoryNameAlt)  $default,) {final _that = this;
switch (_that) {
case _OrderLineItem():
return $default(_that.categoryId,_that.categoryIdAlt,_that.qty,_that.price,_that.priceAlt,_that.itemSubtotal,_that.itemSubtotalAlt,_that.categoryName,_that.categoryNameAlt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'categoryId', fromJson: idFromJson)  String? categoryId, @JsonKey(name: 'category_id', fromJson: idFromJson)  String? categoryIdAlt, @JsonKey(fromJson: intFromJson)  int qty, @JsonKey(name: 'harga', fromJson: intFromJson)  int price, @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson)  int priceAlt, @JsonKey(name: 'itemSubtotal', fromJson: intFromJson)  int itemSubtotal, @JsonKey(name: 'subtotal', fromJson: intFromJson)  int itemSubtotalAlt, @JsonKey(name: 'namaKategori')  String categoryName, @JsonKey(name: 'nama_kategori')  String categoryNameAlt)?  $default,) {final _that = this;
switch (_that) {
case _OrderLineItem() when $default != null:
return $default(_that.categoryId,_that.categoryIdAlt,_that.qty,_that.price,_that.priceAlt,_that.itemSubtotal,_that.itemSubtotalAlt,_that.categoryName,_that.categoryNameAlt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderLineItem implements OrderLineItem {
  const _OrderLineItem({@JsonKey(name: 'categoryId', fromJson: idFromJson) this.categoryId, @JsonKey(name: 'category_id', fromJson: idFromJson) this.categoryIdAlt, @JsonKey(fromJson: intFromJson) this.qty = 0, @JsonKey(name: 'harga', fromJson: intFromJson) this.price = 0, @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) this.priceAlt = 0, @JsonKey(name: 'itemSubtotal', fromJson: intFromJson) this.itemSubtotal = 0, @JsonKey(name: 'subtotal', fromJson: intFromJson) this.itemSubtotalAlt = 0, @JsonKey(name: 'namaKategori') this.categoryName = '', @JsonKey(name: 'nama_kategori') this.categoryNameAlt = ''});
  factory _OrderLineItem.fromJson(Map<String, dynamic> json) => _$OrderLineItemFromJson(json);

@override@JsonKey(name: 'categoryId', fromJson: idFromJson) final  String? categoryId;
@override@JsonKey(name: 'category_id', fromJson: idFromJson) final  String? categoryIdAlt;
@override@JsonKey(fromJson: intFromJson) final  int qty;
@override@JsonKey(name: 'harga', fromJson: intFromJson) final  int price;
@override@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) final  int priceAlt;
@override@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) final  int itemSubtotal;
@override@JsonKey(name: 'subtotal', fromJson: intFromJson) final  int itemSubtotalAlt;
@override@JsonKey(name: 'namaKategori') final  String categoryName;
@override@JsonKey(name: 'nama_kategori') final  String categoryNameAlt;

/// Create a copy of OrderLineItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineItemCopyWith<_OrderLineItem> get copyWith => __$OrderLineItemCopyWithImpl<_OrderLineItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderLineItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLineItem&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryIdAlt, categoryIdAlt) || other.categoryIdAlt == categoryIdAlt)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.price, price) || other.price == price)&&(identical(other.priceAlt, priceAlt) || other.priceAlt == priceAlt)&&(identical(other.itemSubtotal, itemSubtotal) || other.itemSubtotal == itemSubtotal)&&(identical(other.itemSubtotalAlt, itemSubtotalAlt) || other.itemSubtotalAlt == itemSubtotalAlt)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryNameAlt, categoryNameAlt) || other.categoryNameAlt == categoryNameAlt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,categoryIdAlt,qty,price,priceAlt,itemSubtotal,itemSubtotalAlt,categoryName,categoryNameAlt);
}

@override
String toString() {
    return 'OrderLineItem(categoryId: $categoryId, categoryIdAlt: $categoryIdAlt, qty: $qty, price: $price, priceAlt: $priceAlt, itemSubtotal: $itemSubtotal, itemSubtotalAlt: $itemSubtotalAlt, categoryName: $categoryName, categoryNameAlt: $categoryNameAlt)';
}


}

/// @nodoc
abstract mixin class _$OrderLineItemCopyWith<$Res> implements $OrderLineItemCopyWith<$Res> {
  factory _$OrderLineItemCopyWith(_OrderLineItem value, $Res Function(_OrderLineItem) _then) = __$OrderLineItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'categoryId', fromJson: idFromJson) String? categoryId,@JsonKey(name: 'category_id', fromJson: idFromJson) String? categoryIdAlt,@JsonKey(fromJson: intFromJson) int qty,@JsonKey(name: 'harga', fromJson: intFromJson) int price,@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int priceAlt,@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int itemSubtotal,@JsonKey(name: 'subtotal', fromJson: intFromJson) int itemSubtotalAlt,@JsonKey(name: 'namaKategori') String categoryName,@JsonKey(name: 'nama_kategori') String categoryNameAlt
});




}
/// @nodoc
class __$OrderLineItemCopyWithImpl<$Res>
    implements _$OrderLineItemCopyWith<$Res> {
  __$OrderLineItemCopyWithImpl(this._self, this._then);

  final _OrderLineItem _self;
  final $Res Function(_OrderLineItem) _then;

/// Create a copy of OrderLineItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,Object? categoryIdAlt = freezed,Object? qty = null,Object? price = null,Object? priceAlt = null,Object? itemSubtotal = null,Object? itemSubtotalAlt = null,Object? categoryName = null,Object? categoryNameAlt = null,}) {
  return _then(_OrderLineItem(
categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryIdAlt: freezed == categoryIdAlt ? _self.categoryIdAlt : categoryIdAlt // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,priceAlt: null == priceAlt ? _self.priceAlt : priceAlt // ignore: cast_nullable_to_non_nullable
as int,itemSubtotal: null == itemSubtotal ? _self.itemSubtotal : itemSubtotal // ignore: cast_nullable_to_non_nullable
as int,itemSubtotalAlt: null == itemSubtotalAlt ? _self.itemSubtotalAlt : itemSubtotalAlt // ignore: cast_nullable_to_non_nullable
as int,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryNameAlt: null == categoryNameAlt ? _self.categoryNameAlt : categoryNameAlt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ActiveOrder {

@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'event_id', fromJson: idFromJson) String? get eventId;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt;@JsonKey(name: 'total_amount', fromJson: intFromJson) int get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount; String get status;@JsonKey(name: 'payment_url') String? get paymentUrl;@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? get paymentExpiresAt; List<OrderLineItem> get items;
/// Create a copy of ActiveOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveOrderCopyWith<ActiveOrder> get copyWith => _$ActiveOrderCopyWithImpl<ActiveOrder>(this as ActiveOrder, _$identity);

  /// Serializes this ActiveOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActiveOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveOrder&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentUrl, _this.paymentUrl) || other.paymentUrl == _this.paymentUrl)&&(identical(other.paymentExpiresAt, _this.paymentExpiresAt) || other.paymentExpiresAt == _this.paymentExpiresAt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActiveOrder;
  return Object.hash(runtimeType,_this.orderCode,_this.eventId,_this.eventName,_this.eventNameAlt,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.status,_this.paymentUrl,_this.paymentExpiresAt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as ActiveOrder;
  return 'ActiveOrder(orderCode: ${_this.orderCode}, eventId: ${_this.eventId}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, status: ${_this.status}, paymentUrl: ${_this.paymentUrl}, paymentExpiresAt: ${_this.paymentExpiresAt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $ActiveOrderCopyWith<$Res>  {
  factory $ActiveOrderCopyWith(ActiveOrder value, $Res Function(ActiveOrder) _then) = _$ActiveOrderCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_url') String? paymentUrl,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt, List<OrderLineItem> items
});




}
/// @nodoc
class _$ActiveOrderCopyWithImpl<$Res>
    implements $ActiveOrderCopyWith<$Res> {
  _$ActiveOrderCopyWithImpl(this._self, this._then);

  final ActiveOrder _self;
  final $Res Function(ActiveOrder) _then;

/// Create a copy of ActiveOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentUrl = freezed,Object? paymentExpiresAt = freezed,Object? items = null,}) {
  return _then(ActiveOrder(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentUrl: freezed == paymentUrl ? _self.paymentUrl : paymentUrl // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [ActiveOrder].
extension ActiveOrderPatterns on ActiveOrder {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActiveOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActiveOrder() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActiveOrder value)  $default,){
final _that = this;
switch (_that) {
case _ActiveOrder():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActiveOrder value)?  $default,){
final _that = this;
switch (_that) {
case _ActiveOrder() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt,  List<OrderLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActiveOrder() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt,  List<OrderLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _ActiveOrder():
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt,  List<OrderLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _ActiveOrder() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActiveOrder implements ActiveOrder {
  const _ActiveOrder({@JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'event_id', fromJson: idFromJson) this.eventId, @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson) this.totalAmount = 0, @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0, this.status = '', @JsonKey(name: 'payment_url') this.paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) this.paymentExpiresAt,  List<OrderLineItem> items = const <OrderLineItem>[]}): _items = items;
  factory _ActiveOrder.fromJson(Map<String, dynamic> json) => _$ActiveOrderFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey(name: 'event_id', fromJson: idFromJson) final  String? eventId;
@override@JsonKey(name: 'event_name') final  String? eventName;
@override@JsonKey(name: 'nama_event') final  String? eventNameAlt;
@override@JsonKey(name: 'total_amount', fromJson: intFromJson) final  int totalAmount;
@override@JsonKey(name: 'diskon_amount', fromJson: intFromJson) final  int discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intFromJson) final  int platformFee;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'payment_url') final  String? paymentUrl;
@override@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) final  DateTime? paymentExpiresAt;
 final  List<OrderLineItem> _items;
@override@JsonKey() List<OrderLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ActiveOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActiveOrderCopyWith<_ActiveOrder> get copyWith => __$ActiveOrderCopyWithImpl<_ActiveOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActiveOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActiveOrder&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentUrl, paymentUrl) || other.paymentUrl == paymentUrl)&&(identical(other.paymentExpiresAt, paymentExpiresAt) || other.paymentExpiresAt == paymentExpiresAt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,eventId,eventName,eventNameAlt,totalAmount,discountAmount,platformFee,finalAmount,status,paymentUrl,paymentExpiresAt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'ActiveOrder(orderCode: $orderCode, eventId: $eventId, eventName: $eventName, eventNameAlt: $eventNameAlt, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, status: $status, paymentUrl: $paymentUrl, paymentExpiresAt: $paymentExpiresAt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$ActiveOrderCopyWith<$Res> implements $ActiveOrderCopyWith<$Res> {
  factory _$ActiveOrderCopyWith(_ActiveOrder value, $Res Function(_ActiveOrder) _then) = __$ActiveOrderCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_url') String? paymentUrl,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt, List<OrderLineItem> items
});




}
/// @nodoc
class __$ActiveOrderCopyWithImpl<$Res>
    implements _$ActiveOrderCopyWith<$Res> {
  __$ActiveOrderCopyWithImpl(this._self, this._then);

  final _ActiveOrder _self;
  final $Res Function(_ActiveOrder) _then;

/// Create a copy of ActiveOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentUrl = freezed,Object? paymentExpiresAt = freezed,Object? items = null,}) {
  return _then(_ActiveOrder(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentUrl: freezed == paymentUrl ? _self.paymentUrl : paymentUrl // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineItem>,
  ));
}


}


/// @nodoc
mixin _$OrderReceipt {

@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'status') String get status;@JsonKey(name: 'total_amount', fromJson: intFromJson) int get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount;@JsonKey(name: 'payment_method') String? get paymentMethod;@JsonKey(name: 'payment_channel') String? get paymentChannel;@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? get paidAt;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt; List<OrderLineItem> get items;
/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderReceiptCopyWith<OrderReceipt> get copyWith => _$OrderReceiptCopyWithImpl<OrderReceipt>(this as OrderReceipt, _$identity);

  /// Serializes this OrderReceipt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderReceipt&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.paymentChannel, _this.paymentChannel) || other.paymentChannel == _this.paymentChannel)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderReceipt;
  return Object.hash(runtimeType,_this.orderCode,_this.status,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.paymentMethod,_this.paymentChannel,_this.paidAt,_this.eventName,_this.eventNameAlt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as OrderReceipt;
  return 'OrderReceipt(orderCode: ${_this.orderCode}, status: ${_this.status}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, paymentMethod: ${_this.paymentMethod}, paymentChannel: ${_this.paymentChannel}, paidAt: ${_this.paidAt}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $OrderReceiptCopyWith<$Res>  {
  factory $OrderReceiptCopyWith(OrderReceipt value, $Res Function(OrderReceipt) _then) = _$OrderReceiptCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'status') String status,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt, List<OrderLineItem> items
});




}
/// @nodoc
class _$OrderReceiptCopyWithImpl<$Res>
    implements $OrderReceiptCopyWith<$Res> {
  _$OrderReceiptCopyWithImpl(this._self, this._then);

  final OrderReceipt _self;
  final $Res Function(OrderReceipt) _then;

/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? status = null,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? items = null,}) {
  return _then(OrderReceipt(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentChannel: freezed == paymentChannel ? _self.paymentChannel : paymentChannel // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderReceipt].
extension OrderReceiptPatterns on OrderReceipt {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderReceipt value)  $default,){
final _that = this;
switch (_that) {
case _OrderReceipt():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<OrderLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
return $default(_that.orderCode,_that.status,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.eventName,_that.eventNameAlt,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<OrderLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _OrderReceipt():
return $default(_that.orderCode,_that.status,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.eventName,_that.eventNameAlt,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<OrderLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
return $default(_that.orderCode,_that.status,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.eventName,_that.eventNameAlt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderReceipt implements OrderReceipt {
  const _OrderReceipt({@JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'status') this.status = '', @JsonKey(name: 'total_amount', fromJson: intFromJson) this.totalAmount = 0, @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0, @JsonKey(name: 'payment_method') this.paymentMethod, @JsonKey(name: 'payment_channel') this.paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson) this.paidAt, @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt,  List<OrderLineItem> items = const <OrderLineItem>[]}): _items = items;
  factory _OrderReceipt.fromJson(Map<String, dynamic> json) => _$OrderReceiptFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey(name: 'status') final  String status;
@override@JsonKey(name: 'total_amount', fromJson: intFromJson) final  int totalAmount;
@override@JsonKey(name: 'diskon_amount', fromJson: intFromJson) final  int discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intFromJson) final  int platformFee;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;
@override@JsonKey(name: 'payment_method') final  String? paymentMethod;
@override@JsonKey(name: 'payment_channel') final  String? paymentChannel;
@override@JsonKey(name: 'paid_at', fromJson: dateFromJson) final  DateTime? paidAt;
@override@JsonKey(name: 'event_name') final  String? eventName;
@override@JsonKey(name: 'nama_event') final  String? eventNameAlt;
 final  List<OrderLineItem> _items;
@override@JsonKey() List<OrderLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderReceiptCopyWith<_OrderReceipt> get copyWith => __$OrderReceiptCopyWithImpl<_OrderReceipt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderReceiptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderReceipt&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentChannel, paymentChannel) || other.paymentChannel == paymentChannel)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,status,totalAmount,discountAmount,platformFee,finalAmount,paymentMethod,paymentChannel,paidAt,eventName,eventNameAlt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'OrderReceipt(orderCode: $orderCode, status: $status, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, paymentMethod: $paymentMethod, paymentChannel: $paymentChannel, paidAt: $paidAt, eventName: $eventName, eventNameAlt: $eventNameAlt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$OrderReceiptCopyWith<$Res> implements $OrderReceiptCopyWith<$Res> {
  factory _$OrderReceiptCopyWith(_OrderReceipt value, $Res Function(_OrderReceipt) _then) = __$OrderReceiptCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'status') String status,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt, List<OrderLineItem> items
});




}
/// @nodoc
class __$OrderReceiptCopyWithImpl<$Res>
    implements _$OrderReceiptCopyWith<$Res> {
  __$OrderReceiptCopyWithImpl(this._self, this._then);

  final _OrderReceipt _self;
  final $Res Function(_OrderReceipt) _then;

/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? status = null,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? items = null,}) {
  return _then(_OrderReceipt(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentChannel: freezed == paymentChannel ? _self.paymentChannel : paymentChannel // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineItem>,
  ));
}


}


/// @nodoc
mixin _$MockPayResult {

@JsonKey(name: 'order_code') String get orderCode; String get status;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount;
/// Create a copy of MockPayResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MockPayResultCopyWith<MockPayResult> get copyWith => _$MockPayResultCopyWithImpl<MockPayResult>(this as MockPayResult, _$identity);

  /// Serializes this MockPayResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MockPayResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MockPayResult&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MockPayResult;
  return Object.hash(runtimeType,_this.orderCode,_this.status,_this.finalAmount);
}

@override
String toString() {
  final _this = this as MockPayResult;
  return 'MockPayResult(orderCode: ${_this.orderCode}, status: ${_this.status}, finalAmount: ${_this.finalAmount})';
}


}

/// @nodoc
abstract mixin class $MockPayResultCopyWith<$Res>  {
  factory $MockPayResultCopyWith(MockPayResult value, $Res Function(MockPayResult) _then) = _$MockPayResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode, String status,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount
});




}
/// @nodoc
class _$MockPayResultCopyWithImpl<$Res>
    implements $MockPayResultCopyWith<$Res> {
  _$MockPayResultCopyWithImpl(this._self, this._then);

  final MockPayResult _self;
  final $Res Function(MockPayResult) _then;

/// Create a copy of MockPayResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? status = null,Object? finalAmount = null,}) {
  return _then(MockPayResult(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MockPayResult].
extension MockPayResultPatterns on MockPayResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MockPayResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MockPayResult() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MockPayResult value)  $default,){
final _that = this;
switch (_that) {
case _MockPayResult():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MockPayResult value)?  $default,){
final _that = this;
switch (_that) {
case _MockPayResult() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode,  String status, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MockPayResult() when $default != null:
return $default(_that.orderCode,_that.status,_that.finalAmount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode,  String status, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)  $default,) {final _that = this;
switch (_that) {
case _MockPayResult():
return $default(_that.orderCode,_that.status,_that.finalAmount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode,  String status, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)?  $default,) {final _that = this;
switch (_that) {
case _MockPayResult() when $default != null:
return $default(_that.orderCode,_that.status,_that.finalAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MockPayResult implements MockPayResult {
  const _MockPayResult({@JsonKey(name: 'order_code') this.orderCode = '', this.status = '', @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0});
  factory _MockPayResult.fromJson(Map<String, dynamic> json) => _$MockPayResultFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;

/// Create a copy of MockPayResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MockPayResultCopyWith<_MockPayResult> get copyWith => __$MockPayResultCopyWithImpl<_MockPayResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MockPayResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MockPayResult&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,status,finalAmount);
}

@override
String toString() {
    return 'MockPayResult(orderCode: $orderCode, status: $status, finalAmount: $finalAmount)';
}


}

/// @nodoc
abstract mixin class _$MockPayResultCopyWith<$Res> implements $MockPayResultCopyWith<$Res> {
  factory _$MockPayResultCopyWith(_MockPayResult value, $Res Function(_MockPayResult) _then) = __$MockPayResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode, String status,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount
});




}
/// @nodoc
class __$MockPayResultCopyWithImpl<$Res>
    implements _$MockPayResultCopyWith<$Res> {
  __$MockPayResultCopyWithImpl(this._self, this._then);

  final _MockPayResult _self;
  final $Res Function(_MockPayResult) _then;

/// Create a copy of MockPayResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? status = null,Object? finalAmount = null,}) {
  return _then(_MockPayResult(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
