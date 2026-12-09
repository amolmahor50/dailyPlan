import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/formatters.dart';
import '../../models/borrowing_record.dart';
import '../../models/lending_record.dart';
import '../../models/repayment_record.dart';
import '../../models/split_expense.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import '../../shared_widgets/form_fields.dart';

class AddPaymentScreen extends ConsumerStatefulWidget {
  const AddPaymentScreen({
    super.key,
    this.initialTargetType,
    this.initialTargetId,
    this.initialParticipantId,
  });

  final String? initialTargetType;
  final String? initialTargetId;
  final String? initialParticipantId;

  @override
  ConsumerState<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends ConsumerState<AddPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _principalCtrl = TextEditingController(text: '0');
  final _interestCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();

  RepaymentTargetType _targetType = RepaymentTargetType.lending;
  String? _targetId;
  String? _participantId;
  RepaymentAllocationType _allocationType = RepaymentAllocationType.combined;
  PaymentMethod _method = PaymentMethod.bankTransfer;
  DateTime _paymentDate = DateTime.now();
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _principalCtrl.dispose();
    _interestCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lendings = ref
        .watch(lendingProvider)
        .where((l) => l.status != LoanStatus.settled)
        .toList();
    final borrowings = ref
        .watch(borrowingProvider)
        .where((b) => b.status != LoanStatus.settled)
        .toList();
    final splits = ref
        .watch(splitsProvider)
        .where((s) => !s.isFullySettled)
        .toList();
    final people = ref.watch(peopleProvider);
    final settings = ref.watch(settingsProvider);

    if (!_initialized) {
      if (widget.initialTargetType == 'borrowing') {
        _targetType = RepaymentTargetType.borrowing;
      } else if (widget.initialTargetType == 'split') {
        _targetType = RepaymentTargetType.split;
      } else {
        _targetType = RepaymentTargetType.lending;
      }
      _targetId = widget.initialTargetId;
      _participantId = widget.initialParticipantId;
      _initialized = true;
    }

    if (_targetType == RepaymentTargetType.lending) {
      if (_targetId == null || !lendings.any((l) => l.id == _targetId)) {
        _targetId = lendings.isNotEmpty ? lendings.first.id : null;
      }
    } else if (_targetType == RepaymentTargetType.borrowing) {
      if (_targetId == null || !borrowings.any((b) => b.id == _targetId)) {
        _targetId = borrowings.isNotEmpty ? borrowings.first.id : null;
      }
    } else {
      if (_targetId == null || !splits.any((s) => s.id == _targetId)) {
        _targetId = splits.isNotEmpty ? splits.first.id : null;
      }
    }

    String personName(String id) =>
        people.where((p) => p.id == id).firstOrNull?.name ?? 'Unknown';

    String? resolvedPersonId;
    if (_targetType == RepaymentTargetType.lending && _targetId != null) {
      resolvedPersonId = lendings
          .where((l) => l.id == _targetId)
          .firstOrNull
          ?.personId;
    } else if (_targetType == RepaymentTargetType.borrowing &&
        _targetId != null) {
      resolvedPersonId = borrowings
          .where((b) => b.id == _targetId)
          .firstOrNull
          ?.personId;
    } else if (_targetType == RepaymentTargetType.split && _targetId != null) {
      final split = splits.where((s) => s.id == _targetId).firstOrNull;
      final openParticipants =
          split?.participants.where((p) => !p.isSettled).toList() ?? [];
      if (_participantId == null ||
          !openParticipants.any((p) => p.id == _participantId)) {
        _participantId = openParticipants.isNotEmpty
            ? openParticipants.first.id
            : null;
      }
      resolvedPersonId = openParticipants
          .where((p) => p.id == _participantId)
          .firstOrNull
          ?.personId;
    }

    final principalVal = _allocationType == RepaymentAllocationType.interestOnly
        ? Decimal.zero
        : DecimalUtils.parse(_principalCtrl.text);
    final interestVal =
        (_allocationType == RepaymentAllocationType.principalOnly ||
            _targetType == RepaymentTargetType.split)
        ? Decimal.zero
        : DecimalUtils.parse(_interestCtrl.text);
    final totalVal = principalVal + interestVal;

