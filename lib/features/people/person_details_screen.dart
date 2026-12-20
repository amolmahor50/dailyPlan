import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/repayment_record.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class PersonDetailsScreen extends ConsumerWidget {
  const PersonDetailsScreen({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleProvider);
    final person = people.where((p) => p.id == personId).firstOrNull;

    if (person == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Contact')),
        body: const EmptyStateWidget(
          icon: Icons.person_off_outlined,
          title: 'Contact not found',
          subtitle: 'This contact may have been removed.',
        ),
      );
    }

    final lendings = ref
        .watch(lendingProvider)
        .where((l) => l.personId == personId)
        .toList();
    final borrowings = ref
        .watch(borrowingProvider)
        .where((b) => b.personId == personId)
        .toList();
    final splits = ref
        .watch(splitsProvider)
        .where((s) => s.participants.any((p) => p.personId == personId))
        .toList();
    final repayments = ref
        .watch(repaymentsProvider)
        .where((r) => r.personId == personId)
        .toList();
    final settings = ref.watch(settingsProvider);
    final currency = settings.currencyCode;

    final totalLent = lendings.fold(
      Decimal.zero,
      (s, l) => s + l.principalAmount,
    );
    final totalBorrowed = borrowings.fold(
      Decimal.zero,
      (s, b) => s + b.principalAmount,
    );
    var splitPending = Decimal.zero;
    for (final s in splits) {
      for (final p in s.participants.where((p) => p.personId == personId)) {
        splitPending += p.remainingAmount;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(person.name),
        actions: [
          IconButton(
            tooltip: 'Remove Contact',
            icon: const Icon(Icons.delete_outline, size: 21),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: 'Delete Contact?',
                message: 'Remove ${person.name} from your contacts?',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
              if (confirmed && context.mounted) {
                await ref.read(peopleProvider.notifier).delete(person.id);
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
                          PersonAvatar(person: person, radius: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (person.phone.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    person.phone,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      KeyValueRow(label: 'Phone', value: person.phone),
                      if (person.email.isNotEmpty)
                        KeyValueRow(label: 'Email', value: person.email),
                      if (person.notes.isNotEmpty)
                        KeyValueRow(label: 'Notes', value: person.notes),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SummaryHeaderStrip(
              leftLabel: 'Total Lent',
              leftValue: AppFormatters.formatCurrency(
                totalLent,
                currencyCode: currency,
              ),
              leftColor: AppColors.lent,
              rightLabel: 'Total Borrowed',
              rightValue: AppFormatters.formatCurrency(
                totalBorrowed,
                currencyCode: currency,
              ),
              rightColor: AppColors.borrowed,
            ),
            if (splitPending > Decimal.zero) ...[
              const SizedBox(height: 10),
              FlatSection(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: KeyValueRow(
                      label: 'Pending Split Share',
                      value: AppFormatters.formatCurrency(
                        splitPending,
                        currencyCode: currency,
                      ),
                      valueColor: AppColors.accent,
                      bold: true,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          context.push('/lending/create?personId=$personId'),
                      icon: const Icon(Icons.north_east_rounded, size: 17),
                      label: const Text('Lend'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.push('/borrowing/create?personId=$personId'),
                      icon: const Icon(Icons.south_west_rounded, size: 17),
                      label: const Text('Borrow'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Lending',
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
            const SizedBox(height: 8),
            if (lendings.isEmpty)
              const FlatSection(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Text(
                      'No lending records.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              )
            else
              GroupedCard(
                children: [
                  for (final l in lendings)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      onTap: () => context.push('/lending/${l.id}'),
                      title: Text(
                        l.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        l.dueDate != null
                            ? 'Due ${AppFormatters.formatDate(l.dueDate!, pattern: settings.dateFormat)}'
                            : 'No due date',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppFormatters.formatCurrency(
                              l.principalAmount,
                              currencyCode: currency,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.lent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          StatusBadge.fromLoanStatus(l.status),
                        ],
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Borrowing',
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
            const SizedBox(height: 8),
            if (borrowings.isEmpty)
              const FlatSection(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Text(
                      'No borrowing records.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              )
            else
              GroupedCard(
                children: [
                  for (final b in borrowings)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      onTap: () => context.push('/borrowing/${b.id}'),
                      title: Text(
                        b.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        b.dueDate != null
                            ? 'Due ${AppFormatters.formatDate(b.dueDate!, pattern: settings.dateFormat)}'
                            : 'No due date',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppFormatters.formatCurrency(
                              b.principalAmount,
                              currencyCode: currency,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.borrowed,
                            ),
                          ),
                          const SizedBox(height: 4),
                          StatusBadge.fromLoanStatus(b.status),
                        ],
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Repayments',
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
                        vertical: 4,
                      ),
                      onTap: () => showRepaymentReceiptSheet(
                        context,
                        repayment: r,
                        contactName: person.name,
                        currencyCode: currency,
                        dateFormat: settings.dateFormat,
                      ),
                      leading: Icon(
                        r.targetType == RepaymentTargetType.borrowing
                            ? Icons.north_east_rounded
                            : Icons.south_west_rounded,
                        color: r.targetType == RepaymentTargetType.borrowing
                            ? AppColors.borrowed
                            : AppColors.lent,
                        size: 19,
                      ),
                      title: Text(
                        r.referenceNote.isNotEmpty
                            ? r.referenceNote
                            : 'Repayment (${r.targetType.name})',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        AppFormatters.formatDate(
                          r.paymentDate,
                          pattern: settings.dateFormat,
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        AppFormatters.formatCurrency(
                          r.totalPaid,
                          currencyCode: currency,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
