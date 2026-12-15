// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccountProfile _$AccountProfileFromJson(Map<String, dynamic> json) =>
    _AccountProfile(
      id: _idFromJson(json['id']),
      email: json['email'] as String,
      displayName: json['username'] as String,
      noHp: json['no_hp'] as String?,
      role: json['role'] as String?,
    );

Map<String, dynamic> _$AccountProfileToJson(_AccountProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'username': instance.displayName,
      'no_hp': instance.noHp,
      'role': instance.role,
    };
