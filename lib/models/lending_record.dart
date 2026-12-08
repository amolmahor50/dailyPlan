import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/decimal_utils.dart';
import 'decimal_converter.dart';

part 'lending_record.freezed.dart';
part 'lending_record.g.dart';

enum LoanStatus {
  active,
  partial,
  settled,
  overdue,
}

@freezed
class LendingRecord with _$LendingRecord {
  const LendingRecord._();

  const factory LendingRecord({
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
  }) = _LendingRecord;

  factory LendingRecord.fromJson(Map<String, dynamic> json) =>
      _$LendingRecordFromJson(json);

  /// Calculates total accrued interest up to [asOfDate] (defaults to now).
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
