import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/repayment_record.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class RepaymentsScreen extends ConsumerStatefulWidget {
  const RepaymentsScreen({super.key});

  @override
  ConsumerState<RepaymentsScreen> createState() => _RepaymentsScreenState();
}

class _RepaymentsScreenState extends ConsumerState<RepaymentsScreen> {
  RepaymentTargetType? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repayments = ref.watch(repaymentsProvider);
    final people = ref.watch(peopleProvider);
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final isLoading = ref.watch(isInitialLoadingProvider);
    final currency = settings.currencyCode;

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? 'Unknown';

    final filtered = repayments.where((r) {
      final matchesType = _filter == null || r.targetType == _filter;
      final name = personName(r.personId).toLowerCase();
      final matchesQuery =
          _query.isEmpty ||
          name.contains(_query) ||
          r.referenceNote.toLowerCase().contains(_query);
      return matchesType && matchesQuery;
    }).toList()..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repayments'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (isLoading)
              const SummaryStripSkeleton()
            else
              SummaryHeaderStrip(
                leftLabel: 'Received',
                leftValue: AppFormatters.formatCurrency(
                  summary.totalRepaymentsReceived,
                  currencyCode: currency,
                ),
                leftColor: AppColors.lent,
                rightLabel: 'Paid Out',
                rightValue: AppFormatters.formatCurrency(
                  summary.totalRepaymentsPaid,
                  currencyCode: currency,
                ),
                rightColor: AppColors.borrowed,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SearchField(
                hint: 'Search contact or note',
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            PillFilterBar<RepaymentTargetType>(
              items: RepaymentTargetType.values,
              selected: _filter,
              labelBuilder: (t) {
                if (t == RepaymentTargetType.split) return 'Shared';
                return t.name[0].toUpperCase() + t.name.substring(1);
              },
              onSelected: (t) => setState(() => _filter = t),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isLoading
                  ? ListView(
                      padding: const EdgeInsets.only(top: 4),
                      children: const [IconListSkeleton()],
                    )
                  : filtered.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.payments_outlined,
                      title: 'No repayments yet',
                      subtitle:
                          'Record partial, full, principal-only, or interest-only payments.',
                      actionLabel: 'Add Payment',
                      onAction: () => context.push('/repayments/add'),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 84),
                      children: [
                        FlatSection(
                          dividerIndent: 60,
                          children: [
                            for (final r in filtered)
                              Builder(
                                builder: (context) {
                                  final isOut =
                                      r.targetType ==
                                      RepaymentTargetType.borrowing;
                                  final color = isOut
                                      ? AppColors.borrowed
                                      : AppColors.lent;
                                  return ListTile(
                                    dense: true,
                                    visualDensity: VisualDensity.compact,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 3,
                                    ),
                                    onTap: () => showRepaymentReceiptSheet(
                                      context,
                                      repayment: r,
                                      contactName: personName(r.personId),
                                      currencyCode: currency,
                                      dateFormat: settings.dateFormat,
                                    ),
                                    leading: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        isOut
                                            ? Icons.north_east_rounded
                                            : Icons.south_west_rounded,
                                        color: color,
                                        size: 18,
                                      ),
                                    ),
                                    title: Text(
                                      personName(r.personId),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${AppFormatters.formatDate(r.paymentDate, pattern: settings.dateFormat)} • ${r.targetType.name}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: Text(
                                      AppFormatters.formatCurrency(
                                        r.totalPaid,
                                        currencyCode: currency,
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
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
          ],
        ),
      ),
      floatingActionButton: CompactAddButton(
        tooltip: 'Add Payment',
        onPressed: () => context.push('/repayments/add'),
      ),
    );
  }
}
