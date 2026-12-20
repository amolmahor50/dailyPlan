// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lending_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LendingRecordImpl _$$LendingRecordImplFromJson(Map<String, dynamic> json) =>
    _$LendingRecordImpl(
      id: json['id'] as String,
      personId: json['personId'] as String,
      title: json['title'] as String,
      principalAmount: const DecimalJsonConverter().fromJson(
        json['principalAmount'] as String,
      ),
      interestRate: const DecimalJsonConverter().fromJson(
        json['interestRate'] as String,
      ),
      interestType: $enumDecode(_$InterestTypeEnumMap, json['interestType']),
      interestFrequency: $enumDecode(
        _$InterestFrequencyEnumMap,
        json['interestFrequency'],
      ),
      startDate: DateTime.parse(json['startDate'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      status: $enumDecode(_$LoanStatusEnumMap, json['status']),
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$LendingRecordImplToJson(
  _$LendingRecordImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'personId': instance.personId,
  'title': instance.title,
  'principalAmount': const DecimalJsonConverter().toJson(
    instance.principalAmount,
  ),
  'interestRate': const DecimalJsonConverter().toJson(instance.interestRate),
  'interestType': _$InterestTypeEnumMap[instance.interestType]!,
  'interestFrequency': _$InterestFrequencyEnumMap[instance.interestFrequency]!,
  'startDate': instance.startDate.toIso8601String(),
  'dueDate': instance.dueDate?.toIso8601String(),
  'status': _$LoanStatusEnumMap[instance.status]!,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$InterestTypeEnumMap = {
  InterestType.none: 'none',
  InterestType.simple: 'simple',
  InterestType.compound: 'compound',
};

const _$InterestFrequencyEnumMap = {
  InterestFrequency.daily: 'daily',
  InterestFrequency.monthly: 'monthly',
  InterestFrequency.yearly: 'yearly',
};

const _$LoanStatusEnumMap = {
  LoanStatus.active: 'active',
  LoanStatus.partial: 'partial',
  LoanStatus.settled: 'settled',
  LoanStatus.overdue: 'overdue',
};
