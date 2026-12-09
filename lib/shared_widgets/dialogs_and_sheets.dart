import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/repayment_record.dart';
import 'cards.dart';

/// Reusable confirmation dialog for destructive or financial actions.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 13.5, height: 1.4),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  backgroundColor: isDestructive ? AppColors.overdue : null,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(confirmLabel),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows a clean payment receipt modal bottom sheet without scrolling.
Future<void> showRepaymentReceiptSheet(
  BuildContext context, {
  required RepaymentRecord repayment,
  required String contactName,
  required String currencyCode,
  required String dateFormat,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      maintainBottomViewPadding: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.settled,
              size: 34,
            ),
            const SizedBox(height: 6),
            Text(
              AppFormatters.formatCurrency(
                repayment.totalPaid,
                currencyCode: currencyCode,
              ),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Payment Receipt • ${repayment.targetType.name.toUpperCase()}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 6),
            KeyValueRow(label: 'Contact', value: contactName),
            KeyValueRow(
              label: 'Principal Paid',
              value: AppFormatters.formatCurrency(
                repayment.principalPaid,
                currencyCode: currencyCode,
              ),
            ),
            KeyValueRow(
              label: 'Interest Paid',
              value: AppFormatters.formatCurrency(
                repayment.interestPaid,
                currencyCode: currencyCode,
              ),
            ),
            KeyValueRow(
              label: 'Allocation',
              value: repayment.allocationType.name,
            ),
            KeyValueRow(label: 'Method', value: repayment.paymentMethod.name),
            KeyValueRow(
              label: 'Date',
              value: AppFormatters.formatDate(
                repayment.paymentDate,
                pattern: dateFormat,
              ),
            ),
            if (repayment.referenceNote.isNotEmpty)
              KeyValueRow(label: 'Note', value: repayment.referenceNote),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