    final selectedLending = lendings
        .where((l) => l.id == _targetId)
        .firstOrNull;
    final selectedBorrowing = borrowings
        .where((b) => b.id == _targetId)
        .firstOrNull;
    final selectedSplit = splits.where((s) => s.id == _targetId).firstOrNull;
    final openSplitParticipants =
        selectedSplit?.participants.where((p) => !p.isSettled).toList() ?? [];
    final selectedParticipant = openSplitParticipants
        .where((p) => p.id == _participantId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Payment')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              const Text(
                'Payment Target',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              LedgerSegmentedBar<RepaymentTargetType>(
                items: RepaymentTargetType.values,
                selected: _targetType,
                labelBuilder: (t) {
                  if (t == RepaymentTargetType.split) return 'Shared';
                  return t.name[0].toUpperCase() + t.name.substring(1);
                },
                onSelected: (t) => setState(() {
                  _targetType = t;
                  _targetId = null;
                  _participantId = null;
                }),
              ),
              const SizedBox(height: 16),
              if (_targetType == RepaymentTargetType.lending)
                LedgerDropdown<LendingRecord>(
                  label: 'Select Lending *',
                  items: lendings,
                  value: selectedLending,
                  itemLabel: (l) => l.title,
                  itemSubtitle: (l) =>
                      '${personName(l.personId)} • ${AppFormatters.formatCurrency(l.principalAmount, currencyCode: settings.currencyCode)}',
                  onChanged: (l) => setState(() => _targetId = l?.id),
                  validator: (l) =>
                      l == null ? 'Select a lending record' : null,
                )
              else if (_targetType == RepaymentTargetType.borrowing)
                LedgerDropdown<BorrowingRecord>(
                  label: 'Select Borrowing *',
                  items: borrowings,
                  value: selectedBorrowing,
                  itemLabel: (b) => b.title,
                  itemSubtitle: (b) =>
                      '${personName(b.personId)} • ${AppFormatters.formatCurrency(b.principalAmount, currencyCode: settings.currencyCode)}',
                  onChanged: (b) => setState(() => _targetId = b?.id),
                  validator: (b) =>
                      b == null ? 'Select a borrowing record' : null,
                )
              else ...[
                LedgerDropdown<SplitExpense>(
                  label: 'Select Shared Expense *',
                  items: splits,
                  value: selectedSplit,
                  itemLabel: (s) => s.title,
                  itemSubtitle: (s) =>
                      'Remaining ${AppFormatters.formatCurrency(s.totalReceivable, currencyCode: settings.currencyCode)}',
                  onChanged: (s) => setState(() {
                    _targetId = s?.id;
                    _participantId = null;
                  }),
                  validator: (s) =>
                      s == null ? 'Select a shared expense' : null,
                ),
                const SizedBox(height: 16),
                if (selectedSplit != null)
                  LedgerDropdown<SplitParticipant>(
                    label: 'Select Participant *',
                    items: openSplitParticipants,
                    value: selectedParticipant,
                    itemLabel: (p) => personName(p.personId),
                    itemSubtitle: (p) =>
                        'Remaining ${AppFormatters.formatCurrency(p.remainingAmount, currencyCode: settings.currencyCode)}',
                    onChanged: (p) => setState(() => _participantId = p?.id),
                    validator: (p) => p == null ? 'Select a participant' : null,
                  ),
              ],
              if (_targetType != RepaymentTargetType.split) ...[
                const SizedBox(height: 16),
                LedgerDropdown<RepaymentAllocationType>(
                  label: 'Allocation Type',
                  items: RepaymentAllocationType.values,
                  value: _allocationType,
                  itemLabel: (a) => a.name,
                  onChanged: (v) {
                    if (v != null) setState(() => _allocationType = v);
                  },
                ),
              ],
              const SizedBox(height: 16),
              if (_targetType == RepaymentTargetType.split ||
                  _allocationType != RepaymentAllocationType.interestOnly)
                LedgerTextField(
                  label: _targetType == RepaymentTargetType.split
                      ? 'Amount Paid (${settings.currencyCode})'
                      : 'Principal Paid (${settings.currencyCode})',
                  hint: '0.00',
                  controller: _principalCtrl,
                  isNumeric: true,
                  isCurrency: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              if (_allocationType != RepaymentAllocationType.principalOnly &&
                  _targetType != RepaymentTargetType.split) ...[
                const SizedBox(height: 16),
                LedgerTextField(
                  label: 'Interest Paid (${settings.currencyCode})',
                  hint: '0.00',
                  controller: _interestCtrl,
                  isNumeric: true,
                  isCurrency: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: LedgerDropdown<PaymentMethod>(
                      label: 'Method',
                      items: PaymentMethod.values,
                      value: _method,
                      itemLabel: (m) => m.name,
                      onChanged: (v) {
                        if (v != null) setState(() => _method = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LedgerDateField(
                      label: 'Payment Date',
                      formattedDate: AppFormatters.formatDate(
                        _paymentDate,
                        pattern: settings.dateFormat,
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _paymentDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (d != null) setState(() => _paymentDate = d);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LedgerTextField(
                label: 'Reference Note',
                hint: 'e.g. Bank transfer ref #4092',
                controller: _noteCtrl,
              ),
              const SizedBox(height: 18),
              LedgerCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: KeyValueRow(
                  label: 'Total Payment',
                  value: AppFormatters.formatCurrency(
                    totalVal,
                    currencyCode: settings.currencyCode,
                  ),
                  bold: true,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    (totalVal <= Decimal.zero ||
                        resolvedPersonId == null ||
                        _isSaving)
                    ? null
                    : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        setState(() => _isSaving = true);
                        await Future<void>.delayed(
                          const Duration(milliseconds: 220),
                        );
                        final repayment = RepaymentRecord(
                          id: const Uuid().v4(),
                          targetType: _targetType,
                          targetId: _targetId!,
                          personId: resolvedPersonId!,
                          participantId: _participantId,
                          principalPaid: principalVal,
                          interestPaid: _targetType == RepaymentTargetType.split
                              ? Decimal.zero
                              : interestVal,
                          totalPaid: totalVal,
                          allocationType:
                              _targetType == RepaymentTargetType.split
                              ? RepaymentAllocationType.principalOnly
                              : _allocationType,
                          paymentMethod: _method,
                          paymentDate: _paymentDate,
                          referenceNote: _noteCtrl.text.trim(),
                          createdAt: DateTime.now(),
                        );
                        await ref
                            .read(repaymentsProvider.notifier)
                            .addRepayment(repayment);
                        if (mounted) setState(() => _isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Payment recorded')),
                          );
                          context.pop();
                        }
                      },
                child: _isSaving
                    ? const LoadingSpinner(size: 18, color: Colors.white)
                    : const Text('Record Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
