// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VoucherPreview {

@JsonKey(name: 'voucher_id', fromJson: idFromJson) String? get voucherId;@JsonKey(name: 'kode_voucher') String get code;@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intFromJson) int get platformFee;@JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) int get netTicketAmount;@JsonKey(name: 'final_amount', fromJson: intFromJson) int get finalAmount;
/// Create a copy of VoucherPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoucherPreviewCopyWith<VoucherPreview> get copyWith => _$VoucherPreviewCopyWithImpl<VoucherPreview>(this as VoucherPreview, _$identity);

  /// Serializes this VoucherPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VoucherPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoucherPreview&&(identical(other.voucherId, _this.voucherId) || other.voucherId == _this.voucherId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.netTicketAmount, _this.netTicketAmount) || other.netTicketAmount == _this.netTicketAmount)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VoucherPreview;
  return Object.hash(runtimeType,_this.voucherId,_this.code,_this.discountAmount,_this.platformFee,_this.netTicketAmount,_this.finalAmount);
}

@override
String toString() {
  final _this = this as VoucherPreview;
  return 'VoucherPreview(voucherId: ${_this.voucherId}, code: ${_this.code}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, netTicketAmount: ${_this.netTicketAmount}, finalAmount: ${_this.finalAmount})';
}


}

/// @nodoc
abstract mixin class $VoucherPreviewCopyWith<$Res>  {
  factory $VoucherPreviewCopyWith(VoucherPreview value, $Res Function(VoucherPreview) _then) = _$VoucherPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'voucher_id', fromJson: idFromJson) String? voucherId,@JsonKey(name: 'kode_voucher') String code,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) int netTicketAmount,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount
});




}
/// @nodoc
class _$VoucherPreviewCopyWithImpl<$Res>
    implements $VoucherPreviewCopyWith<$Res> {
  _$VoucherPreviewCopyWithImpl(this._self, this._then);

  final VoucherPreview _self;
  final $Res Function(VoucherPreview) _then;

/// Create a copy of VoucherPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? voucherId = freezed,Object? code = null,Object? discountAmount = null,Object? platformFee = null,Object? netTicketAmount = null,Object? finalAmount = null,}) {
  return _then(VoucherPreview(
voucherId: freezed == voucherId ? _self.voucherId : voucherId // ignore: cast_nullable_to_non_nullable
as String?,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,netTicketAmount: null == netTicketAmount ? _self.netTicketAmount : netTicketAmount // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [VoucherPreview].
extension VoucherPreviewPatterns on VoucherPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoucherPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoucherPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoucherPreview value)  $default,){
final _that = this;
switch (_that) {
case _VoucherPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoucherPreview value)?  $default,){
final _that = this;
switch (_that) {
case _VoucherPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'voucher_id', fromJson: idFromJson)  String? voucherId, @JsonKey(name: 'kode_voucher')  String code, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'net_ticket_amount', fromJson: intFromJson)  int netTicketAmount, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoucherPreview() when $default != null:
return $default(_that.voucherId,_that.code,_that.discountAmount,_that.platformFee,_that.netTicketAmount,_that.finalAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'voucher_id', fromJson: idFromJson)  String? voucherId, @JsonKey(name: 'kode_voucher')  String code, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'net_ticket_amount', fromJson: intFromJson)  int netTicketAmount, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)  $default,) {final _that = this;
switch (_that) {
case _VoucherPreview():
return $default(_that.voucherId,_that.code,_that.discountAmount,_that.platformFee,_that.netTicketAmount,_that.finalAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'voucher_id', fromJson: idFromJson)  String? voucherId, @JsonKey(name: 'kode_voucher')  String code, @JsonKey(name: 'diskon_amount', fromJson: intFromJson)  int discountAmount, @JsonKey(name: 'platform_fee', fromJson: intFromJson)  int platformFee, @JsonKey(name: 'net_ticket_amount', fromJson: intFromJson)  int netTicketAmount, @JsonKey(name: 'final_amount', fromJson: intFromJson)  int finalAmount)?  $default,) {final _that = this;
switch (_that) {
case _VoucherPreview() when $default != null:
return $default(_that.voucherId,_that.code,_that.discountAmount,_that.platformFee,_that.netTicketAmount,_that.finalAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VoucherPreview implements VoucherPreview {
  const _VoucherPreview({@JsonKey(name: 'voucher_id', fromJson: idFromJson) this.voucherId, @JsonKey(name: 'kode_voucher') this.code = '', @JsonKey(name: 'diskon_amount', fromJson: intFromJson) this.discountAmount = 0, @JsonKey(name: 'platform_fee', fromJson: intFromJson) this.platformFee = 0, @JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) this.netTicketAmount = 0, @JsonKey(name: 'final_amount', fromJson: intFromJson) this.finalAmount = 0});
  factory _VoucherPreview.fromJson(Map<String, dynamic> json) => _$VoucherPreviewFromJson(json);

@override@JsonKey(name: 'voucher_id', fromJson: idFromJson) final  String? voucherId;
@override@JsonKey(name: 'kode_voucher') final  String code;
@override@JsonKey(name: 'diskon_amount', fromJson: intFromJson) final  int discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intFromJson) final  int platformFee;
@override@JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) final  int netTicketAmount;
@override@JsonKey(name: 'final_amount', fromJson: intFromJson) final  int finalAmount;

/// Create a copy of VoucherPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoucherPreviewCopyWith<_VoucherPreview> get copyWith => __$VoucherPreviewCopyWithImpl<_VoucherPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoucherPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoucherPreview&&(identical(other.voucherId, voucherId) || other.voucherId == voucherId)&&(identical(other.code, code) || other.code == code)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.netTicketAmount, netTicketAmount) || other.netTicketAmount == netTicketAmount)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,voucherId,code,discountAmount,platformFee,netTicketAmount,finalAmount);
}

