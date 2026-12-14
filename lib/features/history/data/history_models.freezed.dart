// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryLineItem {

@JsonKey(name: 'categoryId', fromJson: idFromJson) String? get categoryId;@JsonKey(name: 'category_id', fromJson: idFromJson) String? get categoryIdAlt;@JsonKey(fromJson: intFromJson) int get qty;@JsonKey(name: 'harga', fromJson: intFromJson) int get price;@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int get priceAlt;@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int get itemSubtotal;@JsonKey(name: 'subtotal', fromJson: intFromJson) int get itemSubtotalAlt;@JsonKey(name: 'namaKategori') String get categoryName;@JsonKey(name: 'nama_kategori') String get categoryNameAlt;
/// Create a copy of HistoryLineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryLineItemCopyWith<HistoryLineItem> get copyWith => _$HistoryLineItemCopyWithImpl<HistoryLineItem>(this as HistoryLineItem, _$identity);

  /// Serializes this HistoryLineItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryLineItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryLineItem&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.categoryIdAlt, _this.categoryIdAlt) || other.categoryIdAlt == _this.categoryIdAlt)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.priceAlt, _this.priceAlt) || other.priceAlt == _this.priceAlt)&&(identical(other.itemSubtotal, _this.itemSubtotal) || other.itemSubtotal == _this.itemSubtotal)&&(identical(other.itemSubtotalAlt, _this.itemSubtotalAlt) || other.itemSubtotalAlt == _this.itemSubtotalAlt)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryNameAlt, _this.categoryNameAlt) || other.categoryNameAlt == _this.categoryNameAlt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryLineItem;
  return Object.hash(runtimeType,_this.categoryId,_this.categoryIdAlt,_this.qty,_this.price,_this.priceAlt,_this.itemSubtotal,_this.itemSubtotalAlt,_this.categoryName,_this.categoryNameAlt);
}

@override
String toString() {
  final _this = this as HistoryLineItem;
  return 'HistoryLineItem(categoryId: ${_this.categoryId}, categoryIdAlt: ${_this.categoryIdAlt}, qty: ${_this.qty}, price: ${_this.price}, priceAlt: ${_this.priceAlt}, itemSubtotal: ${_this.itemSubtotal}, itemSubtotalAlt: ${_this.itemSubtotalAlt}, categoryName: ${_this.categoryName}, categoryNameAlt: ${_this.categoryNameAlt})';
}


}

/// @nodoc
abstract mixin class $HistoryLineItemCopyWith<$Res>  {
  factory $HistoryLineItemCopyWith(HistoryLineItem value, $Res Function(HistoryLineItem) _then) = _$HistoryLineItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'categoryId', fromJson: idFromJson) String? categoryId,@JsonKey(name: 'category_id', fromJson: idFromJson) String? categoryIdAlt,@JsonKey(fromJson: intFromJson) int qty,@JsonKey(name: 'harga', fromJson: intFromJson) int price,@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int priceAlt,@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int itemSubtotal,@JsonKey(name: 'subtotal', fromJson: intFromJson) int itemSubtotalAlt,@JsonKey(name: 'namaKategori') String categoryName,@JsonKey(name: 'nama_kategori') String categoryNameAlt
});




}
/// @nodoc
class _$HistoryLineItemCopyWithImpl<$Res>
    implements $HistoryLineItemCopyWith<$Res> {
  _$HistoryLineItemCopyWithImpl(this._self, this._then);

  final HistoryLineItem _self;
  final $Res Function(HistoryLineItem) _then;

/// Create a copy of HistoryLineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = freezed,Object? categoryIdAlt = freezed,Object? qty = null,Object? price = null,Object? priceAlt = null,Object? itemSubtotal = null,Object? itemSubtotalAlt = null,Object? categoryName = null,Object? categoryNameAlt = null,}) {
  return _then(HistoryLineItem(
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


/// Adds pattern-matching-related methods to [HistoryLineItem].
extension HistoryLineItemPatterns on HistoryLineItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryLineItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryLineItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryLineItem value)  $default,){
final _that = this;
switch (_that) {
case _HistoryLineItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryLineItem value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryLineItem() when $default != null:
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
case _HistoryLineItem() when $default != null:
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
case _HistoryLineItem():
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
case _HistoryLineItem() when $default != null:
return $default(_that.categoryId,_that.categoryIdAlt,_that.qty,_that.price,_that.priceAlt,_that.itemSubtotal,_that.itemSubtotalAlt,_that.categoryName,_that.categoryNameAlt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryLineItem implements HistoryLineItem {
  const _HistoryLineItem({@JsonKey(name: 'categoryId', fromJson: idFromJson) this.categoryId, @JsonKey(name: 'category_id', fromJson: idFromJson) this.categoryIdAlt, @JsonKey(fromJson: intFromJson) this.qty = 0, @JsonKey(name: 'harga', fromJson: intFromJson) this.price = 0, @JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) this.priceAlt = 0, @JsonKey(name: 'itemSubtotal', fromJson: intFromJson) this.itemSubtotal = 0, @JsonKey(name: 'subtotal', fromJson: intFromJson) this.itemSubtotalAlt = 0, @JsonKey(name: 'namaKategori') this.categoryName = '', @JsonKey(name: 'nama_kategori') this.categoryNameAlt = ''});
  factory _HistoryLineItem.fromJson(Map<String, dynamic> json) => _$HistoryLineItemFromJson(json);

@override@JsonKey(name: 'categoryId', fromJson: idFromJson) final  String? categoryId;
@override@JsonKey(name: 'category_id', fromJson: idFromJson) final  String? categoryIdAlt;
@override@JsonKey(fromJson: intFromJson) final  int qty;
@override@JsonKey(name: 'harga', fromJson: intFromJson) final  int price;
@override@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) final  int priceAlt;
@override@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) final  int itemSubtotal;
@override@JsonKey(name: 'subtotal', fromJson: intFromJson) final  int itemSubtotalAlt;
@override@JsonKey(name: 'namaKategori') final  String categoryName;
@override@JsonKey(name: 'nama_kategori') final  String categoryNameAlt;

/// Create a copy of HistoryLineItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryLineItemCopyWith<_HistoryLineItem> get copyWith => __$HistoryLineItemCopyWithImpl<_HistoryLineItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryLineItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryLineItem&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryIdAlt, categoryIdAlt) || other.categoryIdAlt == categoryIdAlt)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.price, price) || other.price == price)&&(identical(other.priceAlt, priceAlt) || other.priceAlt == priceAlt)&&(identical(other.itemSubtotal, itemSubtotal) || other.itemSubtotal == itemSubtotal)&&(identical(other.itemSubtotalAlt, itemSubtotalAlt) || other.itemSubtotalAlt == itemSubtotalAlt)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryNameAlt, categoryNameAlt) || other.categoryNameAlt == categoryNameAlt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,categoryIdAlt,qty,price,priceAlt,itemSubtotal,itemSubtotalAlt,categoryName,categoryNameAlt);
}

@override
String toString() {
    return 'HistoryLineItem(categoryId: $categoryId, categoryIdAlt: $categoryIdAlt, qty: $qty, price: $price, priceAlt: $priceAlt, itemSubtotal: $itemSubtotal, itemSubtotalAlt: $itemSubtotalAlt, categoryName: $categoryName, categoryNameAlt: $categoryNameAlt)';
}


}

