// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PersonImpl _$$PersonImplFromJson(Map<String, dynamic> json) => _$PersonImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String,
  relation: $enumDecode(_$PersonRelationEnumMap, json['relation']),
  notes: json['notes'] as String? ?? '',
  avatarColorValue: (json['avatarColorValue'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$PersonImplToJson(_$PersonImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'relation': _$PersonRelationEnumMap[instance.relation]!,
      'notes': instance.notes,
      'avatarColorValue': instance.avatarColorValue,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$PersonRelationEnumMap = {
  PersonRelation.friend: 'friend',
  PersonRelation.family: 'family',
  PersonRelation.colleague: 'colleague',
  PersonRelation.business: 'business',
  PersonRelation.other: 'other',
};