@override
String toString() {
    return 'VoucherPreview(voucherId: $voucherId, code: $code, discountAmount: $discountAmount, platformFee: $platformFee, netTicketAmount: $netTicketAmount, finalAmount: $finalAmount)';
}


}

/// @nodoc
abstract mixin class _$VoucherPreviewCopyWith<$Res> implements $VoucherPreviewCopyWith<$Res> {
  factory _$VoucherPreviewCopyWith(_VoucherPreview value, $Res Function(_VoucherPreview) _then) = __$VoucherPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'voucher_id', fromJson: idFromJson) String? voucherId,@JsonKey(name: 'kode_voucher') String code,@JsonKey(name: 'diskon_amount', fromJson: intFromJson) int discountAmount,@JsonKey(name: 'platform_fee', fromJson: intFromJson) int platformFee,@JsonKey(name: 'net_ticket_amount', fromJson: intFromJson) int netTicketAmount,@JsonKey(name: 'final_amount', fromJson: intFromJson) int finalAmount
});




}
/// @nodoc
class __$VoucherPreviewCopyWithImpl<$Res>
    implements _$VoucherPreviewCopyWith<$Res> {
  __$VoucherPreviewCopyWithImpl(this._self, this._then);

  final _VoucherPreview _self;
  final $Res Function(_VoucherPreview) _then;

/// Create a copy of VoucherPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? voucherId = freezed,Object? code = null,Object? discountAmount = null,Object? platformFee = null,Object? netTicketAmount = null,Object? finalAmount = null,}) {
  return _then(_VoucherPreview(
voucherId: freezed == voucherId ? _self.voucherId : voucherId // ignore: cast_nullable_to_non_nullable
as String?,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,platformFee: null == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int,netTicketAmount: null == netTicketAmount ? _self.netTicketAmount : netTicketAmount // ignore: cast_nullable_to_non_nullable
as int,finalAmount: null == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CheckoutOrder {

@JsonKey(name: 'order_code') String? get orderCode;@JsonKey(name: 'total_amount', fromJson: intOrNullFromJson) int? get totalAmount;@JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson) int? get discountAmount;@JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson) int? get platformFee;@JsonKey(name: 'final_amount', fromJson: intOrNullFromJson) int? get finalAmount; String? get status;@JsonKey(name: 'payment_url') String? get paymentUrl;@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? get paymentExpiresAt;
/// Create a copy of CheckoutOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutOrderCopyWith<CheckoutOrder> get copyWith => _$CheckoutOrderCopyWithImpl<CheckoutOrder>(this as CheckoutOrder, _$identity);

  /// Serializes this CheckoutOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckoutOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutOrder&&(identical(other.orderCode, _this.orderCode) || other.orderCode == _this.orderCode)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.platformFee, _this.platformFee) || other.platformFee == _this.platformFee)&&(identical(other.finalAmount, _this.finalAmount) || other.finalAmount == _this.finalAmount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentUrl, _this.paymentUrl) || other.paymentUrl == _this.paymentUrl)&&(identical(other.paymentExpiresAt, _this.paymentExpiresAt) || other.paymentExpiresAt == _this.paymentExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckoutOrder;
  return Object.hash(runtimeType,_this.orderCode,_this.totalAmount,_this.discountAmount,_this.platformFee,_this.finalAmount,_this.status,_this.paymentUrl,_this.paymentExpiresAt);
}

@override
String toString() {
  final _this = this as CheckoutOrder;
  return 'CheckoutOrder(orderCode: ${_this.orderCode}, totalAmount: ${_this.totalAmount}, discountAmount: ${_this.discountAmount}, platformFee: ${_this.platformFee}, finalAmount: ${_this.finalAmount}, status: ${_this.status}, paymentUrl: ${_this.paymentUrl}, paymentExpiresAt: ${_this.paymentExpiresAt})';
}


}