/// @nodoc
abstract mixin class _$HistoryLineItemCopyWith<$Res> implements $HistoryLineItemCopyWith<$Res> {
  factory _$HistoryLineItemCopyWith(_HistoryLineItem value, $Res Function(_HistoryLineItem) _then) = __$HistoryLineItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'categoryId', fromJson: idFromJson) String? categoryId,@JsonKey(name: 'category_id', fromJson: idFromJson) String? categoryIdAlt,@JsonKey(fromJson: intFromJson) int qty,@JsonKey(name: 'harga', fromJson: intFromJson) int price,@JsonKey(name: 'harga_per_tiket', fromJson: intFromJson) int priceAlt,@JsonKey(name: 'itemSubtotal', fromJson: intFromJson) int itemSubtotal,@JsonKey(name: 'subtotal', fromJson: intFromJson) int itemSubtotalAlt,@JsonKey(name: 'namaKategori') String categoryName,@JsonKey(name: 'nama_kategori') String categoryNameAlt
});




}
/// @nodoc
class __$HistoryLineItemCopyWithImpl<$Res>
    implements _$HistoryLineItemCopyWith<$Res> {
  __$HistoryLineItemCopyWithImpl(this._self, this._then);

  final _HistoryLineItem _self;
  final $Res Function(_HistoryLineItem) _then;

/// Create a copy of HistoryLineItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,Object? categoryIdAlt = freezed,Object? qty = null,Object? price = null,Object? priceAlt = null,Object? itemSubtotal = null,Object? itemSubtotalAlt = null,Object? categoryName = null,Object? categoryNameAlt = null,}) {
  return _then(_HistoryLineItem(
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
mixin _$HistoryOrderSummary {

@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'event_id', fromJson: idFromJson) String? get eventId;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt;@JsonKey(name: 'total_amount', fromJson: intFromJson) int get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount; String get status;@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? get paymentExpiresAt;@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? get createdAt; List<HistoryLineItem> get items;
/// Create a copy of HistoryOrderSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryOrderSummaryCopyWith<HistoryOrderSummary> get copyWith => _$HistoryOrderSummaryCopyWithImpl<HistoryOrderSummary>(this as HistoryOrderSummary, _$identity);

  /// Serializes this HistoryOrderSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryOrderSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryOrderSummary&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentExpiresAt, _this.paymentExpiresAt) || other.paymentExpiresAt == _this.paymentExpiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryOrderSummary;
  return Object.hash(runtimeType,_this.orderCode,_this.eventId,_this.eventName,_this.eventNameAlt,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.status,_this.paymentExpiresAt,_this.createdAt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as HistoryOrderSummary;
  return 'HistoryOrderSummary(orderCode: ${_this.orderCode}, eventId: ${_this.eventId}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, status: ${_this.status}, paymentExpiresAt: ${_this.paymentExpiresAt}, createdAt: ${_this.createdAt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $HistoryOrderSummaryCopyWith<$Res>  {
  factory $HistoryOrderSummaryCopyWith(HistoryOrderSummary value, $Res Function(HistoryOrderSummary) _then) = _$HistoryOrderSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt, List<HistoryLineItem> items
});




}
/// @nodoc
class _$HistoryOrderSummaryCopyWithImpl<$Res>
    implements $HistoryOrderSummaryCopyWith<$Res> {
  _$HistoryOrderSummaryCopyWithImpl(this._self, this._then);

  final HistoryOrderSummary _self;
  final $Res Function(HistoryOrderSummary) _then;

/// Create a copy of HistoryOrderSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentExpiresAt = freezed,Object? createdAt = freezed,Object? items = null,}) {
  return _then(HistoryOrderSummary(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<HistoryLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryOrderSummary].
extension HistoryOrderSummaryPatterns on HistoryOrderSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryOrderSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryOrderSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryOrderSummary value)  $default,){
final _that = this;
switch (_that) {
case _HistoryOrderSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryOrderSummary value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryOrderSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt,  List<HistoryLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryOrderSummary() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt,  List<HistoryLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _HistoryOrderSummary():
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt,  List<HistoryLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _HistoryOrderSummary() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryOrderSummary implements HistoryOrderSummary {
  const _HistoryOrderSummary({@JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'event_id', fromJson: idFromJson) this.eventId, @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson) this.totalAmount = 0, @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0, this.status = '', @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) this.paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson) this.createdAt,  List<HistoryLineItem> items = const <HistoryLineItem>[]}): _items = items;
  factory _HistoryOrderSummary.fromJson(Map<String, dynamic> json) => _$HistoryOrderSummaryFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey(name: 'event_id', fromJson: idFromJson) final  String? eventId;
