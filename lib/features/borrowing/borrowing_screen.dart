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

enum _BorrowingFilter { active, overdue, settled, withInterest, udhar }

class BorrowingScreen extends ConsumerStatefulWidget {
  const BorrowingScreen({super.key});

  @override
  ConsumerState<BorrowingScreen> createState() => _BorrowingScreenState();
}

class _BorrowingScreenState extends ConsumerState<BorrowingScreen> {
  _BorrowingFilter? _filter;
  String _query = '';
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await ref.read(borrowingProvider.notifier).load();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (mounted) setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final borrowings = ref.watch(borrowingProvider);
    final people = ref.watch(peopleProvider);
    final repayments = ref.watch(repaymentsProvider);
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final isLoading = ref.watch(isInitialLoadingProvider) || _isRefreshing;
    final currency = settings.currencyCode;

    final namesById = {for (final p in people) p.id: p.name};
    String personName(String id) => namesById[id] ?? 'Unknown';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Precompute paid principal per borrowing once instead of filtering
    // repayments for each row during build.
    final paidPrincipalByLoan = <String, Decimal>{};
    for (final r in repayments) {
      if (r.targetType != RepaymentTargetType.borrowing) continue;
      paidPrincipalByLoan[r.targetId] =
          (paidPrincipalByLoan[r.targetId] ?? Decimal.zero) + r.principalPaid;
    }

    final filtered = borrowings.where((b) {
      final isOverdue =
          b.status != LoanStatus.settled &&
          b.dueDate != null &&
          DateTime(
            b.dueDate!.year,
            b.dueDate!.month,
            b.dueDate!.day,
          ).isBefore(today);
      final effectiveStatus = isOverdue ? LoanStatus.overdue : b.status;
      final matchesFilter = switch (_filter) {
        null => true,
        _BorrowingFilter.active => effectiveStatus == LoanStatus.active,
        _BorrowingFilter.overdue => effectiveStatus == LoanStatus.overdue,
        _BorrowingFilter.settled => effectiveStatus == LoanStatus.settled,
        _BorrowingFilter.withInterest => b.interestType != InterestType.none,
        _BorrowingFilter.udhar => b.interestType == InterestType.none,
      };
      final name = personName(b.personId).toLowerCase();
      final matchesQuery =
          _query.isEmpty ||
          b.title.toLowerCase().contains(_query) ||
          name.contains(_query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('Borrowing'),
      ),
      body: Column(
        children: [
          if (isLoading)
            const SummaryStripSkeleton()
          else
            SummaryHeaderStrip(
              leftLabel: 'Principal Payable',
              leftValue: AppFormatters.formatCurrency(
                summary.principalPayable,
                currencyCode: currency,
              ),
              leftColor: AppColors.borrowed,
              rightLabel: 'Interest Payable',
              rightValue: AppFormatters.formatCurrency(
                summary.interestPayable,
                currencyCode: currency,
              ),
              rightColor: AppColors.warning,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SearchField(
              hint: 'Search title or lender',
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          PillFilterBar<_BorrowingFilter>(
            items: _BorrowingFilter.values,
            selected: _filter,
            labelBuilder: (f) => switch (f) {
              _BorrowingFilter.active => 'Active',
              _BorrowingFilter.overdue => 'Overdue',
              _BorrowingFilter.settled => 'Settled',
              _BorrowingFilter.withInterest => 'With Interest',
              _BorrowingFilter.udhar => 'Udhar',
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: isLoading
                ? ListView(
                    padding: const EdgeInsets.only(top: 4),
                    children: const [LedgerSkeletonList()],
                  )
                : filtered.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.south_west_rounded,
                    title: 'No borrowing records',
                    subtitle:
                        'Add a borrowing record to track amounts you owe.',
                    actionLabel: 'Add Borrowing',
                    onAction: () => context.push('/borrowing/create'),
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: FlatListView(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                                  final b = filtered[index];
                                  final isOverdue =
                                      b.status != LoanStatus.settled &&
                                      b.dueDate != null &&
                                      DateTime(
                                        b.dueDate!.year,
                                        b.dueDate!.month,
                                        b.dueDate!.day,
                                      ).isBefore(today);
                                  final paidP =
                                      paidPrincipalByLoan[b.id] ?? Decimal.zero;
                                  final remP =
                                      (b.principalAmount - paidP) < Decimal.zero
                                      ? Decimal.zero
                                      : (b.principalAmount - paidP);

                                  return InkWell(
                                    onTap: () =>
                                        context.push('/borrowing/${b.id}'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  b.title,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'From ${personName(b.personId)} • ${AppFormatters.formatRelativeDue(b.dueDate)}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                AppFormatters.formatCurrency(
                                                  remP,
                                                  currencyCode: currency,
                                                ),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                  color: AppColors.borrowed,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              StatusBadge.fromLoanStatus(
                                                b.status,
                                                isOverdue: isOverdue,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: CompactAddButton(
        tooltip: 'New Borrowing',
        onPressed: () => context.push('/borrowing/create'),
      ),
    );
  }
}