/// @nodoc
abstract mixin class $CheckoutOrderCopyWith<$Res>  {
  factory $CheckoutOrderCopyWith(CheckoutOrder value, $Res Function(CheckoutOrder) _then) = _$CheckoutOrderCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'order_code') String? orderCode,@JsonKey(name: 'total_amount', fromJson: intOrNullFromJson) int? totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson) int? discountAmount,@JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson) int? platformFee,@JsonKey(name: 'final_amount', fromJson: intOrNullFromJson) int? finalAmount, String? status,@JsonKey(name: 'payment_url') String? paymentUrl,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt
});




}
/// @nodoc
class _$CheckoutOrderCopyWithImpl<$Res>
    implements $CheckoutOrderCopyWith<$Res> {
  _$CheckoutOrderCopyWithImpl(this._self, this._then);

  final CheckoutOrder _self;
  final $Res Function(CheckoutOrder) _then;

/// Create a copy of CheckoutOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCode = freezed,Object? totalAmount = freezed,Object? discountAmount = freezed,Object? platformFee = freezed,Object? finalAmount = freezed,Object? status = freezed,Object? paymentUrl = freezed,Object? paymentExpiresAt = freezed,}) {
  return _then(CheckoutOrder(
orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int?,platformFee: freezed == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int?,finalAmount: freezed == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,paymentUrl: freezed == paymentUrl ? _self.paymentUrl : paymentUrl // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutOrder].
extension CheckoutOrderPatterns on CheckoutOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutOrder value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutOrder value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'total_amount', fromJson: intOrNullFromJson)  int? totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson)  int? discountAmount, @JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson)  int? platformFee, @JsonKey(name: 'final_amount', fromJson: intOrNullFromJson)  int? finalAmount,  String? status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutOrder() when $default != null:
return $default(_that.orderCode,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'total_amount', fromJson: intOrNullFromJson)  int? totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson)  int? discountAmount, @JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson)  int? platformFee, @JsonKey(name: 'final_amount', fromJson: intOrNullFromJson)  int? finalAmount,  String? status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt)  $default,) {final _that = this;
switch (_that) {
case _CheckoutOrder():
return $default(_that.orderCode,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'order_code')  String? orderCode, @JsonKey(name: 'total_amount', fromJson: intOrNullFromJson)  int? totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson)  int? discountAmount, @JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson)  int? platformFee, @JsonKey(name: 'final_amount', fromJson: intOrNullFromJson)  int? finalAmount,  String? status, @JsonKey(name: 'payment_url')  String? paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson)  DateTime? paymentExpiresAt)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutOrder() when $default != null:
return $default(_that.orderCode,_that.totalAmount,_that.discountAmount,_that.platformFee,_that.finalAmount,_that.status,_that.paymentUrl,_that.paymentExpiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckoutOrder implements CheckoutOrder {
  const _CheckoutOrder({@JsonKey(name: 'order_code') this.orderCode, @JsonKey(name: 'total_amount', fromJson: intOrNullFromJson) this.totalAmount, @JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson) this.discountAmount, @JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson) this.platformFee, @JsonKey(name: 'final_amount', fromJson: intOrNullFromJson) this.finalAmount, this.status, @JsonKey(name: 'payment_url') this.paymentUrl, @JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) this.paymentExpiresAt});
  factory _CheckoutOrder.fromJson(Map<String, dynamic> json) => _$CheckoutOrderFromJson(json);