@override@JsonKey(name: 'event_name') final  String? eventName;
@override@JsonKey(name: 'nama_event') final  String? eventNameAlt;
@override@JsonKey(name: 'total_amount', fromJson: intFromJson) final  int totalAmount;
@override@JsonKey(name: 'diskon_amount', fromJson: intFromJson) final  int discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intFromJson) final  int platformFee;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) final  DateTime? paymentExpiresAt;
@override@JsonKey(name: 'created_at', fromJson: dateFromJson) final  DateTime? createdAt;
 final  List<HistoryLineItem> _items;
@override@JsonKey() List<HistoryLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of HistoryOrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryOrderSummaryCopyWith<_HistoryOrderSummary> get copyWith => __$HistoryOrderSummaryCopyWithImpl<_HistoryOrderSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryOrderSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryOrderSummary&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentExpiresAt, paymentExpiresAt) || other.paymentExpiresAt == paymentExpiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,eventId,eventName,eventNameAlt,totalAmount,discountAmount,platformFee,finalAmount,status,paymentExpiresAt,createdAt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'HistoryOrderSummary(orderCode: $orderCode, eventId: $eventId, eventName: $eventName, eventNameAlt: $eventNameAlt, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, status: $status, paymentExpiresAt: $paymentExpiresAt, createdAt: $createdAt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$HistoryOrderSummaryCopyWith<$Res> implements $HistoryOrderSummaryCopyWith<$Res> {
  factory _$HistoryOrderSummaryCopyWith(_HistoryOrderSummary value, $Res Function(_HistoryOrderSummary) _then) = __$HistoryOrderSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt, List<HistoryLineItem> items
});




}
/// @nodoc
class __$HistoryOrderSummaryCopyWithImpl<$Res>
    implements _$HistoryOrderSummaryCopyWith<$Res> {
  __$HistoryOrderSummaryCopyWithImpl(this._self, this._then);

  final _HistoryOrderSummary _self;
  final $Res Function(_HistoryOrderSummary) _then;

/// Create a copy of HistoryOrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentExpiresAt = freezed,Object? createdAt = freezed,Object? items = null,}) {
  return _then(_HistoryOrderSummary(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<HistoryLineItem>,
  ));
}


}


