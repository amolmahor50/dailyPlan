import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'decimal_converter.dart';

part 'split_expense.freezed.dart';
part 'split_expense.g.dart';

enum SplitMethod {
  equal,
  custom,
  percentage,
}

@freezed
class SplitParticipant with _$SplitParticipant {
  const SplitParticipant._();

  const factory SplitParticipant({
    required String id,
    required String splitId,
    required String personId,
    @DecimalJsonConverter() required Decimal allocatedAmount,
    @DecimalJsonConverter() required Decimal percentage,
    @DecimalJsonConverter() required Decimal paidAmount,
    @Default('') String notes,
  }) = _SplitParticipant;

  factory SplitParticipant.fromJson(Map<String, dynamic> json) =>
      _$SplitParticipantFromJson(json);

  Decimal get remainingAmount {
    final rem = allocatedAmount - paidAmount;
    return rem < Decimal.zero ? Decimal.zero : rem;
  }

  bool get isSettled => remainingAmount <= Decimal.zero;
}

@freezed
class SplitEntry with _$SplitEntry {
  const SplitEntry._();

  const factory SplitEntry({
    required String id,
    required String title,
    @DecimalJsonConverter() required Decimal amount,
    @DecimalJsonConverter() required Decimal retainedAmount,
    required SplitMethod splitMethod,
    required DateTime date,
    @DecimalMapJsonConverter()
    @Default(<String, Decimal>{})
    Map<String, Decimal> participantShares,
    @Default('') String notes,
  }) = _SplitEntry;

  factory SplitEntry.fromJson(Map<String, dynamic> json) =>
      _$SplitEntryFromJson(json);
}

@freezed
class SplitExpense with _$SplitExpense {
  const SplitExpense._();

  const factory SplitExpense({
    required String id,
    required String title,
    @DecimalJsonConverter() required Decimal totalAmount,
    @DecimalJsonConverter() required Decimal retainedAmount,
    required SplitMethod splitMethod,
    required DateTime date,
    required DateTime dueDate,
    required List<SplitParticipant> participants,
    @Default(<SplitEntry>[]) List<SplitEntry> entries,
    @Default('') String notes,
    required DateTime createdAt,
  }) = _SplitExpense;

  factory SplitExpense.fromJson(Map<String, dynamic> json) =>
      _$SplitExpenseFromJson(json);

  Decimal get totalAllocated => participants.fold(
        Decimal.zero,
        (sum, p) => sum + p.allocatedAmount,
      );

  Decimal get totalPaid => participants.fold(
        Decimal.zero,
        (sum, p) => sum + p.paidAmount,
      );

  Decimal get totalReceivable {
    final rem = totalAllocated - totalPaid;
    return rem < Decimal.zero ? Decimal.zero : rem;
  }

  bool get isFullySettled => participants.every((p) => p.isSettled);

  /// Safe accessor for [entries] that tolerates hot-reloaded in-memory objects.
  List<SplitEntry> get resolvedEntries {
    try {
      return (entries as dynamic) as List<SplitEntry>? ?? const <SplitEntry>[];
    } catch (_) {
      return const <SplitEntry>[];
    }
  }
}