@override@JsonKey(name: 'order_code') final  String? orderCode;
@override@JsonKey(name: 'total_amount', fromJson: intOrNullFromJson) final  int? totalAmount;
@override@JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson) final  int? discountAmount;
@override@JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson) final  int? platformFee;
@override@JsonKey(name: 'final_amount', fromJson: intOrNullFromJson) final  int? finalAmount;
@override final  String? status;
@override@JsonKey(name: 'payment_url') final  String? paymentUrl;
@override@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) final  DateTime? paymentExpiresAt;

/// Create a copy of CheckoutOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutOrderCopyWith<_CheckoutOrder> get copyWith => __$CheckoutOrderCopyWithImpl<_CheckoutOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckoutOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutOrder&&(identical(other.orderCode, orderCode) || other.orderCode == orderCode)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.platformFee, platformFee) || other.platformFee == platformFee)&&(identical(other.finalAmount, finalAmount) || other.finalAmount == finalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentUrl, paymentUrl) || other.paymentUrl == paymentUrl)&&(identical(other.paymentExpiresAt, paymentExpiresAt) || other.paymentExpiresAt == paymentExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,orderCode,totalAmount,discountAmount,platformFee,finalAmount,status,paymentUrl,paymentExpiresAt);
}

@override
String toString() {
    return 'CheckoutOrder(orderCode: $orderCode, totalAmount: $totalAmount, discountAmount: $discountAmount, platformFee: $platformFee, finalAmount: $finalAmount, status: $status, paymentUrl: $paymentUrl, paymentExpiresAt: $paymentExpiresAt)';
}


}

/// @nodoc
abstract mixin class _$CheckoutOrderCopyWith<$Res> implements $CheckoutOrderCopyWith<$Res> {
  factory _$CheckoutOrderCopyWith(_CheckoutOrder value, $Res Function(_CheckoutOrder) _then) = __$CheckoutOrderCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'order_code') String? orderCode,@JsonKey(name: 'total_amount', fromJson: intOrNullFromJson) int? totalAmount,@JsonKey(name: 'diskon_amount', fromJson: intOrNullFromJson) int? discountAmount,@JsonKey(name: 'platform_fee', fromJson: intOrNullFromJson) int? platformFee,@JsonKey(name: 'final_amount', fromJson: intOrNullFromJson) int? finalAmount, String? status,@JsonKey(name: 'payment_url') String? paymentUrl,@JsonKey(name: 'payment_expires_at', fromJson: dateFromJson) DateTime? paymentExpiresAt
});




}
/// @nodoc
class __$CheckoutOrderCopyWithImpl<$Res>
    implements _$CheckoutOrderCopyWith<$Res> {
  __$CheckoutOrderCopyWithImpl(this._self, this._then);

  final _CheckoutOrder _self;
  final $Res Function(_CheckoutOrder) _then;

/// Create a copy of CheckoutOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCode = freezed,Object? totalAmount = freezed,Object? discountAmount = freezed,Object? platformFee = freezed,Object? finalAmount = freezed,Object? status = freezed,Object? paymentUrl = freezed,Object? paymentExpiresAt = freezed,}) {
  return _then(_CheckoutOrder(
orderCode: freezed == orderCode ? _self.orderCode : orderCode // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int?,platformFee: freezed == platformFee ? _self.platformFee : platformFee // ignore: cast_nullable_to_non_nullable
as int?,finalAmount: freezed == finalAmount ? _self.finalAmount : finalAmount // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,paymentUrl: freezed == paymentUrl ? _self.paymentUrl : paymentUrl // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