/// @nodoc
mixin _$HistoryOrderDetail {

@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'event_id', fromJson: idFromJson) String? get eventId;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt;@JsonKey(name: 'total_amount', fromJson: intFromJson) int get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount; String get status;@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? get paymentExpiresAt;@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? get createdAt;@JsonKey(name: 'payment_method') String? get paymentMethod;@JsonKey(name: 'payment_channel') String? get paymentChannel;@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? get paidAt; List<HistoryLineItem> get items;
/// Create a copy of HistoryOrderDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryOrderDetailCopyWith<HistoryOrderDetail> get copyWith => _$HistoryOrderDetailCopyWithImpl<HistoryOrderDetail>(this as HistoryOrderDetail, _$identity);

  /// Serializes this HistoryOrderDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryOrderDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryOrderDetail&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentExpiresAt, _this.paymentExpiresAt) || other.paymentExpiresAt == _this.paymentExpiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.paymentChannel, _this.paymentChannel) || other.paymentChannel == _this.paymentChannel)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryOrderDetail;
  return Object.hash(runtimeType,_this.orderCode,_this.eventId,_this.eventName,_this.eventNameAlt,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.status,_this.paymentExpiresAt,_this.createdAt,_this.paymentMethod,_this.paymentChannel,_this.paidAt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as HistoryOrderDetail;
  return 'HistoryOrderDetail(orderCode: ${_this.orderCode}, eventId: ${_this.eventId}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, status: ${_this.status}, paymentExpiresAt: ${_this.paymentExpiresAt}, createdAt: ${_this.createdAt}, paymentMethod: ${_this.paymentMethod}, paymentChannel: ${_this.paymentChannel}, paidAt: ${_this.paidAt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $HistoryOrderDetailCopyWith<$Res>  {
  factory $HistoryOrderDetailCopyWith(HistoryOrderDetail value, $Res Function(HistoryOrderDetail) _then) = _$HistoryOrderDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt, List<HistoryLineItem> items
});




}
/// @nodoc
class _$HistoryOrderDetailCopyWithImpl<$Res>
    implements $HistoryOrderDetailCopyWith<$Res> {
  _$HistoryOrderDetailCopyWithImpl(this._self, this._then);

  final HistoryOrderDetail _self;
  final $Res Function(HistoryOrderDetail) _then;

/// Create a copy of HistoryOrderDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentExpiresAt = freezed,Object? createdAt = freezed,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? items = null,}) {
  return _then(HistoryOrderDetail(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentChannel: freezed == paymentChannel ? _self.paymentChannel : paymentChannel // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<HistoryLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryOrderDetail].
extension HistoryOrderDetailPatterns on HistoryOrderDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryOrderDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryOrderDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryOrderDetail value)  $default,){
final _that = this;
switch (_that) {
case _HistoryOrderDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryOrderDetail value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryOrderDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt,  List<HistoryLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryOrderDetail() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt,  List<HistoryLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _HistoryOrderDetail():
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_id', fromJson: idFromJson)  String? eventId, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount,  String status, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt,  List<HistoryLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _HistoryOrderDetail() when $default != null:
return $default(_that.orderCode,_that.eventId,_that.eventName,_that.eventNameAlt,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentExpiresAt,_that.createdAt,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryOrderDetail implements HistoryOrderDetail {
  const _HistoryOrderDetail({@JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'event_id', fromJson: idFromJson) this.eventId, @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt, @JsonKey(name: 'total_amount', fromJson: intFromJson) this.totalAmount = 0, @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0, this.status = '', @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) this.paymentExpiresAt, @JsonKey(name: 'created_at', fromJson: dateFromJson) this.createdAt, @JsonKey(name: 'payment_method') this.paymentMethod, @JsonKey(name: 'payment_channel') this.paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson) this.paidAt,  List<HistoryLineItem> items = const <HistoryLineItem>[]}): _items = items;
  factory _HistoryOrderDetail.fromJson(Map<String, dynamic> json) => _$HistoryOrderDetailFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey(name: 'event_id', fromJson: idFromJson) final  String? eventId;
@override@JsonKey(name: 'event_name') final  String? eventName;
@override@JsonKey(name: 'nama_event') final  String? eventNameAlt;
@override@JsonKey(name: 'total_amount', fromJson: intFromJson) final  int totalAmount;
@override@JsonKey(name: 'diskon_amount', fromJson: intFromJson) final  int discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intFromJson) final  int platformFee;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) final  DateTime? paymentExpiresAt;
@override@JsonKey(name: 'created_at', fromJson: dateFromJson) final  DateTime? createdAt;
@override@JsonKey(name: 'payment_method') final  String? paymentMethod;
@override@JsonKey(name: 'payment_channel') final  String? paymentChannel;
@override@JsonKey(name: 'paid_at', fromJson: dateFromJson) final  DateTime? paidAt;
 final  List<HistoryLineItem> _items;
