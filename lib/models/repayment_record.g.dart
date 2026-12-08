// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repayment_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RepaymentRecordImpl _$$RepaymentRecordImplFromJson(
  Map<String, dynamic> json,
) => _$RepaymentRecordImpl(
  id: json['id'] as String,
  targetType: $enumDecode(_$RepaymentTargetTypeEnumMap, json['targetType']),
  targetId: json['targetId'] as String,
  personId: json['personId'] as String,
  participantId: json['participantId'] as String?,
  principalPaid: const DecimalJsonConverter().fromJson(
    json['principalPaid'] as String,
  ),
  interestPaid: const DecimalJsonConverter().fromJson(
    json['interestPaid'] as String,
  ),
  totalPaid: const DecimalJsonConverter().fromJson(json['totalPaid'] as String),
  allocationType: $enumDecode(
    _$RepaymentAllocationTypeEnumMap,
    json['allocationType'],
  ),
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
  paymentDate: DateTime.parse(json['paymentDate'] as String),
  referenceNote: json['referenceNote'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$RepaymentRecordImplToJson(
  _$RepaymentRecordImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'targetType': _$RepaymentTargetTypeEnumMap[instance.targetType]!,
  'targetId': instance.targetId,
  'personId': instance.personId,
  'participantId': instance.participantId,
  'principalPaid': const DecimalJsonConverter().toJson(instance.principalPaid),
  'interestPaid': const DecimalJsonConverter().toJson(instance.interestPaid),
  'totalPaid': const DecimalJsonConverter().toJson(instance.totalPaid),
  'allocationType': _$RepaymentAllocationTypeEnumMap[instance.allocationType]!,
  'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
  'paymentDate': instance.paymentDate.toIso8601String(),
  'referenceNote': instance.referenceNote,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$RepaymentTargetTypeEnumMap = {
  RepaymentTargetType.lending: 'lending',
  RepaymentTargetType.borrowing: 'borrowing',
  RepaymentTargetType.split: 'split',
};

const _$RepaymentAllocationTypeEnumMap = {
  RepaymentAllocationType.combined: 'combined',
  RepaymentAllocationType.principalOnly: 'principalOnly',
  RepaymentAllocationType.interestOnly: 'interestOnly',
  RepaymentAllocationType.fullSettlement: 'fullSettlement',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.bankTransfer: 'bankTransfer',
  PaymentMethod.upi: 'upi',
  PaymentMethod.cash: 'cash',
  PaymentMethod.card: 'card',
  PaymentMethod.other: 'other',
};
