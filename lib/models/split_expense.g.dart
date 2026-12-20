// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SplitParticipantImpl _$$SplitParticipantImplFromJson(
  Map<String, dynamic> json,
) => _$SplitParticipantImpl(
  id: json['id'] as String,
  splitId: json['splitId'] as String,
  personId: json['personId'] as String,
  allocatedAmount: const DecimalJsonConverter().fromJson(
    json['allocatedAmount'] as String,
  ),
  percentage: const DecimalJsonConverter().fromJson(
    json['percentage'] as String,
  ),
  paidAmount: const DecimalJsonConverter().fromJson(
    json['paidAmount'] as String,
  ),
  notes: json['notes'] as String? ?? '',
);

Map<String, dynamic> _$$SplitParticipantImplToJson(
  _$SplitParticipantImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'splitId': instance.splitId,
  'personId': instance.personId,
  'allocatedAmount': const DecimalJsonConverter().toJson(
    instance.allocatedAmount,
  ),
  'percentage': const DecimalJsonConverter().toJson(instance.percentage),
  'paidAmount': const DecimalJsonConverter().toJson(instance.paidAmount),
  'notes': instance.notes,
};

_$SplitEntryImpl _$$SplitEntryImplFromJson(Map<String, dynamic> json) =>
    _$SplitEntryImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: const DecimalJsonConverter().fromJson(json['amount'] as String),
      retainedAmount: const DecimalJsonConverter().fromJson(
        json['retainedAmount'] as String,
      ),
      splitMethod: $enumDecode(_$SplitMethodEnumMap, json['splitMethod']),
      date: DateTime.parse(json['date'] as String),
      participantShares: json['participantShares'] == null
          ? const <String, Decimal>{}
          : const DecimalMapJsonConverter().fromJson(
              json['participantShares'] as Map<String, dynamic>,
            ),
      notes: json['notes'] as String? ?? '',
    );

Map<String, dynamic> _$$SplitEntryImplToJson(_$SplitEntryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'amount': const DecimalJsonConverter().toJson(instance.amount),
      'retainedAmount': const DecimalJsonConverter().toJson(
        instance.retainedAmount,
      ),
      'splitMethod': _$SplitMethodEnumMap[instance.splitMethod]!,
      'date': instance.date.toIso8601String(),
      'participantShares': const DecimalMapJsonConverter().toJson(
        instance.participantShares,
      ),
      'notes': instance.notes,
    };

const _$SplitMethodEnumMap = {
  SplitMethod.equal: 'equal',
  SplitMethod.custom: 'custom',
  SplitMethod.percentage: 'percentage',
};

_$SplitExpenseImpl _$$SplitExpenseImplFromJson(Map<String, dynamic> json) =>
    _$SplitExpenseImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      totalAmount: const DecimalJsonConverter().fromJson(
        json['totalAmount'] as String,
      ),
      retainedAmount: const DecimalJsonConverter().fromJson(
        json['retainedAmount'] as String,
      ),
      splitMethod: $enumDecode(_$SplitMethodEnumMap, json['splitMethod']),
      date: DateTime.parse(json['date'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      participants: (json['participants'] as List<dynamic>)
          .map((e) => SplitParticipant.fromJson(e as Map<String, dynamic>))
          .toList(),
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => SplitEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SplitEntry>[],
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$SplitExpenseImplToJson(_$SplitExpenseImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'totalAmount': const DecimalJsonConverter().toJson(instance.totalAmount),
      'retainedAmount': const DecimalJsonConverter().toJson(
        instance.retainedAmount,
      ),
      'splitMethod': _$SplitMethodEnumMap[instance.splitMethod]!,
      'date': instance.date.toIso8601String(),
      'dueDate': instance.dueDate?.toIso8601String(),
      'participants': instance.participants,
      'entries': instance.entries,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
    };