@override@JsonKey() List<HistoryLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of HistoryOrderDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryOrderDetailCopyWith<_HistoryOrderDetail> get copyWith => __$HistoryOrderDetailCopyWithImpl<_HistoryOrderDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryOrderDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryOrderDetail&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentExpiresAt, paymentExpiresAt) || other.paymentExpiresAt == paymentExpiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentChannel, paymentChannel) || other.paymentChannel == paymentChannel)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,eventId,eventName,eventNameAlt,totalAmount,discountAmount,platformFee,finalAmount,status,paymentExpiresAt,createdAt,paymentMethod,paymentChannel,paidAt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'HistoryOrderDetail(orderCode: $orderCode, eventId: $eventId, eventName: $eventName, eventNameAlt: $eventNameAlt, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, status: $status, paymentExpiresAt: $paymentExpiresAt, createdAt: $createdAt, paymentMethod: $paymentMethod, paymentChannel: $paymentChannel, paidAt: $paidAt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$HistoryOrderDetailCopyWith<$Res> implements $HistoryOrderDetailCopyWith<$Res> {
  factory _$HistoryOrderDetailCopyWith(_HistoryOrderDetail value, $Res Function(_HistoryOrderDetail) _then) = __$HistoryOrderDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_id', fromJson: idFromJson) String? eventId,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount, String status,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt, List<HistoryLineItem> items
});




}
/// @nodoc
class __$HistoryOrderDetailCopyWithImpl<$Res>
    implements _$HistoryOrderDetailCopyWith<$Res> {
  __$HistoryOrderDetailCopyWithImpl(this._self, this._then);

  final _HistoryOrderDetail _self;
  final $Res Function(_HistoryOrderDetail) _then;

/// Create a copy of HistoryOrderDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? eventId = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? status = null,Object? paymentExpiresAt = freezed,Object? createdAt = freezed,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? items = null,}) {
  return _then(_HistoryOrderDetail(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,paymentChannel: freezed == paymentChannel ? _self.paymentChannel : paymentChannel // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<HistoryLineItem>,
  ));
}


}


/// @nodoc
mixin _$HistoryReceipt {

@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'status') String get status;@JsonKey(name: 'total_amount', fromJson: intFromJson) int get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount;@JsonKey(name: 'payment_method') String? get paymentMethod;@JsonKey(name: 'payment_channel') String? get paymentChannel;@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? get paidAt;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt; List<HistoryLineItem> get items;
/// Create a copy of HistoryReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryReceiptCopyWith<HistoryReceipt> get copyWith => _$HistoryReceiptCopyWithImpl<HistoryReceipt>(this as HistoryReceipt, _$identity);

  /// Serializes this HistoryReceipt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryReceipt&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.paymentChannel, _this.paymentChannel) || other.paymentChannel == _this.paymentChannel)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryReceipt;
  return Object.hash(runtimeType,_this.orderCode,_this.status,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.paymentMethod,_this.paymentChannel,_this.paidAt,_this.eventName,_this.eventNameAlt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as HistoryReceipt;
  return 'HistoryReceipt(orderCode: ${_this.orderCode}, status: ${_this.status}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, paymentMethod: ${_this.paymentMethod}, paymentChannel: ${_this.paymentChannel}, paidAt: ${_this.paidAt}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $HistoryReceiptCopyWith<$Res>  {
  factory $HistoryReceiptCopyWith(HistoryReceipt value, $Res Function(HistoryReceipt) _then) = _$HistoryReceiptCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'status') String status,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt, List<HistoryLineItem> items
});




}
/// @nodoc
class _$HistoryReceiptCopyWithImpl<$Res>
    implements $HistoryReceiptCopyWith<$Res> {
  _$HistoryReceiptCopyWithImpl(this._self, this._then);

  final HistoryReceipt _self;
  final $Res Function(HistoryReceipt) _then;

/// Create a copy of HistoryReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? status = null,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? items = null,}) {
  return _then(HistoryReceipt(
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
as List<HistoryLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryReceipt].
extension HistoryReceiptPatterns on HistoryReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryReceipt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryReceipt value)  $default,){
final _that = this;
switch (_that) {
case _HistoryReceipt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryReceipt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<HistoryLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryReceipt() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<HistoryLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _HistoryReceipt():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'status')  String status, @JsonKey(name: 'total_amount', fromJson: intFromJson)  int totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount, @JsonKey(name: 'payment_method')  String? paymentMethod, @JsonKey(name: 'payment_channel')  String? paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson)  DateTime? paidAt, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt,  List<HistoryLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _HistoryReceipt() when $default != null:
return $default(_that.orderCode,_that.status,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.paymentMethod,_that.paymentChannel,_that.paidAt,_that.eventName,_that.eventNameAlt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryReceipt implements HistoryReceipt {
  const _HistoryReceipt({@JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'status') this.status = '', @JsonKey(name: 'total_amount', fromJson: intFromJson) this.totalAmount = 0, @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0, @JsonKey(name: 'payment_method') this.paymentMethod, @JsonKey(name: 'payment_channel') this.paymentChannel, @JsonKey(name: 'paid_at', fromJson: dateFromJson) this.paidAt, @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt,  List<HistoryLineItem> items = const <HistoryLineItem>[]}): _items = items;
  factory _HistoryReceipt.fromJson(Map<String, dynamic> json) => _$HistoryReceiptFromJson(json);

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
 final  List<HistoryLineItem> _items;
@override@JsonKey() List<HistoryLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of HistoryReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryReceiptCopyWith<_HistoryReceipt> get copyWith => __$HistoryReceiptCopyWithImpl<_HistoryReceipt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryReceiptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryReceipt&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentChannel, paymentChannel) || other.paymentChannel == paymentChannel)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,status,totalAmount,discountAmount,platformFee,finalAmount,paymentMethod,paymentChannel,paidAt,eventName,eventNameAlt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'HistoryReceipt(orderCode: $orderCode, status: $status, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, paymentMethod: $paymentMethod, paymentChannel: $paymentChannel, paidAt: $paidAt, eventName: $eventName, eventNameAlt: $eventNameAlt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$HistoryReceiptCopyWith<$Res> implements $HistoryReceiptCopyWith<$Res> {
  factory _$HistoryReceiptCopyWith(_HistoryReceipt value, $Res Function(_HistoryReceipt) _then) = __$HistoryReceiptCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'status') String status,@JsonKey(name: 'total_amount', fromJson: intFromJson) int totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount,@JsonKey(name: 'payment_method') String? paymentMethod,@JsonKey(name: 'payment_channel') String? paymentChannel,@JsonKey(name: 'paid_at', fromJson: dateFromJson) DateTime? paidAt,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt, List<HistoryLineItem> items
});




}
/// @nodoc
class __$HistoryReceiptCopyWithImpl<$Res>
    implements _$HistoryReceiptCopyWith<$Res> {
  __$HistoryReceiptCopyWithImpl(this._self, this._then);

  final _HistoryReceipt _self;
  final $Res Function(_HistoryReceipt) _then;

/// Create a copy of HistoryReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? status = null,Object? totalAmount = null,Object? discountAmount = null,Object? platformFee = null,Object? finalAmount = null,Object? paymentMethod = freezed,Object? paymentChannel = freezed,Object? paidAt = freezed,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? items = null,}) {
  return _then(_HistoryReceipt(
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
as List<HistoryLineItem>,
  ));
}


}


