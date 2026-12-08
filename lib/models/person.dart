import 'package:freezed_annotation/freezed_annotation.dart';

part 'person.freezed.dart';
part 'person.g.dart';

enum PersonRelation {
  friend,
  family,
  colleague,
  business,
  other,
}

@freezed
class Person with _$Person {
  const Person._();

  const factory Person({
    required String id,
    required String name,
    required String phone,
    required String email,
    required PersonRelation relation,
    @Default('') String notes,
    required int avatarColorValue,
    required DateTime createdAt,
  }) = _Person;

  factory Person.fromJson(Map<String, dynamic> json) => _$PersonFromJson(json);

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
