import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/decimal_utils.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

@freezed
class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('INR') String currencyCode,
    @Default('dd/MM/yyyy') String dateFormat,
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(true) bool showOverdueAlerts,
    @Default(InterestType.simple) InterestType defaultInterestType,
    @Default(10.0) double defaultInterestRate,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String name,
    required String email,
    required String phone,
    @Default('Personal Finance & Lending') String role,
    @Default('Demo profile for local in-memory ledger management.') String bio,
    @Default(false) bool isLoggedIn,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