/// @nodoc
mixin _$RefundItem {

@JsonKey(fromJson: idFromJson) String? get id;@JsonKey(name: 'order_code') String get orderCode;@JsonKey(name: 'event_name') String? get eventName;@JsonKey(name: 'nama_event') String? get eventNameAlt;@JsonKey(name: 'amount', fromJson: intFromJson) int get amount;@JsonKey(name: 'refund_amount', fromJson: intFromJson) int get refundAmountAlt; String get status;@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? get createdAt;@JsonKey(name: 'processed_at', fromJson: dateFromJson) DateTime? get processedAt;@JsonKey(name: 'completed_at', fromJson: dateFromJson) DateTime? get completedAt;
/// Create a copy of RefundItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundItemCopyWith<RefundItem> get copyWith => _$RefundItemCopyWithImpl<RefundItem>(this as RefundItem, _$identity);

  /// Serializes this RefundItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RefundItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefundItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.eventName, _this.eventName) || other.eventName == _this.eventName)&&(identical(other.eventNameAlt, _this.eventNameAlt) || other.eventNameAlt == _this.eventNameAlt)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.refundAmountAlt, _this.refundAmountAlt) || other.refundAmountAlt == _this.refundAmountAlt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.processedAt, _this.processedAt) || other.processedAt == _this.processedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RefundItem;
  return Object.hash(runtimeType,_this.id,_this.orderCode,_this.eventName,_this.eventNameAlt,_this.amount,_this.refundAmountAlt,_this.status,_this.createdAt,_this.processedAt,_this.completedAt);
}

