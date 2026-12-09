import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

enum _SharedStatusFilter { open, overdue, settled }

class SplitsScreen extends ConsumerStatefulWidget {
  const SplitsScreen({super.key});

  @override
  ConsumerState<SplitsScreen> createState() => _SplitsScreenState();
}

class _SplitsScreenState extends ConsumerState<SplitsScreen> {
  _SharedStatusFilter? _statusFilter;
  String _query = '';
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await ref.read(splitsProvider.notifier).load();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (mounted) setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final splits = ref.watch(splitsProvider);
    final people = ref.watch(peopleProvider);
    final isLoading = ref.watch(isInitialLoadingProvider) || _isRefreshing;
    final currency = ref.watch(settingsProvider).currencyCode;

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? '';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final filtered = splits.where((s) {
      final isOverdue =
          !s.isFullySettled &&
          DateTime(
            s.dueDate.year,
            s.dueDate.month,
            s.dueDate.day,
          ).isBefore(today);
      final matchesStatus = switch (_statusFilter) {
        null => true,
        _SharedStatusFilter.open => !s.isFullySettled,
        _SharedStatusFilter.overdue => isOverdue,
        _SharedStatusFilter.settled => s.isFullySettled,
      };
      final matchesQuery =
          _query.isEmpty ||
          s.title.toLowerCase().contains(_query) ||
          s.resolvedEntries.any(
            (e) => e.title.toLowerCase().contains(_query),
          ) ||
          s.participants.any(
            (p) => personName(p.personId).toLowerCase().contains(_query),
          );
      return matchesStatus && matchesQuery;
    }).toList();

    final totalPending = splits.fold(
      Decimal.zero,
      (sum, s) => sum + s.totalReceivable,
    );
    final openCount = splits.where((s) => !s.isFullySettled).length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('Shared Expenses'),
      ),
      body: Column(
        children: [
          if (isLoading)
            const SummaryStripSkeleton()
          else
            SummaryHeaderStrip(
              leftLabel: 'Shared Receivable',
              leftValue: AppFormatters.formatCurrency(
                totalPending,
                currencyCode: currency,
              ),
              leftColor: AppColors.accent,
              rightLabel: 'Open Items',
              rightValue: '$openCount of ${splits.length}',
              rightColor: AppColors.primaryAccent,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SearchField(
              hint: 'Search item or included person',
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          PillFilterBar<_SharedStatusFilter>(
            items: _SharedStatusFilter.values,
            selected: _statusFilter,
            labelBuilder: (f) => switch (f) {
              _SharedStatusFilter.open => 'Open',
              _SharedStatusFilter.overdue => 'Overdue',
              _SharedStatusFilter.settled => 'Settled',
            },
            onSelected: (f) => setState(() => _statusFilter = f),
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
                    icon: Icons.group_outlined,
                    title: 'No shared expenses',
                    subtitle:
                        'Add a room or group purchase and select who is included.',
                    actionLabel: 'Add Shared Expense',
                    onAction: () => context.push('/splits/create'),
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 84),
                      children: [
                        FlatSection(
                          children: [
                            for (final s in filtered)
                              Builder(
                                builder: (context) {
                                  final progress =
                                      s.totalAllocated > Decimal.zero
                                      ? (s.totalPaid.toDouble() /
                                                s.totalAllocated.toDouble())
                                            .clamp(0.0, 1.0)
                                      : 1.0;

                                  return InkWell(
                                    onTap: () =>
                                        context.push('/splits/${s.id}'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  s.title,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              StatusBadge(
                                                label: s.isFullySettled
                                                    ? 'Settled'
                                                    : '${s.participants.length} People',
                                                color: s.isFullySettled
                                                    ? AppColors.settled
                                                    : AppColors.accent,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${s.resolvedEntries.length} ${s.resolvedEntries.length == 1 ? 'entry' : 'entries'} • ${AppFormatters.formatCurrency(s.totalAmount, currencyCode: currency)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  child:
                                                      LinearProgressIndicator(
                                                        value: progress,
                                                        minHeight: 5,
                                                        backgroundColor:
                                                            AppColors.accent
                                                                .withValues(
                                                                  alpha: 0.12,
                                                                ),
                                                        color: s.isFullySettled
                                                            ? AppColors.settled
                                                            : AppColors.accent,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                s.isFullySettled
                                                    ? 'Settled'
                                                    : AppFormatters.formatCurrency(
                                                        s.totalReceivable,
                                                        currencyCode: currency,
                                                      ),
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: s.isFullySettled
                                                      ? AppColors.settled
                                                      : AppColors.warning,
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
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
        tooltip: 'Add Shared Expense',
        onPressed: () => context.push('/splits/create'),
      ),
    );
  }
}
