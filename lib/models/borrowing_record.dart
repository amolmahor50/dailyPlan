import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/decimal_utils.dart';
import 'decimal_converter.dart';
import 'lending_record.dart';

part 'borrowing_record.freezed.dart';
part 'borrowing_record.g.dart';

@freezed
class BorrowingRecord with _$BorrowingRecord {
  const BorrowingRecord._();

  const factory BorrowingRecord({
    required String id,
    required String personId,
    required String title,
    @DecimalJsonConverter() required Decimal principalAmount,
    @DecimalJsonConverter() required Decimal interestRate,
    required InterestType interestType,
    required InterestFrequency interestFrequency,
    required DateTime startDate,
    required DateTime dueDate,
    required LoanStatus status,
    @Default('') String notes,
    required DateTime createdAt,
  }) = _BorrowingRecord;

  factory BorrowingRecord.fromJson(Map<String, dynamic> json) =>
      _$BorrowingRecordFromJson(json);

  Decimal accruedInterest({DateTime? asOfDate}) {
    final ref = asOfDate ?? DateTime.now();
    final days = ref.difference(startDate).inDays.clamp(0, 36500);
    return DecimalUtils.calculateInterest(
      principal: principalAmount,
      ratePercent: interestRate,
      type: interestType,
      frequency: interestFrequency,
      durationDays: days,
    );
  }
}