@override
String toString() {
  final _this = this as RefundItem;
  return 'RefundItem(id: ${_this.id}, orderCode: ${_this.orderCode}, eventName: ${_this.eventName}, eventNameAlt: ${_this.eventNameAlt}, amount: ${_this.amount}, refundAmountAlt: ${_this.refundAmountAlt}, status: ${_this.status}, createdAt: ${_this.createdAt}, processedAt: ${_this.processedAt}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $RefundItemCopyWith<$Res>  {
  factory $RefundItemCopyWith(RefundItem value, $Res Function(RefundItem) _then) = _$RefundItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: idFromJson) String? id,@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'amount', fromJson: intFromJson) int amount,@JsonKey(name: 'refund_amount', fromJson: intFromJson) int refundAmountAlt, String status,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt,@JsonKey(name: 'processed_at', fromJson: dateFromJson) DateTime? processedAt,@JsonKey(name: 'completed_at', fromJson: dateFromJson) DateTime? completedAt
});




}
/// @nodoc
class _$RefundItemCopyWithImpl<$Res>
    implements $RefundItemCopyWith<$Res> {
  _$RefundItemCopyWithImpl(this._self, this._then);

  final RefundItem _self;
  final $Res Function(RefundItem) _then;

/// Create a copy of RefundItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? orderCode = null,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? amount = null,Object? refundAmountAlt = null,Object? status = null,Object? createdAt = freezed,Object? processedAt = freezed,Object? completedAt = freezed,}) {
  return _then(RefundItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,refundAmountAlt: null == refundAmountAlt ? _self.refundAmountAlt : refundAmountAlt // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,processedAt: freezed == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RefundItem].
extension RefundItemPatterns on RefundItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefundItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefundItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefundItem value)  $default,){
final _that = this;
switch (_that) {
case _RefundItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefundItem value)?  $default,){
final _that = this;
switch (_that) {
case _RefundItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: idFromJson)  String? id, @JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'amount', fromJson: intFromJson)  int amount, @JsonKey(name: 'refund_amount', fromJson: intFromJson)  int refundAmountAlt,  String status, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'processed_at', fromJson: dateFromJson)  DateTime? processedAt, @JsonKey(name: 'completed_at', fromJson: dateFromJson)  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefundItem() when $default != null:
return $default(_that.id,_that.orderCode,_that.eventName,_that.eventNameAlt,_that.amount,_that.refundAmountAlt,_that.status,_that.createdAt,_that.processedAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: idFromJson)  String? id, @JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'amount', fromJson: intFromJson)  int amount, @JsonKey(name: 'refund_amount', fromJson: intFromJson)  int refundAmountAlt,  String status, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'processed_at', fromJson: dateFromJson)  DateTime? processedAt, @JsonKey(name: 'completed_at', fromJson: dateFromJson)  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _RefundItem():
return $default(_that.id,_that.orderCode,_that.eventName,_that.eventNameAlt,_that.amount,_that.refundAmountAlt,_that.status,_that.createdAt,_that.processedAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: idFromJson)  String? id, @JsonKey(name: 'order_code')  String orderCode, @JsonKey(name: 'event_name')  String? eventName, @JsonKey(name: 'nama_event')  String? eventNameAlt, @JsonKey(name: 'amount', fromJson: intFromJson)  int amount, @JsonKey(name: 'refund_amount', fromJson: intFromJson)  int refundAmountAlt,  String status, @JsonKey(name: 'created_at', fromJson: dateFromJson)  DateTime? createdAt, @JsonKey(name: 'processed_at', fromJson: dateFromJson)  DateTime? processedAt, @JsonKey(name: 'completed_at', fromJson: dateFromJson)  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _RefundItem() when $default != null:
return $default(_that.id,_that.orderCode,_that.eventName,_that.eventNameAlt,_that.amount,_that.refundAmountAlt,_that.status,_that.createdAt,_that.processedAt,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RefundItem implements RefundItem {
  const _RefundItem({@JsonKey(fromJson: idFromJson) this.id, @JsonKey(name: 'order_code') this.orderCode = '', @JsonKey(name: 'event_name') this.eventName, @JsonKey(name: 'nama_event') this.eventNameAlt, @JsonKey(name: 'amount', fromJson: intFromJson) this.amount = 0, @JsonKey(name: 'refund_amount', fromJson: intFromJson) this.refundAmountAlt = 0, this.status = '', @JsonKey(name: 'created_at', fromJson: dateFromJson) this.createdAt, @JsonKey(name: 'processed_at', fromJson: dateFromJson) this.processedAt, @JsonKey(name: 'completed_at', fromJson: dateFromJson) this.completedAt});
  factory _RefundItem.fromJson(Map<String, dynamic> json) => _$RefundItemFromJson(json);

@override@JsonKey(fromJson: idFromJson) final  String? id;
@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey(name: 'event_name') final  String? eventName;
@override@JsonKey(name: 'nama_event') final  String? eventNameAlt;
@override@JsonKey(name: 'amount', fromJson: intFromJson) final  int amount;
@override@JsonKey(name: 'refund_amount', fromJson: intFromJson) final  int refundAmountAlt;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'created_at', fromJson: dateFromJson) final  DateTime? createdAt;
@override@JsonKey(name: 'processed_at', fromJson: dateFromJson) final  DateTime? processedAt;
@override@JsonKey(name: 'completed_at', fromJson: dateFromJson) final  DateTime? completedAt;

/// Create a copy of RefundItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundItemCopyWith<_RefundItem> get copyWith => __$RefundItemCopyWithImpl<_RefundItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefundItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefundItem&&(identical(other.id, id) || other.id == id)&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.eventName, eventName) || other.eventName == eventName)&&(identical(other.eventNameAlt, eventNameAlt) || other.eventNameAlt == eventNameAlt)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.refundAmountAlt, refundAmountAlt) || other.refundAmountAlt == refundAmountAlt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.processedAt, processedAt) || other.processedAt == processedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orderCode,eventName,eventNameAlt,amount,refundAmountAlt,status,createdAt,processedAt,completedAt);
}

