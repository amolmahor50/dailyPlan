// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppSettingsImpl _$$AppSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AppSettingsImpl(
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      dateFormat: json['dateFormat'] as String? ?? 'dd/MM/yyyy',
      themeMode:
          $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
          ThemeMode.system,
      showOverdueAlerts: json['showOverdueAlerts'] as bool? ?? true,
      defaultInterestType:
          $enumDecodeNullable(
            _$InterestTypeEnumMap,
            json['defaultInterestType'],
          ) ??
          InterestType.simple,
      defaultInterestRate:
          (json['defaultInterestRate'] as num?)?.toDouble() ?? 10.0,
    );

Map<String, dynamic> _$$AppSettingsImplToJson(
  _$AppSettingsImpl instance,
) => <String, dynamic>{
  'currencyCode': instance.currencyCode,
  'dateFormat': instance.dateFormat,
  'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
  'showOverdueAlerts': instance.showOverdueAlerts,
  'defaultInterestType': _$InterestTypeEnumMap[instance.defaultInterestType]!,
  'defaultInterestRate': instance.defaultInterestRate,
};

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};

const _$InterestTypeEnumMap = {
  InterestType.none: 'none',
  InterestType.simple: 'simple',
  InterestType.compound: 'compound',
};

_$UserProfileImpl _$$UserProfileImplFromJson(Map<String, dynamic> json) =>
    _$UserProfileImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String? ?? 'Personal Finance & Lending',
      appRole:
          $enumDecodeNullable(_$AppRoleEnumMap, json['appRole']) ??
          AppRole.user,
      isActive: json['isActive'] as bool? ?? true,
      bio: json['bio'] as String? ?? '',
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
    );

Map<String, dynamic> _$$UserProfileImplToJson(_$UserProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'role': instance.role,
      'appRole': _$AppRoleEnumMap[instance.appRole]!,
      'isActive': instance.isActive,
      'bio': instance.bio,
      'isLoggedIn': instance.isLoggedIn,
    };

const _$AppRoleEnumMap = {AppRole.admin: 'admin', AppRole.user: 'user'};
