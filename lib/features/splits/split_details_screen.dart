import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/split_expense.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import '../reports/report_exporter.dart';

class SplitDetailsScreen extends ConsumerStatefulWidget {
  const SplitDetailsScreen({super.key, required this.splitId});

  final String splitId;

  @override
  ConsumerState<SplitDetailsScreen> createState() => _SplitDetailsScreenState();
}

class _SplitDetailsScreenState extends ConsumerState<SplitDetailsScreen> {
  bool _sharing = false;

  ReportData _buildShareData(
    SplitExpense split,
    String Function(String id) personName,
    String currency,
  ) {
    String fmt(dynamic d) =>
        AppFormatters.formatCurrency(d, currencyCode: currency);

    final rows = <ReportRow>[
      for (final p in split.participants)
        ReportRow([
          personName(p.personId),
          fmt(p.allocatedAmount),
          '${p.percentage}%',
          fmt(p.paidAmount),
          p.isSettled ? 'Settled' : fmt(p.remainingAmount),
        ]),
    ];

    return ReportData(
      title: split.title,
      subtitle:
          '${split.resolvedEntries.length} ${split.resolvedEntries.length == 1 ? 'entry' : 'entries'} • ${split.participants.length} participants',
      headers: const ['Participant', 'Share', '%', 'Paid', 'Remaining'],
      rows: rows,
      summaryPairs: [
        MapEntry('Total Expense', fmt(split.totalAmount)),
        MapEntry('Your Share', fmt(split.retainedAmount)),
        MapEntry('Collected', fmt(split.totalPaid)),
        MapEntry('Pending Receivable', fmt(split.totalReceivable)),
      ],
    );
  }