@override
String toString() {
    return 'RefundItem(id: $id, orderCode: $orderCode, eventName: $eventName, eventNameAlt: $eventNameAlt, amount: $amount, refundAmountAlt: $refundAmountAlt, status: $status, createdAt: $createdAt, processedAt: $processedAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$RefundItemCopyWith<$Res> implements $RefundItemCopyWith<$Res> {
  factory _$RefundItemCopyWith(_RefundItem value, $Res Function(_RefundItem) _then) = __$RefundItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: idFromJson) String? id,@JsonKey(name: 'order_code') String orderCode,@JsonKey(name: 'event_name') String? eventName,@JsonKey(name: 'nama_event') String? eventNameAlt,@JsonKey(name: 'amount', fromJson: intFromJson) int amount,@JsonKey(name: 'refund_amount', fromJson: intFromJson) int refundAmountAlt, String status,@JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt,@JsonKey(name: 'processed_at', fromJson: dateFromJson) DateTime? processedAt,@JsonKey(name: 'completed_at', fromJson: dateFromJson) DateTime? completedAt
});




}
/// @nodoc
class __$RefundItemCopyWithImpl<$Res>
    implements _$RefundItemCopyWith<$Res> {
  __$RefundItemCopyWithImpl(this._self, this._then);

  final _RefundItem _self;
  final $Res Function(_RefundItem) _then;

/// Create a copy of RefundItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? orderCode = null,Object? eventName = freezed,Object? eventNameAlt = freezed,Object? amount = null,Object? refundAmountAlt = null,Object? status = null,Object? createdAt = freezed,Object? processedAt = freezed,Object? completedAt = freezed,}) {
  return _then(_RefundItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,eventName: freezed == eventName ? _self.eventName : eventName // ignore: cast_nullable_to_non_nullable
as String?,eventNameAlt: freezed == eventNameAlt ? _self.eventNameAlt : eventNameAlt // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,refundAmountAlt: null == refundAmountAlt ? _self.refundAmountAlt : refundAmountAlt // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,processedAt: freezed == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$HistoryResendResult {

@JsonKey(name: 'order_code') String get orderCode; String get message;
/// Create a copy of HistoryResendResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryResendResultCopyWith<HistoryResendResult> get copyWith => _$HistoryResendResultCopyWithImpl<HistoryResendResult>(this as HistoryResendResult, _$identity);

  /// Serializes this HistoryResendResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryResendResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryResendResult&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryResendResult;
  return Object.hash(runtimeType,_this.orderCode,_this.message);
}

@override
String toString() {
  final _this = this as HistoryResendResult;
  return 'HistoryResendResult(orderCode: ${_this.orderCode}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $HistoryResendResultCopyWith<$Res>  {
  factory $HistoryResendResultCopyWith(HistoryResendResult value, $Res Function(HistoryResendResult) _then) = _$HistoryResendResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode, String message
});




}
/// @nodoc
class _$HistoryResendResultCopyWithImpl<$Res>
    implements $HistoryResendResultCopyWith<$Res> {
  _$HistoryResendResultCopyWithImpl(this._self, this._then);

  final HistoryResendResult _self;
  final $Res Function(HistoryResendResult) _then;

/// Create a copy of HistoryResendResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = null,Object? message = null,}) {
  return _then(HistoryResendResult(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryResendResult].
extension HistoryResendResultPatterns on HistoryResendResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryResendResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryResendResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryResendResult value)  $default,){
final _that = this;
switch (_that) {
case _HistoryResendResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryResendResult value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryResendResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryResendResult() when $default != null:
return $default(_that.orderCode,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String orderCode,  String message)  $default,) {final _that = this;
switch (_that) {
case _HistoryResendResult():
return $default(_that.orderCode,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String orderCode,  String message)?  $default,) {final _that = this;
switch (_that) {
case _HistoryResendResult() when $default != null:
return $default(_that.orderCode,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryResendResult implements HistoryResendResult {
  const _HistoryResendResult({@JsonKey(name: 'order_code') this.orderCode = '', this.message = ''});
  factory _HistoryResendResult.fromJson(Map<String, dynamic> json) => _$HistoryResendResultFromJson(json);

@override@JsonKey(name: 'order_code') final  String orderCode;
@override@JsonKey() final  String message;

/// Create a copy of HistoryResendResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryResendResultCopyWith<_HistoryResendResult> get copyWith => __$HistoryResendResultCopyWithImpl<_HistoryResendResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryResendResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryResendResult&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,message);
}

@override
String toString() {
    return 'HistoryResendResult(orderCode: $orderCode, message: $message)';
}


}

/// @nodoc
abstract mixin class _$HistoryResendResultCopyWith<$Res> implements $HistoryResendResultCopyWith<$Res> {
  factory _$HistoryResendResultCopyWith(_HistoryResendResult value, $Res Function(_HistoryResendResult) _then) = __$HistoryResendResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String orderCode, String message
});




}
/// @nodoc
class __$HistoryResendResultCopyWithImpl<$Res>
    implements _$HistoryResendResultCopyWith<$Res> {
  __$HistoryResendResultCopyWithImpl(this._self, this._then);

  final _HistoryResendResult _self;
  final $Res Function(_HistoryResendResult) _then;

/// Create a copy of HistoryResendResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = null,Object? message = null,}) {
  return _then(_HistoryResendResult(
orderCode: null == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
