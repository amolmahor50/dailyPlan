import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'decimal_converter.dart';

part 'repayment_record.freezed.dart';
part 'repayment_record.g.dart';

enum RepaymentTargetType {
  lending,
  borrowing,
  split,
}

enum RepaymentAllocationType {
  combined,
  principalOnly,
  interestOnly,
  fullSettlement,
}

enum PaymentMethod {
  bankTransfer,
  upi,
  cash,
  card,
  other,
}

@freezed
class RepaymentRecord with _$RepaymentRecord {
  const RepaymentRecord._();

  const factory RepaymentRecord({
    required String id,
    required RepaymentTargetType targetType,
    required String targetId,
    required String personId,
    String? participantId,
    @DecimalJsonConverter() required Decimal principalPaid,
    @DecimalJsonConverter() required Decimal interestPaid,
    @DecimalJsonConverter() required Decimal totalPaid,
    required RepaymentAllocationType allocationType,
    required PaymentMethod paymentMethod,
    required DateTime paymentDate,
    @Default('') String referenceNote,
    required DateTime createdAt,
  }) = _RepaymentRecord;

  factory RepaymentRecord.fromJson(Map<String, dynamic> json) =>
      _$RepaymentRecordFromJson(json);
}
