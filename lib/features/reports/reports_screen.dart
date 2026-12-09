import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final isLoading = ref.watch(isInitialLoadingProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    final items = [
      (
        'overall',
        'Overall Portfolio',
        'Net position, principal & interest',
        Icons.analytics_outlined,
        AppColors.primaryAccent,
      ),
      (
        'person',
        'Person-Wise Summary',
        'Balances grouped by contact',
        Icons.people_outline_rounded,
        AppColors.info,
      ),
      (
        'lending',
        'Lending Report',
        'Active, partial & settled loans',
        Icons.north_east_rounded,
        AppColors.lent,
      ),
      (
        'borrowing',
        'Borrowing Report',
        'Payable obligations & interest',
        Icons.south_west_rounded,
        AppColors.borrowed,
      ),
      (
        'split',
        'Shared Expenses Report',
        'Room & group expenses & settlements',
        Icons.group_outlined,
        AppColors.accent,
      ),
      (
        'interest',
        'Interest Report',
        'Accrued receivable vs payable',
        Icons.percent_rounded,
        AppColors.warning,
      ),
      (
        'repayment',
        'Repayment History',
        'Principal & interest payments',
        Icons.receipt_long_outlined,
        AppColors.settled,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: SafeArea(
        top: false,
        child: isLoading
            ? ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: const [
                  SummaryStripSkeleton(),
                  SizedBox(height: 14),
                  IconListSkeleton(itemCount: 7),
                ],
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  SummaryHeaderStrip(
                    leftLabel: 'Net Position',
                    leftValue: AppFormatters.formatCurrency(
                      summary.netPosition,
                      currencyCode: currency,
                      showSign: true,
                    ),
                    leftColor: AppColors.primaryAccent,
                    rightLabel: 'Direct Share',
                    rightValue: 'PDF, Image & Text',
                    rightColor: AppColors.lent,
                  ),
                  const SizedBox(height: 14),
                  FlatSection(
                    dividerIndent: 60,
                    children: [
                      for (final item in items)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          onTap: () => context.push('/reports/${item.$1}'),
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: item.$5.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.$4, color: item.$5, size: 19),
                          ),
                          title: Text(
                            item.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                          subtitle: Text(
                            item.$3,
                            style: const TextStyle(fontSize: 12),
                          ),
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
