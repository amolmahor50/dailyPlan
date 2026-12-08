import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/formatters.dart';
import '../../models/split_expense.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import '../../shared_widgets/contact_picker_helper.dart';
import '../../shared_widgets/form_fields.dart';

class CreateSplitScreen extends ConsumerStatefulWidget {
  const CreateSplitScreen({
    super.key,
    this.editId,
    this.addEntryToSplitId,
    this.editEntrySplitId,
    this.editEntryId,
  });

  final String? editId;
  final String? addEntryToSplitId;
  final String? editEntrySplitId;
  final String? editEntryId;

  @override
  ConsumerState<CreateSplitScreen> createState() => _CreateSplitScreenState();
}

class _CreateSplitScreenState extends ConsumerState<CreateSplitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _entryTitleCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  SplitMethod _method = SplitMethod.equal;
  bool _includeMe = true;
  DateTime _date = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 14));
  bool _initialized = false;
  bool _isSaving = false;

  final Set<String> _selectedPersonIds = {};
  final Map<String, TextEditingController> _allocationCtrls = {};
  final List<SplitEntry> _entries = [];

  bool get _isAddEntryMode => widget.addEntryToSplitId != null;
  bool get _isEditEntryMode =>
      widget.editEntrySplitId != null && widget.editEntryId != null;
  bool get _isSingleEntryTargetMode => _isAddEntryMode || _isEditEntryMode;
  bool get _isEditMode =>
      widget.editId != null && !_isAddEntryMode && !_isEditEntryMode;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _entryTitleCtrl.dispose();
    _totalCtrl.dispose();
    _notesCtrl.dispose();
    for (final c in _allocationCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrlFor(String personId) {
    return _allocationCtrls.putIfAbsent(
      personId,
      () => TextEditingController(text: '0'),
    );
  }

  Decimal get _entryAmount => DecimalUtils.parse(_totalCtrl.text);

  bool get _hasDraftEntryInput =>
      _entryTitleCtrl.text.trim().isNotEmpty || _entryAmount > Decimal.zero;

  /// Automatically calculates your own share when [_includeMe] is enabled.
  Decimal get _yourShare {
    if (!_includeMe || _entryAmount <= Decimal.zero) return Decimal.zero;
    if (_method == SplitMethod.equal) {
      final totalPeople = _selectedPersonIds.length + 1;
      final shares = DecimalUtils.splitEqually(
        totalAmount: _entryAmount,
        participantCount: totalPeople,
      );
      return shares.last;
    } else {
      var others = Decimal.zero;
      for (final id in _selectedPersonIds) {
        others += DecimalUtils.parse(_ctrlFor(id).text);
      }
      final rem = _entryAmount - others;
      return rem < Decimal.zero ? Decimal.zero : rem;
    }
  }

  String? _entryValidationError({required bool allowEmptyIfHasEntries}) {
    if (allowEmptyIfHasEntries && _entries.isNotEmpty && !_hasDraftEntryInput) {
      return null;
    }
    if (_entryAmount <= Decimal.zero) {
      return 'Entry amount must be greater than zero.';
    }
    if (_selectedPersonIds.isEmpty) {
      return 'Select at least 1 person to share with.';
    }
    if (_method == SplitMethod.custom) {
      var sum = Decimal.zero;
      for (final id in _selectedPersonIds) {
        sum += DecimalUtils.parse(_ctrlFor(id).text);
      }
      if (!_includeMe && (sum - _entryAmount).abs() > Decimal.parse('0.01')) {
        return 'Amounts (${sum.toStringAsFixed(2)}) must equal ${_entryAmount.toStringAsFixed(2)}.';
      }
      if (_includeMe && sum > _entryAmount) {
        return 'Others\' total cannot exceed ${_entryAmount.toStringAsFixed(2)}.';
      }
    }
    return null;
  }

  SplitEntry _buildCurrentEntry({
    String? entryId,
    required String fallbackTitle,
  }) {
    final ids = _selectedPersonIds.toList();
    final Map<String, Decimal> shares = {};

    if (_method == SplitMethod.equal) {
      final splitShares = DecimalUtils.splitEqually(
        totalAmount: _entryAmount,
        participantCount: _includeMe ? ids.length + 1 : ids.length,
      );
      for (var i = 0; i < ids.length; i++) {
        shares[ids[i]] = splitShares[i];
      }
    } else {
      for (final id in ids) {
        shares[id] = DecimalUtils.parse(_ctrlFor(id).text);
      }
    }

    final title = _entryTitleCtrl.text.trim().isEmpty
        ? fallbackTitle
        : _entryTitleCtrl.text.trim();

    return SplitEntry(
      id: entryId ?? const Uuid().v4(),
      title: title,
      amount: _entryAmount,
      retainedAmount: _yourShare,
      splitMethod: _method,
      date: _date,
      participantShares: shares,
    );
  }

  SplitExpense _rebuildSplitFromEntries({
    required String splitId,
    required String title,
    required DateTime date,
    required DateTime dueDate,
    required String notes,
    required DateTime createdAt,
    required List<SplitEntry> entries,
    List<SplitParticipant> existingParticipants = const [],
  }) {
    final existingByPerson = {
      for (final p in existingParticipants) p.personId: p,
    };

    var totalAmount = Decimal.zero;
    var retainedAmount = Decimal.zero;
    final allocatedByPerson = <String, Decimal>{};

    for (final entry in entries) {
      totalAmount += entry.amount;
      retainedAmount += entry.retainedAmount;
      for (final item in entry.participantShares.entries) {
        allocatedByPerson[item.key] =
            (allocatedByPerson[item.key] ?? Decimal.zero) + item.value;
      }
    }

    // Preserve any participant who already has payments recorded.
    for (final p in existingParticipants) {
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
        splitId: splitId,
        personId: entry.key,
        allocatedAmount: entry.value,
        percentage: pct,
        paidAmount: old?.paidAmount ?? Decimal.zero,
        notes: old?.notes ?? '',
      );
    }).toList();

    return SplitExpense(
      id: splitId,
      title: title,
      totalAmount: totalAmount,
      retainedAmount: retainedAmount,
      splitMethod: entries.length == 1
          ? entries.first.splitMethod
          : SplitMethod.custom,
      date: date,
      dueDate: dueDate,
      participants: participants,
      entries: entries,
      notes: notes,
      createdAt: createdAt,
    );
  }

  void _queueCurrentEntry() {
    final err = _entryValidationError(allowEmptyIfHasEntries: false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }
    if (_entryTitleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title for this entry.')),
      );
      return;
    }

    final entry = _buildCurrentEntry(
      fallbackTitle: 'Entry ${_entries.length + 1}',
    );
    setState(() {
      _entries.add(entry);
      _entryTitleCtrl.clear();
      _totalCtrl.clear();
      for (final c in _allocationCtrls.values) {
        c.text = '0';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(peopleProvider);
    final settings = ref.watch(settingsProvider);
    final currency = settings.currencyCode;
    final targetId =
        widget.addEntryToSplitId ?? widget.editEntrySplitId ?? widget.editId;
    final existing = targetId != null
        ? ref.watch(splitsProvider).where((s) => s.id == targetId).firstOrNull
        : null;

    if (!_initialized && existing != null) {
      _titleCtrl.text = existing.title;
      _notesCtrl.text = existing.notes;
      _dueDate = existing.dueDate;
      _date = DateTime.now();

      if (_isAddEntryMode) {
        for (final p in existing.participants) {
          _selectedPersonIds.add(p.personId);
        }
      } else if (_isEditEntryMode) {
        final targetEntry = existing.resolvedEntries
            .where((e) => e.id == widget.editEntryId)
            .firstOrNull;
        if (targetEntry != null) {
          _entryTitleCtrl.text = targetEntry.title;
          _totalCtrl.text = AppFormatters.formatIndianNumberString(
            targetEntry.amount.toString(),
          );
          _includeMe = targetEntry.retainedAmount > Decimal.zero;
          _method = targetEntry.splitMethod == SplitMethod.custom
              ? SplitMethod.custom
              : SplitMethod.equal;
          _date = targetEntry.date;
          for (final entry in targetEntry.participantShares.entries) {
            _selectedPersonIds.add(entry.key);
            _ctrlFor(entry.key).text = AppFormatters.formatIndianNumberString(
              entry.value.toString(),
            );
          }
        }
      } else if (_isEditMode) {
        final existingEntries = existing.resolvedEntries;
        if (existingEntries.length > 1) {
          _entries.addAll(existingEntries);
          for (final p in existing.participants) {
            _selectedPersonIds.add(p.personId);
          }
        } else {
          final single = existingEntries.firstOrNull;
          _entryTitleCtrl.text = single?.title ?? existing.title;
          _totalCtrl.text = AppFormatters.formatIndianNumberString(
            (single?.amount ?? existing.totalAmount).toString(),
          );
          _includeMe =
              (single?.retainedAmount ?? existing.retainedAmount) > Decimal.zero;
          final method = single?.splitMethod ?? existing.splitMethod;
          _method = method == SplitMethod.custom
              ? SplitMethod.custom
              : SplitMethod.equal;
          _date = single?.date ?? existing.date;
          for (final p in existing.participants) {
            _selectedPersonIds.add(p.personId);
            final share = single?.participantShares[p.personId] ?? p.allocatedAmount;
            _ctrlFor(p.personId).text =
                AppFormatters.formatIndianNumberString(share.toString());
          }
        }
      }
      _initialized = true;
    }

    final allowEmptyCurrent = !_isSingleEntryTargetMode && _entries.isNotEmpty;
    final validationError =
        _entryValidationError(allowEmptyIfHasEntries: allowEmptyCurrent);

    final equalShares = _selectedPersonIds.isNotEmpty
        ? DecimalUtils.splitEqually(
            totalAmount: _entryAmount,
            participantCount: _includeMe
                ? _selectedPersonIds.length + 1
                : _selectedPersonIds.length,
          )
        : <Decimal>[];

    final appBarTitle = _isAddEntryMode
        ? 'Add Entry'
        : (_isEditEntryMode
            ? 'Edit Entry'
            : (_isEditMode ? 'Edit Shared Expense' : 'Add Shared Expense'));

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (_isSingleEntryTargetMode && existing != null) ...[
                FlatSection(
                  margin: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  existing.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${existing.resolvedEntries.length} existing ${existing.resolvedEntries.length == 1 ? 'entry' : 'entries'} • Total ${AppFormatters.formatCurrency(existing.totalAmount, currencyCode: currency)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ] else ...[
                LedgerTextField(
                  label: 'Shared Expense Title *',
                  hint: 'e.g. Room Expenses, Goa Trip',
                  controller: _titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                ),
                const SizedBox(height: 14),
              ],
              if (_entries.isNotEmpty) ...[
                SectionHeader(
                  title: 'Entries in This Shared Expense (${_entries.length})',
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 6),
                FlatSection(
                  margin: EdgeInsets.zero,
                  children: [
                    for (var i = 0; i < _entries.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _entries[i].title,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${AppFormatters.formatDate(_entries[i].date)} • ${_entries[i].participantShares.length} people',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppFormatters.formatCurrency(_entries[i].amount,
                                  currencyCode: currency),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (_entries.length > 1 || !_isEditMode)
                              IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    size: 18, color: AppColors.overdue),
                                tooltip: 'Remove entry',
                                onPressed: () =>
                                    setState(() => _entries.removeAt(i)),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              if (_isSingleEntryTargetMode || !_isEditMode || _entries.isEmpty) ...[
                SectionHeader(
                  title: _entries.isEmpty && !_isSingleEntryTargetMode
                      ? 'Entry Details'
                      : (_isEditEntryMode ? 'Edit Entry' : 'New Entry'),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),
                LedgerTextField(
                  label: _entries.isEmpty && !_isSingleEntryTargetMode
                      ? 'Item / Entry Title'
                      : 'Entry Title *',
                  hint: 'e.g. Groceries, Electricity Bill, Dinner',
                  controller: _entryTitleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (_isSingleEntryTargetMode &&
                        (v == null || v.trim().isEmpty)) {
                      return 'Enter an entry title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                LedgerTextField(
                  label: 'Entry Amount (${settings.currencyCode}) *',
                  hint: '0.00',
                  controller: _totalCtrl,
                  isNumeric: true,
                  isCurrency: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (allowEmptyCurrent && !_hasDraftEntryInput) {
                      return null;
                    }
                    return DecimalUtils.parse(v ?? '') <= Decimal.zero
                        ? 'Enter a valid amount'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Include me in this entry',
                            style: TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _includeMe
                                ? 'Your share: ${AppFormatters.formatCurrency(_yourShare, currencyCode: currency)}'
                                : 'Full amount split among selected people',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    CompactSwitch(
                      value: _includeMe,
                      onChanged: (v) => setState(() => _includeMe = v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Divide Method',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                LedgerSegmentedBar<SplitMethod>(
                  items: const [SplitMethod.equal, SplitMethod.custom],
                  selected: _method == SplitMethod.custom
                      ? SplitMethod.custom
                      : SplitMethod.equal,
                  labelBuilder: (m) =>
                      m == SplitMethod.equal ? 'Equal' : 'Custom Amount',
                  onSelected: (m) => setState(() => _method = m),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: LedgerDateField(
                        label: 'Entry Date',
                        formattedDate: AppFormatters.formatDate(_date,
                            pattern: settings.dateFormat),
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (d != null) setState(() => _date = d);
                        },
                      ),
                    ),
                    if (!_isSingleEntryTargetMode) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: LedgerDateField(
                          label: 'Due Date',
                          formattedDate: AppFormatters.formatDate(_dueDate,
                              pattern: settings.dateFormat),
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              initialDate: _dueDate,
                              firstDate: _date,
                              lastDate: DateTime(2035),
                            );
                            if (d != null) setState(() => _dueDate = d);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Who is included? (${_selectedPersonIds.length})',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                                fontSize: 15,
                                color: AppColors.overdue,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final imported =
                            await importSystemContact(context, ref);
                        if (imported != null && mounted) {
                          setState(() => _selectedPersonIds.add(imported.id));
                        }
                      },
                      child: const Text(
                        '+ From Contacts',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: people.map((p) {
                    final selected = _selectedPersonIds.contains(p.id);
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final activeBg =
                        isDark ? AppColors.primaryDarkAccent : AppColors.primary;
                    final inactiveBg = isDark
                        ? AppColors.darkSurfaceSubtle
                        : AppColors.lightSurfaceSubtle;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedPersonIds.remove(p.id);
                          } else {
                            _selectedPersonIds.add(p.id);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: selected ? activeBg : inactiveBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (selected) ...[
                              Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: isDark
                                    ? AppColors.darkBackground
                                    : Colors.white,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: selected
                                    ? (isDark
                                        ? AppColors.darkBackground
                                        : Colors.white)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedPersonIds.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  FlatSection(
                    margin: EdgeInsets.zero,
                    children: [
                      for (final entry
                          in _selectedPersonIds.toList().asMap().entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  people
                                          .where((p) => p.id == entry.value)
                                          .firstOrNull
                                          ?.name ??
                                      'Person',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5),
                                ),
                              ),
                              if (_method == SplitMethod.equal)
                                Text(
                                  AppFormatters.formatCurrency(
                                    equalShares[entry.key],
                                    currencyCode: currency,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                )
                              else
                                SizedBox(
                                  width: 116,
                                  height: 36,
                                  child: TextFormField(
                                    controller: _ctrlFor(entry.value),
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    inputFormatters: const [
                                      IndianCurrencyInputFormatter()
                                    ],
                                    onChanged: (_) => setState(() {}),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 8),
                                      prefixText: '₹ ',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                if (validationError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    validationError,
                    style: const TextStyle(
                      color: AppColors.overdue,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (!_isSingleEntryTargetMode && !_isEditMode) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _queueCurrentEntry,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Another Entry'),
                  ),
                ],
              ],
              if (!_isSingleEntryTargetMode) ...[
                const SizedBox(height: 14),
                LedgerTextField(
                  label: 'Notes',
                  hint: 'Optional details',
                  controller: _notesCtrl,
                  maxLines: 2,
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (validationError != null || _isSaving)
                    ? null
                    : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        setState(() => _isSaving = true);
                        await Future<void>.delayed(
                            const Duration(milliseconds: 220));

                        if (_isAddEntryMode && existing != null) {
                          final existingEntries = existing.resolvedEntries;
                          final newEntry = _buildCurrentEntry(
                            fallbackTitle:
                                'Entry ${existingEntries.length + 1}',
                          );
                          final updatedEntries = [
                            ...existingEntries,
                            newEntry,
                          ];
                          final updated = _rebuildSplitFromEntries(
                            splitId: existing.id,
                            title: existing.title,
                            date: existing.date,
                            dueDate: existing.dueDate,
                            notes: existing.notes,
                            createdAt: existing.createdAt,
                            entries: updatedEntries,
                            existingParticipants: existing.participants,
                          );
                          await ref
                              .read(splitsProvider.notifier)
                              .update(updated);
                        } else if (_isEditEntryMode && existing != null) {
                          final editedEntry = _buildCurrentEntry(
                            entryId: widget.editEntryId,
                            fallbackTitle: 'Entry',
                          );
                          final updatedEntries = existing.resolvedEntries
                              .map((e) =>
                                  e.id == widget.editEntryId ? editedEntry : e)
                              .toList();
                          final updated = _rebuildSplitFromEntries(
                            splitId: existing.id,
                            title: existing.title,
                            date: existing.date,
                            dueDate: existing.dueDate,
                            notes: existing.notes,
                            createdAt: existing.createdAt,
                            entries: updatedEntries,
                            existingParticipants: existing.participants,
                          );
                          await ref
                              .read(splitsProvider.notifier)
                              .update(updated);
                        } else {
                          final splitId = existing?.id ?? const Uuid().v4();
                          final finalEntries = <SplitEntry>[..._entries];
                          if (_isEditMode && existing != null && finalEntries.isNotEmpty) {
                            // Multi-entry edit: keep _entries as edited
                          } else if (finalEntries.isEmpty || _hasDraftEntryInput) {
                            finalEntries.add(
                              _buildCurrentEntry(
                                fallbackTitle: _titleCtrl.text.trim(),
                              ),
                            );
                          }

                          final split = _rebuildSplitFromEntries(
                            splitId: splitId,
                            title: _titleCtrl.text.trim(),
                            date: finalEntries.first.date,
                            dueDate: _dueDate,
                            notes: _notesCtrl.text.trim(),
                            createdAt: existing?.createdAt ?? DateTime.now(),
                            entries: finalEntries,
                            existingParticipants:
                                existing?.participants ?? const [],
                          );

                          if (_isEditMode && existing != null) {
                            await ref
                                .read(splitsProvider.notifier)
                                .update(split);
                          } else {
                            await ref.read(splitsProvider.notifier).add(split);
                          }
                        }

                        if (mounted) setState(() => _isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(_isAddEntryMode
                                  ? 'Entry added to shared expense'
                                  : (_isEditEntryMode
                                      ? 'Entry updated'
                                      : (_isEditMode
                                          ? 'Shared expense updated'
                                          : 'Shared expense saved'))),
                            ),
                          );
                          context.pop();
                        }
                      },
                child: _isSaving
                    ? const LoadingSpinner(size: 18, color: Colors.white)
                    : Text(_isAddEntryMode
                        ? 'Add Entry'
                        : (_isEditEntryMode
                            ? 'Save Entry'
                            : (_isEditMode
                                ? 'Save Changes'
                                : 'Save Shared Expense'))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
