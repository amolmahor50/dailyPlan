// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LedgerTransactionImpl _$$LedgerTransactionImplFromJson(
  Map<String, dynamic> json,
) => _$LedgerTransactionImpl(
  id: json['id'] as String,
  kind: $enumDecode(_$TransactionKindEnumMap, json['kind']),
  referenceId: json['referenceId'] as String,
  personId: json['personId'] as String,
  personName: json['personName'] as String,
  title: json['title'] as String,
  principalAmount: const DecimalJsonConverter().fromJson(
    json['principalAmount'] as String,
  ),
  interestAmount: const DecimalJsonConverter().fromJson(
    json['interestAmount'] as String,
  ),
  totalAmount: const DecimalJsonConverter().fromJson(
    json['totalAmount'] as String,
  ),
  date: DateTime.parse(json['date'] as String),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  isOverdue: json['isOverdue'] as bool,
  statusLabel: json['statusLabel'] as String,
  notes: json['notes'] as String? ?? '',
);

Map<String, dynamic> _$$LedgerTransactionImplToJson(
  _$LedgerTransactionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$TransactionKindEnumMap[instance.kind]!,
  'referenceId': instance.referenceId,
  'personId': instance.personId,
  'personName': instance.personName,
  'title': instance.title,
  'principalAmount': const DecimalJsonConverter().toJson(
    instance.principalAmount,
  ),
  'interestAmount': const DecimalJsonConverter().toJson(
    instance.interestAmount,
  ),
  'totalAmount': const DecimalJsonConverter().toJson(instance.totalAmount),
  'date': instance.date.toIso8601String(),
  'dueDate': instance.dueDate?.toIso8601String(),
  'isOverdue': instance.isOverdue,
  'statusLabel': instance.statusLabel,
  'notes': instance.notes,
};

const _$TransactionKindEnumMap = {
  TransactionKind.lent: 'lent',
  TransactionKind.borrowed: 'borrowed',
  TransactionKind.repaymentReceived: 'repaymentReceived',
  TransactionKind.repaymentPaid: 'repaymentPaid',
  TransactionKind.splitCreated: 'splitCreated',
  TransactionKind.splitPaymentReceived: 'splitPaymentReceived',
};