  Future<void> _share(
    SplitExpense split,
    String Function(String id) personName,
    String currency, {
    required String format,
  }) async {
    setState(() => _sharing = true);
    try {
      final data = _buildShareData(split, personName, currency);
      if (format == 'text') {
        await ReportExporter.shareText(data);
      } else {
        final file = format == 'pdf'
            ? await ReportExporter.generatePdf(data)
            : await ReportExporter.generateImage(data);
        await ReportExporter.shareFile(file, data.title);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to share: $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _deleteEntry(SplitExpense split, SplitEntry target) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Entry?',
      message: 'Remove "${target.title}" from "${split.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !mounted) return;

    final remaining = split.resolvedEntries
        .where((e) => e.id != target.id)
        .toList();
    if (remaining.isEmpty) return;

    final existingByPerson = {
      for (final p in split.participants) p.personId: p,
    };
    var totalAmount = Decimal.zero;
    var retainedAmount = Decimal.zero;
    final allocatedByPerson = <String, Decimal>{};

    for (final entry in remaining) {
      totalAmount += entry.amount;
      retainedAmount += entry.retainedAmount;
      for (final item in entry.participantShares.entries) {
        allocatedByPerson[item.key] =
            (allocatedByPerson[item.key] ?? Decimal.zero) + item.value;
      }
    }

    for (final p in split.participants) {
      if (p.paidAmount > Decimal.zero &&
          !allocatedByPerson.containsKey(p.personId)) {
        allocatedByPerson[p.personId] = Decimal.zero;
      }
    }

    final totalAllocated = allocatedByPerson.values.fold(
      Decimal.zero,
      (sum, v) => sum + v,
    );

    final participants = allocatedByPerson.entries.map((entry) {
      final old = existingByPerson[entry.key];
      final pct = totalAllocated > Decimal.zero
          ? Decimal.parse(
              ((entry.value.toDouble() / totalAllocated.toDouble()) * 100)
                  .toStringAsFixed(2),
            )
          : Decimal.zero;
      return SplitParticipant(
        id: old?.id ?? const Uuid().v4(),
        splitId: split.id,
        personId: entry.key,
        allocatedAmount: entry.value,
        percentage: pct,
        paidAmount: old?.paidAmount ?? Decimal.zero,
        notes: old?.notes ?? '',
      );
    }).toList();

    final updated = split.copyWith(
      totalAmount: totalAmount,
      retainedAmount: retainedAmount,
      participants: participants,
      entries: remaining,
    );
    await ref.read(splitsProvider.notifier).update(updated);
  }

  void _showShareOptions(
    SplitExpense split,
    String Function(String id) personName,
    String currency,
  ) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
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
              const SizedBox(height: 14),
              const Text(
                'Share Expense',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf_outlined,
                    color: AppColors.borrowed),
                title: const Text('Share as PDF'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share(split, personName, currency, format: 'pdf');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.image_outlined,
                    color: AppColors.primaryAccent),
                title: const Text('Share as Image'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share(split, personName, currency, format: 'image');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.text_snippet_outlined,
                    color: AppColors.lent),
                title: const Text('Share as Text'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share(split, personName, currency, format: 'text');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final split = ref
        .watch(splitsProvider)
        .where((s) => s.id == widget.splitId)
        .firstOrNull;
    if (split == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Split Details')),
        body: const EmptyStateWidget(
          icon: Icons.call_split_outlined,
          title: 'Split not found',
          subtitle: 'This split may have been deleted.',
        ),
      );
    }

    final people = ref.watch(peopleProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? 'Unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Expense'),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: _sharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined, size: 21),
            onPressed: _sharing
                ? null
                : () => _showShareOptions(split, personName, currency),
          ),
          if (!split.isFullySettled)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined, size: 21),
              onPressed: () => context.push('/splits/${split.id}/edit'),
            ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, size: 21),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: 'Delete Split?',
                message: 'Delete "${split.title}" from your ledger?',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
              if (ok && context.mounted) {
                await ref.read(splitsProvider.notifier).delete(split.id);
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
                              split.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusBadge(
                            label: split.isFullySettled ? 'Settled' : 'Open',
                            color: split.isFullySettled
                                ? AppColors.settled
                                : AppColors.accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      KeyValueRow(
                        label: 'Entries',
                        value:
                            '${split.resolvedEntries.length} ${split.resolvedEntries.length == 1 ? 'entry' : 'entries'}',
                      ),
                      KeyValueRow(
                        label: 'Total Expense',
                        value: AppFormatters.formatCurrency(split.totalAmount,
                            currencyCode: currency),
                      ),
                      KeyValueRow(
                        label: 'Retained (Your Share)',
                        value: AppFormatters.formatCurrency(
                            split.retainedAmount,
                            currencyCode: currency),
                      ),
                      KeyValueRow(
                        label: 'Allocated to Others',
                        value: AppFormatters.formatCurrency(
                            split.totalAllocated,
                            currencyCode: currency),
                      ),
                      KeyValueRow(
                        label: 'Collected So Far',
                        value: AppFormatters.formatCurrency(split.totalPaid,
                            currencyCode: currency),
                        valueColor: AppColors.lent,
                      ),
                      const Divider(height: 16),
                      KeyValueRow(
                        label: 'Remaining Receivable',
                        value: AppFormatters.formatCurrency(
                            split.totalReceivable,
                            currencyCode: currency),
                        bold: true,
                        valueColor: split.isFullySettled
                            ? AppColors.settled
                            : AppColors.warning,
                      ),
                      if (split.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(split.notes,
                            style: const TextStyle(
                                fontSize: 12.5, color: Colors.grey)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (!split.isFullySettled) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.push('/splits/${split.id}/add-entry'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Entry to This Shared Expense'),
                ),
              ),
            ],
            if (split.resolvedEntries.isNotEmpty) ...[
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Entries (${split.resolvedEntries.length})',
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              const SizedBox(height: 8),
              FlatSection(
                children: [
                  for (final e in split.resolvedEntries)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${AppFormatters.formatDate(e.date)} • ${e.splitMethod.name.toUpperCase()}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(e.amount,
                                currencyCode: currency),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (!split.isFullySettled) ...[
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Edit entry',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              onPressed: () => context.push(
                                '/splits/${split.id}/edit-entry/${e.id}',
                              ),
                            ),
                            if (split.resolvedEntries.length > 1)
                              IconButton(
                                tooltip: 'Delete entry',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 17,
                                  color: AppColors.overdue,
                                ),
                                onPressed: () => _deleteEntry(split, e),
                              ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Participants',
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
            const SizedBox(height: 8),
          GroupedCard(
            children: [
              for (final p in split.participants)
                Builder(
                  builder: (context) {
                    final ratio = p.allocatedAmount.toDouble() > 0
                        ? (p.paidAmount.toDouble() /
                                p.allocatedAmount.toDouble())
                            .clamp(0.0, 1.0)
                        : 1.0;
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  personName(p.personId),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (p.isSettled)
                                const StatusBadge(
                                  label: 'Settled',
                                  color: AppColors.settled,
                                )
                              else
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 2),
                                    minimumSize: const Size(0, 28),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => context.push(
                                    '/repayments/add?targetType=split&targetId=${split.id}&participantId=${p.id}',
                                  ),
                                  child: const Text(
                                    'Settle',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Share ${AppFormatters.formatCurrency(p.allocatedAmount, currencyCode: currency)} (${p.percentage}%) • Paid ${AppFormatters.formatCurrency(p.paidAmount, currencyCode: currency)}',
                            style: const TextStyle(
                                fontSize: 12.5, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 5,
                              backgroundColor:
                                  AppColors.accent.withValues(alpha: 0.12),
                              color: p.isSettled
                                  ? AppColors.settled
                                  : AppColors.accent,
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
    );
  }
}
