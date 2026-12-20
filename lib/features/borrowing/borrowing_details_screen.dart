import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/formatters.dart';
import '../../models/lending_record.dart';
import '../../models/repayment_record.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class BorrowingDetailsScreen extends ConsumerWidget {
  const BorrowingDetailsScreen({super.key, required this.borrowingId});

  final String borrowingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref
        .watch(borrowingProvider)
        .where((b) => b.id == borrowingId)
        .firstOrNull;
    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Borrowing Details')),
        body: const EmptyStateWidget(
          icon: Icons.receipt_long_outlined,
          title: 'Borrowing record not found',
          subtitle: 'It may have been deleted.',
        ),
      );
    }

    final person = ref
        .watch(peopleProvider)
        .where((p) => p.id == record.personId)
        .firstOrNull;
    final repayments = ref
        .watch(repaymentsProvider)
        .where(
          (r) =>
              r.targetType == RepaymentTargetType.borrowing &&
              r.targetId == record.id,
        )
        .toList();
    final settings = ref.watch(settingsProvider);
    final currency = settings.currencyCode;

    final accruedInterest = record.accruedInterest();
    final paidPrincipal = repayments.fold(
      Decimal.zero,
      (s, r) => s + r.principalPaid,
    );
    final paidInterest = repayments.fold(
      Decimal.zero,
      (s, r) => s + r.interestPaid,
    );
    final remPrincipal = (record.principalAmount - paidPrincipal) < Decimal.zero
        ? Decimal.zero
        : (record.principalAmount - paidPrincipal);
    final remInterest = (accruedInterest - paidInterest) < Decimal.zero
        ? Decimal.zero
        : (accruedInterest - paidInterest);
    final isOverdue =
        record.status != LoanStatus.settled &&
        record.dueDate != null &&
        record.dueDate!.isBefore(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrowing Details'),
        actions: [
          if (record.status != LoanStatus.settled)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined, size: 21),
              onPressed: () => context.push('/borrowing/${record.id}/edit'),
            ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, size: 21),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: 'Delete Borrowing?',
                message: 'Delete "${record.title}" from your ledger?',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
              if (ok && context.mounted) {
                await ref.read(borrowingProvider.notifier).delete(record.id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
          children: [
            FlatSection(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusBadge.fromLoanStatus(
                            record.status,
                            isOverdue: isOverdue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: person == null
                            ? null
                            : () => context.push('/people/${person.id}'),
                        child: Text(
                          'Lender: ${person?.name ?? 'Unknown'}',
                          style: const TextStyle(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      KeyValueRow(
                        label: 'Principal Amount',
                        value: AppFormatters.formatCurrency(
                          record.principalAmount,
                          currencyCode: currency,
                        ),
                      ),
                      KeyValueRow(
                        label: 'Accrued Interest',
                        value: AppFormatters.formatCurrency(
                          accruedInterest,
                          currencyCode: currency,
                        ),
                      ),
                      KeyValueRow(
                        label: 'Principal Paid',
                        value: AppFormatters.formatCurrency(
                          paidPrincipal,
                          currencyCode: currency,
                        ),
                        valueColor: AppColors.lent,
                      ),
                      KeyValueRow(
                        label: 'Interest Paid',
                        value: AppFormatters.formatCurrency(
                          paidInterest,
                          currencyCode: currency,
                        ),
                        valueColor: AppColors.lent,
                      ),
                      const Divider(height: 16),
                      KeyValueRow(
                        label: 'Remaining Principal',
                        value: AppFormatters.formatCurrency(
                          remPrincipal,
                          currencyCode: currency,
                        ),
                        valueColor: AppColors.borrowed,
                        bold: true,
                      ),
                      KeyValueRow(
                        label: 'Remaining Interest',
                        value: AppFormatters.formatCurrency(
                          remInterest,
                          currencyCode: currency,
                        ),
                        valueColor: AppColors.borrowed,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FlatSection(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Terms & Schedule',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      KeyValueRow(
                        label: 'Interest Terms',
                        value: record.interestType == InterestType.none
                            ? 'Udhar (0% Interest)'
                            : '${record.interestType.name.toUpperCase()} (${record.interestRate}% ${record.interestFrequency.name})',
                      ),
                      KeyValueRow(
                        label: 'Start Date',
                        value: AppFormatters.formatDate(
                          record.startDate,
                          pattern: settings.dateFormat,
                        ),
                      ),
                      KeyValueRow(
                        label: 'Due Date',
                        value: record.dueDate != null
                            ? AppFormatters.formatDate(
                                record.dueDate!,
                                pattern: settings.dateFormat,
                              )
                            : 'Not set',
                        valueColor: isOverdue ? AppColors.overdue : null,
                      ),
                      if (record.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          record.notes,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (record.status != LoanStatus.settled) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push(
                          '/repayments/add?targetType=borrowing&targetId=${record.id}',
                        ),
                        icon: const Icon(Icons.payments_outlined, size: 17),
                        label: const Text('Pay Back'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Mark Settled?',
                            message: 'Mark "${record.title}" as settled?',
                            confirmLabel: 'Mark Settled',
                          );
                          if (ok) {
                            await ref
                                .read(borrowingProvider.notifier)
                                .update(
                                  record.copyWith(status: LoanStatus.settled),
                                );
                          }
                        },
                        child: const Text('Mark Settled'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Repayment History',
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
            const SizedBox(height: 8),
            if (repayments.isEmpty)
              const FlatSection(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Text(
                      'No repayments recorded yet.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              )
            else
              GroupedCard(
                children: [
                  for (final r in repayments)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      onTap: () => showRepaymentReceiptSheet(
                        context,
                        repayment: r,
                        contactName: person?.name ?? 'Unknown',
                        currencyCode: currency,
                        dateFormat: settings.dateFormat,
                      ),
                      title: Text(
                        AppFormatters.formatCurrency(
                          r.totalPaid,
                          currencyCode: currency,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Principal: ${AppFormatters.formatCurrency(r.principalPaid, currencyCode: currency)} • Interest: ${AppFormatters.formatCurrency(r.interestPaid, currencyCode: currency)}\n${AppFormatters.formatDate(r.paymentDate, pattern: settings.dateFormat)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
