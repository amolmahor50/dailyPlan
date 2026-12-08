import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'decimal_converter.dart';

part 'ledger_transaction.freezed.dart';
part 'ledger_transaction.g.dart';

enum TransactionKind {
  lent,
  borrowed,
  repaymentReceived,
  repaymentPaid,
  splitCreated,
  splitPaymentReceived,
}

@freezed
class LedgerTransaction with _$LedgerTransaction {
  const LedgerTransaction._();

  const factory LedgerTransaction({
    required String id,
    required TransactionKind kind,
    required String referenceId,
    required String personId,
    required String personName,
    required String title,
    @DecimalJsonConverter() required Decimal principalAmount,
    @DecimalJsonConverter() required Decimal interestAmount,
    @DecimalJsonConverter() required Decimal totalAmount,
    required DateTime date,
    DateTime? dueDate,
    required bool isOverdue,
    required String statusLabel,
    @Default('') String notes,
  }) = _LedgerTransaction;

  factory LedgerTransaction.fromJson(Map<String, dynamic> json) =>
      _$LedgerTransactionFromJson(json);

  bool get isInflow =>
      kind == TransactionKind.repaymentReceived ||
      kind == TransactionKind.borrowed ||
      kind == TransactionKind.splitPaymentReceived;
}
