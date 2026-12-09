import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/ledger_transaction.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _query = '';
  TransactionKind? _kindFilter;

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(ledgerTransactionsProvider);
    final settings = ref.watch(settingsProvider);
    final isLoading = ref.watch(isInitialLoadingProvider);
    final currency = settings.currencyCode;

    final filtered = transactions.where((tx) {
      final matchesKind = _kindFilter == null || tx.kind == _kindFilter;
      final matchesQuery =
          _query.isEmpty ||
          tx.title.toLowerCase().contains(_query) ||
          tx.personName.toLowerCase().contains(_query) ||
          tx.statusLabel.toLowerCase().contains(_query);
      return matchesKind && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: SearchField(
                hint: 'Search title, contact, or status',
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            PillFilterBar<TransactionKind>(
              items: TransactionKind.values,
              selected: _kindFilter,
              labelBuilder: (k) {
                switch (k) {
                  case TransactionKind.lent:
                    return 'Lent';
                  case TransactionKind.borrowed:
                    return 'Borrowed';
                  case TransactionKind.repaymentReceived:
                    return 'Repaid In';
                  case TransactionKind.repaymentPaid:
                    return 'Repaid Out';
                  case TransactionKind.splitCreated:
                    return 'Shared';
                  case TransactionKind.splitPaymentReceived:
                    return 'Shared Paid';
                }
              },
              onSelected: (k) => setState(() => _kindFilter = k),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isLoading
                  ? ListView(
                      padding: const EdgeInsets.only(top: 4),
                      children: const [IconListSkeleton()],
                    )
                  : filtered.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No matching entries',
                      subtitle: 'Try clearing your search or filter.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        FlatSection(
                          dividerIndent: 60,
                          children: [
                            for (final tx in filtered)
                              Builder(
                                builder: (context) {
                                  final color = tx.isInflow
                                      ? AppColors.lent
                                      : AppColors.borrowed;
                                  return ListTile(
                                    dense: true,
                                    visualDensity: VisualDensity.compact,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 3,
                                    ),
                                    onTap: () {
                                      switch (tx.kind) {
                                        case TransactionKind.lent:
                                          context.push(
                                            '/lending/${tx.referenceId}',
                                          );
                                          break;
                                        case TransactionKind.borrowed:
                                          context.push(
                                            '/borrowing/${tx.referenceId}',
                                          );
                                          break;
                                        case TransactionKind.splitCreated:
                                          context.push(
                                            '/splits/${tx.referenceId}',
                                          );
                                          break;
                                        case TransactionKind.repaymentReceived:
                                        case TransactionKind.repaymentPaid:
                                        case TransactionKind
                                            .splitPaymentReceived:
                                          final rep = ref
                                              .read(repaymentsProvider)
                                              .where(
                                                (r) => r.id == tx.referenceId,
                                              )
                                              .firstOrNull;
                                          if (rep != null) {
                                            showRepaymentReceiptSheet(
                                              context,
                                              repayment: rep,
                                              contactName: tx.personName,
                                              currencyCode: currency,
                                              dateFormat: settings.dateFormat,
                                            );
                                          }
                                          break;
                                      }
                                    },
                                    leading: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        tx.isInflow
                                            ? Icons.south_west_rounded
                                            : Icons.north_east_rounded,
                                        color: color,
                                        size: 18,
                                      ),
                                    ),
                                    title: Text(
                                      tx.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${tx.personName} • ${AppFormatters.formatDate(tx.date, pattern: settings.dateFormat)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          AppFormatters.formatCurrency(
                                            tx.totalAmount,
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
                                        Text(
                                          tx.statusLabel,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: tx.isOverdue
                                                ? AppColors.overdue
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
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
    );
  }
}
