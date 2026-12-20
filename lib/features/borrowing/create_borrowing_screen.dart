import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/formatters.dart';
import '../../models/borrowing_record.dart';
import '../../models/lending_record.dart';
import '../../models/person.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import '../../shared_widgets/contact_picker_helper.dart';
import '../../shared_widgets/form_fields.dart';

class CreateBorrowingScreen extends ConsumerStatefulWidget {
  const CreateBorrowingScreen({
    super.key,
    this.initialPersonId,
    this.editId,
  });

  final String? initialPersonId;
  final String? editId;

  @override
  ConsumerState<CreateBorrowingScreen> createState() =>
      _CreateBorrowingScreenState();
}

class _CreateBorrowingScreenState extends ConsumerState<CreateBorrowingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _principalCtrl = TextEditingController();
  final _rateCtrl = TextEditingController(text: '8.0');
  final _notesCtrl = TextEditingController();

  String? _personId;
  bool _withInterest = false;
  InterestType _interestType = InterestType.simple;
  InterestFrequency _frequency = InterestFrequency.yearly;
  DateTime _startDate = DateTime.now();
  DateTime? _dueDate;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _principalCtrl.dispose();
    _rateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Decimal get _estimatedInterest {
    if (!_withInterest) return Decimal.zero;
    final principal = DecimalUtils.parse(_principalCtrl.text);
    final rate = DecimalUtils.parse(_rateCtrl.text);
    final days = (_dueDate ?? _startDate.add(const Duration(days: 30)))
        .difference(_startDate)
        .inDays
        .clamp(0, 36500);
    return DecimalUtils.calculateInterest(
      principal: principal,
      ratePercent: rate,
      type: _interestType,
      frequency: _frequency,
      durationDays: days,
    );
  }

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(peopleProvider);
    final settings = ref.watch(settingsProvider);
    final isEdit = widget.editId != null;
    final existing = isEdit
        ? ref
              .watch(borrowingProvider)
              .where((b) => b.id == widget.editId)
              .firstOrNull
        : null;

    if (!_initialized) {
      if (isEdit && existing != null) {
        _titleCtrl.text = existing.title;
        _principalCtrl.text = AppFormatters.formatIndianNumberString(
          existing.principalAmount.toString(),
        );
        _rateCtrl.text = existing.interestRate.toString();
        _notesCtrl.text = existing.notes;
        _personId = existing.personId;
        _withInterest = existing.interestType != InterestType.none;
        _interestType = existing.interestType == InterestType.none
            ? InterestType.simple
            : existing.interestType;
        _frequency = existing.interestFrequency;
        _startDate = existing.startDate;
        _dueDate = existing.dueDate;
      } else {
        _personId =
            widget.initialPersonId ??
            (people.isNotEmpty ? people.first.id : null);
      }
      _initialized = true;
    }

    final selectedPerson = people.where((p) => p.id == _personId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Borrowing' : 'New Borrowing'),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: LedgerDropdown<Person>(
                      label: 'Lender (Contact) *',
                      items: people,
                      value: selectedPerson,
                      searchable: true,
                      itemLabel: (p) => p.name,
                      itemSubtitle: (p) => p.phone,
                      itemLeading: (p) => PersonAvatar(person: p, radius: 14),
                      onChanged: (p) => setState(() => _personId = p?.id),
                      validator: (p) => p == null ? 'Select a lender' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Import from Phone Contacts',
                    child: InkWell(
                      onTap: () async {
                        final imported = await importSystemContact(
                          context,
                          ref,
                        );
                        if (imported != null && mounted) {
                          setState(() => _personId = imported.id);
                        }
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.contacts_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LedgerTextField(
                label: 'Purpose / Title *',
                hint: 'e.g. Studio Equipment Lease',
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 14),
              LedgerTextField(
                label: 'Principal Amount (${settings.currencyCode}) *',
                hint: '0.00',
                controller: _principalCtrl,
                isNumeric: true,
                isCurrency: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final d = DecimalUtils.parse(v ?? '');
                  if (d <= Decimal.zero) {
                    return 'Enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Borrowing Type',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              LedgerSegmentedBar<bool>(
                items: const [false, true],
                selected: _withInterest,
                labelBuilder: (v) =>
                    v ? 'With Interest' : 'Udhar (No Interest)',
                onSelected: (v) => setState(() => _withInterest = v),
              ),
              if (_withInterest) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: LedgerDropdown<InterestType>(
                        label: 'Interest Type *',
                        items: const [
                          InterestType.simple,
                          InterestType.compound,
                        ],
                        value: _interestType,
                        itemLabel: (t) =>
                            t.name[0].toUpperCase() + t.name.substring(1),
                        onChanged: (v) {
                          if (v != null) setState(() => _interestType = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LedgerDropdown<InterestFrequency>(
                        label: 'Basis *',
                        items: InterestFrequency.values,
                        value: _frequency,
                        itemLabel: (f) =>
                            f.name[0].toUpperCase() + f.name.substring(1),
                        onChanged: (v) {
                          if (v != null) setState(() => _frequency = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LedgerTextField(
                  label: 'Interest Rate (%) *',
                  hint: '8.0',
                  controller: _rateCtrl,
                  isNumeric: true,
                  suffixText: '%',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    final d = DecimalUtils.parse(v ?? '');
                    if (d <= Decimal.zero) return 'Enter a positive rate';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: LedgerDateField(
                      label: 'Start Date *',
                      formattedDate: AppFormatters.formatDate(
                        _startDate,
                        pattern: settings.dateFormat,
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) setState(() => _startDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LedgerDateField(
                      label: 'Due Date (Optional)',
                      formattedDate: _dueDate != null
                          ? AppFormatters.formatDate(
                              _dueDate!,
                              pattern: settings.dateFormat,
                            )
                          : 'Optional',
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate:
                              _dueDate ??
                              _startDate.add(const Duration(days: 30)),
                          firstDate: _startDate,
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) setState(() => _dueDate = picked);
                      },
                    ),
                  ),
                ],
              ),
              if (_withInterest) ...[
                const SizedBox(height: 14),
                LedgerCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: AppColors.borrowed.withValues(alpha: 0.06),
                  child: KeyValueRow(
                    label: 'Estimated Interest Payable',
                    value: AppFormatters.formatCurrency(
                      _estimatedInterest,
                      currencyCode: settings.currencyCode,
                    ),
                    valueColor: AppColors.borrowed,
                    bold: true,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              LedgerTextField(
                label: 'Notes',
                hint: 'Optional agreement notes',
                controller: _notesCtrl,
                maxLines: 3,
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        setState(() => _isSaving = true);
                        await Future<void>.delayed(
                          const Duration(milliseconds: 220),
                        );
                        final record = BorrowingRecord(
                          id: existing?.id ?? const Uuid().v4(),
                          personId: _personId!,
                          title: _titleCtrl.text.trim(),
                          principalAmount: DecimalUtils.parse(
                            _principalCtrl.text,
                          ),
                          interestRate: _withInterest
                              ? DecimalUtils.parse(_rateCtrl.text)
                              : Decimal.zero,
                          interestType: _withInterest
                              ? _interestType
                              : InterestType.none,
                          interestFrequency: _frequency,
                          startDate: _startDate,
                          dueDate: _dueDate,
                          status: existing?.status ?? LoanStatus.active,
                          notes: _notesCtrl.text.trim(),
                          createdAt: existing?.createdAt ?? DateTime.now(),
                        );
                        if (isEdit && existing != null) {
                          await ref
                              .read(borrowingProvider.notifier)
                              .update(record);
                        } else {
                          await ref
                              .read(borrowingProvider.notifier)
                              .add(record);
                        }
                        if (mounted) setState(() => _isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdit
                                    ? 'Borrowing record updated'
                                    : 'Borrowing record created',
                              ),
                            ),
                          );
                          context.pop();
                        }
                      },
                child: _isSaving
                    ? const LoadingSpinner(size: 18, color: Colors.white)
                    : Text(isEdit ? 'Save Borrowing' : 'Create Borrowing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
