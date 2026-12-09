import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/lending_record.dart';
import '../../models/repayment_record.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';
import '../../shared_widgets/contact_picker_helper.dart';

enum _ContactBalanceFilter { receivable, payable, settled }

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  final _searchCtrl = TextEditingController();
  _ContactBalanceFilter? _balanceFilter;
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await FlutterContacts.requestPermission(readonly: true);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _importFromSystemContacts() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);
    await importSystemContact(context, ref);
    if (mounted) setState(() => _isImporting = false);
  }

  Decimal _netBalanceForPerson(String personId) {
    final lendings = ref.read(lendingProvider);
    final borrowings = ref.read(borrowingProvider);
    final splits = ref.read(splitsProvider);
    final repayments = ref.read(repaymentsProvider);

    var receivable = Decimal.zero;
    for (final l in lendings.where(
      (e) => e.personId == personId && e.status != LoanStatus.settled,
    )) {
      final paidP = repayments
          .where(
            (r) =>
                r.targetType == RepaymentTargetType.lending &&
                r.targetId == l.id,
          )
          .fold(Decimal.zero, (s, r) => s + r.principalPaid);
      final rem = l.principalAmount - paidP;
      if (rem > Decimal.zero) receivable += rem;
    }
    for (final s in splits) {
      for (final p in s.participants.where((p) => p.personId == personId)) {
        receivable += p.remainingAmount;
      }
    }

    var payable = Decimal.zero;
    for (final b in borrowings.where(
      (e) => e.personId == personId && e.status != LoanStatus.settled,
    )) {
      final paidP = repayments
          .where(
            (r) =>
                r.targetType == RepaymentTargetType.borrowing &&
                r.targetId == b.id,
          )
          .fold(Decimal.zero, (s, r) => s + r.principalPaid);
      final rem = b.principalAmount - paidP;
      if (rem > Decimal.zero) payable += rem;
    }

    return receivable - payable;
  }

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(peopleProvider);
    ref.watch(lendingProvider);
    ref.watch(borrowingProvider);
    ref.watch(splitsProvider);
    ref.watch(repaymentsProvider);
    final isLoading = ref.watch(isInitialLoadingProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = people.where((p) {
      final matchesQuery =
          query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query) ||
          p.phone.contains(query);
      if (!matchesQuery) return false;
      if (_balanceFilter == null) return true;
      final net = _netBalanceForPerson(p.id);
      return switch (_balanceFilter!) {
        _ContactBalanceFilter.receivable => net > Decimal.zero,
        _ContactBalanceFilter.payable => net < Decimal.zero,
        _ContactBalanceFilter.settled => net == Decimal.zero,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SearchField(
                controller: _searchCtrl,
                hint: 'Search name, email, or phone',
                onChanged: (_) => setState(() {}),
                onClear: _searchCtrl.text.isNotEmpty
                    ? () {
                        _searchCtrl.clear();
                        setState(() {});
                      }
                    : null,
              ),
            ),
            PillFilterBar<_ContactBalanceFilter>(
              items: _ContactBalanceFilter.values,
              selected: _balanceFilter,
              labelBuilder: (f) => switch (f) {
                _ContactBalanceFilter.receivable => 'Receivable',
                _ContactBalanceFilter.payable => 'Payable',
                _ContactBalanceFilter.settled => 'Settled',
              },
              onSelected: (f) => setState(() => _balanceFilter = f),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isLoading
                  ? ListView(
                      padding: const EdgeInsets.only(top: 4),
                      children: const [IconListSkeleton(leadingCircle: true)],
                    )
                  : filtered.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.contacts_outlined,
                      title: 'No matching contacts',
                      subtitle:
                          'Import contacts from your device or clear your search.',
                      actionLabel: 'Import from Contacts',
                      onAction: _importFromSystemContacts,
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 84),
                      children: [
                        FlatSection(
                          dividerIndent: 68,
                          children: [
                            for (final person in filtered)
                              Builder(
                                builder: (context) {
                                  final net = _netBalanceForPerson(person.id);
                                  final color = net > Decimal.zero
                                      ? AppColors.lent
                                      : (net < Decimal.zero
                                            ? AppColors.borrowed
                                            : Colors.grey);
                                  return ListTile(
                                    dense: true,
                                    visualDensity: VisualDensity.compact,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 3,
                                    ),
                                    onTap: () =>
                                        context.push('/people/${person.id}'),
                                    leading: PersonAvatar(person: person),
                                    title: Text(
                                      person.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      person.phone,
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
                                            net,
                                            currencyCode: currency,
                                            showSign: true,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: color,
                                            fontSize: 14,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          net > Decimal.zero
                                              ? 'Owes you'
                                              : (net < Decimal.zero
                                                    ? 'You owe'
                                                    : 'Settled'),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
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
      floatingActionButton: _isImporting
          ? Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const LoadingSpinner(size: 18, color: Colors.white),
            )
          : CompactAddButton(
              tooltip: 'Import from Contacts',
              icon: Icons.contacts_rounded,
              onPressed: _importFromSystemContacts,
            ),
    );
  }
}
