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

enum _LendingFilter { active, overdue, settled, withInterest, udhar }

class LendingScreen extends ConsumerStatefulWidget {
  const LendingScreen({super.key});

  @override
  ConsumerState<LendingScreen> createState() => _LendingScreenState();
}

class _LendingScreenState extends ConsumerState<LendingScreen> {
  _LendingFilter? _filter;
  String _query = '';
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await ref.read(lendingProvider.notifier).load();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (mounted) setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final lendings = ref.watch(lendingProvider);
    final people = ref.watch(peopleProvider);
    final repayments = ref.watch(repaymentsProvider);
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final isLoading = ref.watch(isInitialLoadingProvider) || _isRefreshing;
    final currency = settings.currencyCode;

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? 'Unknown';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final filtered = lendings.where((l) {
      final isOverdue =
          l.status != LoanStatus.settled &&
          DateTime(
            l.dueDate.year,
            l.dueDate.month,
            l.dueDate.day,
          ).isBefore(today);
      final effectiveStatus = isOverdue ? LoanStatus.overdue : l.status;
      final matchesFilter = switch (_filter) {
        null => true,
        _LendingFilter.active => effectiveStatus == LoanStatus.active,
        _LendingFilter.overdue => effectiveStatus == LoanStatus.overdue,
        _LendingFilter.settled => effectiveStatus == LoanStatus.settled,
        _LendingFilter.withInterest => l.interestType != InterestType.none,
        _LendingFilter.udhar => l.interestType == InterestType.none,
      };
      final name = personName(l.personId).toLowerCase();
      final matchesQuery =
          _query.isEmpty ||
          l.title.toLowerCase().contains(_query) ||
          name.contains(_query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('Lending'),
      ),
      body: Column(
        children: [
          if (isLoading)
            const SummaryStripSkeleton()
          else
            SummaryHeaderStrip(
              leftLabel: 'Principal Receivable',
              leftValue: AppFormatters.formatCurrency(
                summary.principalReceivable,
                currencyCode: currency,
              ),
              leftColor: AppColors.lent,
              rightLabel: 'Interest Receivable',
              rightValue: AppFormatters.formatCurrency(
                summary.interestReceivable,
                currencyCode: currency,
              ),
              rightColor: AppColors.primaryAccent,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SearchField(
              hint: 'Search title or borrower',
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          PillFilterBar<_LendingFilter>(
            items: _LendingFilter.values,
            selected: _filter,
            labelBuilder: (f) => switch (f) {
              _LendingFilter.active => 'Active',
              _LendingFilter.overdue => 'Overdue',
              _LendingFilter.settled => 'Settled',
              _LendingFilter.withInterest => 'With Interest',
              _LendingFilter.udhar => 'Udhar',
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
                    icon: Icons.north_east_rounded,
                    title: 'No lending records',
                    subtitle:
                        'Create a lending record to track principal and interest.',
                    actionLabel: 'Lend Money',
                    onAction: () => context.push('/lending/create'),
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 84),
                      children: [
                        FlatSection(
                          children: [
                            for (final l in filtered)
                              Builder(
                                builder: (context) {
                                  final isOverdue =
                                      l.status != LoanStatus.settled &&
                                      DateTime(
                                        l.dueDate.year,
                                        l.dueDate.month,
                                        l.dueDate.day,
                                      ).isBefore(today);
                                  final paidP = repayments
                                      .where(
                                        (r) =>
                                            r.targetType ==
                                                RepaymentTargetType.lending &&
                                            r.targetId == l.id,
                                      )
                                      .fold(
                                        Decimal.zero,
                                        (s, r) => s + r.principalPaid,
                                      );
                                  final remP =
                                      (l.principalAmount - paidP) < Decimal.zero
                                      ? Decimal.zero
                                      : (l.principalAmount - paidP);

                                  return InkWell(
                                    onTap: () =>
                                        context.push('/lending/${l.id}'),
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
                                                  l.title,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${personName(l.personId)} • ${AppFormatters.formatRelativeDue(l.dueDate)}',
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
                                                  color: AppColors.lent,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              StatusBadge.fromLoanStatus(
                                                l.status,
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
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: CompactAddButton(
        tooltip: 'New Lending',
        onPressed: () => context.push('/lending/create'),
      ),
    );
  }
}
