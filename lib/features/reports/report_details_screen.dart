import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import 'report_exporter.dart';

class ReportDetailsScreen extends ConsumerStatefulWidget {
  const ReportDetailsScreen({super.key, required this.reportType});

  final String reportType;

  @override
  ConsumerState<ReportDetailsScreen> createState() =>
      _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends ConsumerState<ReportDetailsScreen> {
  bool _sharing = false;
  String _query = '';

  ReportData _buildReportData() {
    final summary = ref.read(dashboardSummaryProvider);
    final people = ref.read(peopleProvider);
    final lendings = ref.read(lendingProvider);
    final borrowings = ref.read(borrowingProvider);
    final splits = ref.read(splitsProvider);
    final repayments = ref.read(repaymentsProvider);
    final settings = ref.read(settingsProvider);
    final currency = settings.currencyCode;

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? 'Unknown';
    String fmt(Decimal d) =>
        AppFormatters.formatCurrency(d, currencyCode: currency);
    String fmtDate(DateTime d) =>
        AppFormatters.formatDate(d, pattern: settings.dateFormat);

    ReportData raw;
    switch (widget.reportType) {
      case 'person':
        final rows = people.map((p) {
          final lent = lendings
              .where((l) => l.personId == p.id)
              .fold(Decimal.zero, (s, l) => s + l.principalAmount);
          final bor = borrowings
              .where((b) => b.personId == p.id)
              .fold(Decimal.zero, (s, b) => s + b.principalAmount);
          final splitRem = splits.fold(Decimal.zero, (s, sp) {
            return s +
                sp.participants
                    .where((pt) => pt.personId == p.id)
                    .fold(Decimal.zero, (ps, pt) => ps + pt.remainingAmount);
          });
          return ReportRow([p.name, fmt(lent), fmt(bor), fmt(splitRem)]);
        }).toList();
        raw = ReportData(
          title: 'Person-Wise Report',
          subtitle: '${people.length} contacts',
          headers: const ['Person', 'Lent', 'Borrowed', 'Split Pending'],
          rows: rows,
          summaryPairs: [
            MapEntry('Total Contacts', '${people.length}'),
            MapEntry('Total Receivable', fmt(summary.totalReceivable)),
            MapEntry('Total Payable', fmt(summary.totalPayable)),
          ],
        );
        break;

      case 'lending':
        raw = ReportData(
          title: 'Lending Report',
          subtitle: '${lendings.length} lending records',
          headers: const [
            'Title',
            'Borrower',
            'Principal',
            'Interest',
            'Status',
          ],
          rows: lendings
              .map(
                (l) => ReportRow([
                  l.title,
                  personName(l.personId),
                  fmt(l.principalAmount),
                  fmt(l.accruedInterest()),
                  l.status.name.toUpperCase(),
                ]),
              )
              .toList(),
          summaryPairs: [
            MapEntry('Total Lent', fmt(summary.totalLentPrincipal)),
            MapEntry('Principal Receivable', fmt(summary.principalReceivable)),
            MapEntry('Interest Receivable', fmt(summary.interestReceivable)),
          ],
        );
        break;

      case 'borrowing':
        raw = ReportData(
          title: 'Borrowing Report',
          subtitle: '${borrowings.length} borrowing records',
          headers: const ['Title', 'Lender', 'Principal', 'Interest', 'Status'],
          rows: borrowings
              .map(
                (b) => ReportRow([
                  b.title,
                  personName(b.personId),
                  fmt(b.principalAmount),
                  fmt(b.accruedInterest()),
                  b.status.name.toUpperCase(),
                ]),
              )
              .toList(),
          summaryPairs: [
            MapEntry('Total Borrowed', fmt(summary.totalBorrowedPrincipal)),
            MapEntry('Principal Payable', fmt(summary.principalPayable)),
            MapEntry('Interest Payable', fmt(summary.interestPayable)),
          ],
        );
        break;

      case 'split':
        final rows = <ReportRow>[];
        var totalEntries = 0;
        for (final s in splits) {
          final entryCount = s.resolvedEntries.isNotEmpty
              ? s.resolvedEntries.length
              : 1;
          totalEntries += entryCount;
          rows.add(
            ReportRow([
              s.title,
              '$entryCount ${entryCount == 1 ? 'entry' : 'entries'}',
              '${s.participants.length} people',
              fmt(s.totalAmount),
              fmt(s.totalPaid),
              fmt(s.totalReceivable),
            ]),
          );
        }
        raw = ReportData(
          title: 'Shared Expenses Report',
          subtitle: '${splits.length} shared expenses • $totalEntries entries',
          headers: const [
            'Shared Expense',
            'Entries',
            'Split Across',
            'Total Spent',
            'Collected',
            'Pending',
          ],
          rows: rows,
          summaryPairs: [
            MapEntry('Shared Expenses', '${splits.length}'),
            MapEntry('Total Entries', '$totalEntries'),
            MapEntry('Shared Receivable', fmt(summary.splitReceivable)),
          ],
        );
        break;

      case 'interest':
        final rows = <ReportRow>[
          ...lendings.map(
            (l) => ReportRow([
              'Lending',
              '${l.title} (${personName(l.personId)})',
              '${l.interestRate}% ${l.interestType.name}',
              fmt(l.accruedInterest()),
            ]),
          ),
          ...borrowings.map(
            (b) => ReportRow([
              'Borrowing',
              '${b.title} (${personName(b.personId)})',
              '${b.interestRate}% ${b.interestType.name}',
              fmt(b.accruedInterest()),
            ]),
          ),
        ];
        raw = ReportData(
          title: 'Interest Report',
          subtitle: 'Accrued interest across loans',
          headers: const ['Side', 'Title', 'Terms', 'Accrued'],
          rows: rows,
          summaryPairs: [
            MapEntry('Interest Receivable', fmt(summary.interestReceivable)),
            MapEntry('Interest Payable', fmt(summary.interestPayable)),
          ],
        );
        break;

      case 'repayment':
        raw = ReportData(
          title: 'Repayment Report',
          subtitle: '${repayments.length} repayment entries',
          headers: const [
            'Date',
            'Contact',
            'Type',
            'Principal',
            'Interest',
            'Total',
          ],
          rows: repayments
              .map(
                (r) => ReportRow([
                  fmtDate(r.paymentDate),
                  personName(r.personId),
                  r.targetType.name,
                  fmt(r.principalPaid),
                  fmt(r.interestPaid),
                  fmt(r.totalPaid),
                ]),
              )
              .toList(),
          summaryPairs: [
            MapEntry(
              'Repayments Received',
              fmt(summary.totalRepaymentsReceived),
            ),
            MapEntry('Repayments Paid', fmt(summary.totalRepaymentsPaid)),
          ],
        );
        break;

      default:
        raw = ReportData(
          title: 'Overall Financial Report',
          subtitle: 'Complete portfolio summary',
          headers: const ['Category', 'Amount'],
          rows: [
            ReportRow([
              'Total Lent Principal',
              fmt(summary.totalLentPrincipal),
            ]),
            ReportRow([
              'Total Borrowed Principal',
              fmt(summary.totalBorrowedPrincipal),
            ]),
            ReportRow([
              'Principal Receivable',
              fmt(summary.principalReceivable),
            ]),
            ReportRow(['Principal Payable', fmt(summary.principalPayable)]),
            ReportRow(['Interest Receivable', fmt(summary.interestReceivable)]),
            ReportRow(['Interest Payable', fmt(summary.interestPayable)]),
            ReportRow(['Split Receivable', fmt(summary.splitReceivable)]),
            ReportRow([
              'Repayments Received',
              fmt(summary.totalRepaymentsReceived),
            ]),
            ReportRow(['Repayments Paid', fmt(summary.totalRepaymentsPaid)]),
          ],
          summaryPairs: [
            MapEntry('Net Position', fmt(summary.netPosition)),
            MapEntry('Overdue Items', '${summary.overdueCount}'),
            MapEntry('Due Within 14d', '${summary.upcomingDueCount}'),
          ],
        );
    }

    if (_query.isEmpty) return raw;
    final filteredRows = raw.rows
        .where((r) => r.cells.any((c) => c.toLowerCase().contains(_query)))
        .toList();
    return ReportData(
      title: raw.title,
      subtitle: '${raw.subtitle} • Filtered: "$_query"',
      headers: raw.headers,
      rows: filteredRows,
      summaryPairs: raw.summaryPairs,
    );
  }

  Future<void> _share(String format) async {
    setState(() => _sharing = true);
    try {
      final data = _buildReportData();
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

  void _showShareOptions() {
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
                'Share Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: AppColors.borrowed,
                ),
                title: const Text('Share as PDF'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share('pdf');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.image_outlined,
                  color: AppColors.primaryAccent,
                ),
                title: const Text('Share as Image'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share('image');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.text_snippet_outlined,
                  color: AppColors.lent,
                ),
                title: const Text('Share as Text'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _share('text');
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
    final data = _buildReportData();

    return Scaffold(
      appBar: AppBar(
        title: Text(data.title),
        actions: [
          IconButton(
            tooltip: 'Share Report',
            icon: _sharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined, size: 21),
            onPressed: _sharing ? null : _showShareOptions,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SearchField(
                hint: 'Search by user, split, or title...',
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            const SizedBox(height: 12),
            if (data.summaryPairs.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _ReportSummaryGrid(pairs: data.summaryPairs),
              ),
              const SizedBox(height: 14),
            ],
            if (data.rows.isEmpty)
              const EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: 'No matching records',
                subtitle: 'Try searching a different name or title.',
              )
            else
              FlatSection(
                children: [
                  for (final row in data.rows)
                    _ReportRowTile(
                      headers: data.headers,
                      cells: row.cells,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ReportSummaryGrid extends StatelessWidget {
  const _ReportSummaryGrid({required this.pairs});

  final List<MapEntry<String, String>> pairs;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        Theme.of(context).dividerTheme.color ?? Colors.grey.shade200;
    final cardColor = Theme.of(context).cardTheme.color;

    Widget buildBox(MapEntry<String, String> item) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.key,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              item.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
                color: AppColors.primary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < pairs.length; i += 2) {
      final first = pairs[i];
      final second = (i + 1 < pairs.length) ? pairs[i + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(child: buildBox(first)),
            if (second != null) ...[
              const SizedBox(width: 10),
              Expanded(child: buildBox(second)),
            ],
          ],
        ),
      );
      if (i + 2 < pairs.length) {
        rows.add(const SizedBox(height: 10));
      }
    }

    return Column(children: rows);
  }
}

class _ReportRowTile extends StatelessWidget {
  const _ReportRowTile({
    required this.headers,
    required this.cells,
  });

  final List<String> headers;
  final List<String> cells;

  Color? _statusColor(String val) {
    switch (val.trim().toUpperCase()) {
      case 'ACTIVE':
        return AppColors.info;
      case 'OVERDUE':
        return AppColors.overdue;
      case 'SETTLED':
        return AppColors.settled;
      case 'PARTIAL':
        return AppColors.warning;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) return const SizedBox.shrink();

    // 2-column summary reports (e.g. Overall Portfolio)
    if (cells.length == 2) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                cells[0],
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              cells[1],
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    final title = cells.first;
    final trailingValue = cells.last;
    final trailingHeader = headers.length == cells.length ? headers.last : '';
    final statusCol = _statusColor(trailingValue);

    final middlePairs = <MapEntry<String, String>>[];
    for (var i = 1; i < cells.length - 1; i++) {
      final h = i < headers.length ? headers[i] : '';
      middlePairs.add(MapEntry(h, cells[i]));
    }

    final metricRows = <Widget>[];
    for (var i = 0; i < middlePairs.length; i += 2) {
      final first = middlePairs[i];
      final second = (i + 1 < middlePairs.length) ? middlePairs[i + 1] : null;
      metricRows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricPair(label: first.key, value: first.value),
            ),
            if (second != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: _MetricPair(label: second.key, value: second.value),
              ),
            ] else
              const Expanded(child: SizedBox.shrink()),
          ],
        ),
      );
      if (i + 2 < middlePairs.length) {
        metricRows.add(const SizedBox(height: 8));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (statusCol != null)
                StatusBadge(label: trailingValue, color: statusCol)
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (trailingHeader.isNotEmpty)
                      Text(
                        trailingHeader,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.grey,
                        ),
                      ),
                    Text(
                      trailingValue,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (metricRows.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...metricRows,
          ],
        ],
      ),
    );
  }
}

class _MetricPair extends StatelessWidget {
  const _MetricPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
