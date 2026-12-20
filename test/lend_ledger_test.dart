import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lend_ledger/core/utils/decimal_utils.dart';
import 'package:lend_ledger/main.dart';
import 'package:lend_ledger/models/app_settings.dart';
import 'package:lend_ledger/models/borrowing_record.dart';
import 'package:lend_ledger/models/lending_record.dart';
import 'package:lend_ledger/models/person.dart';
import 'package:lend_ledger/models/repayment_record.dart';
import 'package:lend_ledger/models/split_expense.dart';
import 'package:lend_ledger/providers/app_providers.dart';
import 'package:lend_ledger/repositories/repository_interfaces.dart';

class _TestPeopleRepo implements PeopleRepository {
  final List<Person> _items = [
    Person(
      id: 'p1',
      name: 'Test Contact',
      phone: '+91 98765 43210',
      email: 'contact@example.com',
      relation: PersonRelation.friend,
      avatarColorValue: 0xFF0F766E,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  @override
  Future<List<Person>> getAll() async => List.unmodifiable(_items);
  @override
  Future<Person?> getById(String id) async =>
      _items.where((e) => e.id == id).firstOrNull;
  @override
  Future<Person> create(Person person) async {
    _items.insert(0, person);
    return person;
  }

  @override
  Future<Person> update(Person person) async => person;
  @override
  Future<void> delete(String id) async => _items.removeWhere((e) => e.id == id);
}

class _TestLendingRepo implements LendingRepository {
  final List<LendingRecord> _items = [
    LendingRecord(
      id: 'l1',
      personId: 'p1',
      title: 'Test Loan',
      principalAmount: Decimal.parse('1000.00'),
      interestRate: Decimal.zero,
      interestType: InterestType.simple,
      interestFrequency: InterestFrequency.yearly,
      startDate: DateTime(2026, 1, 1),
      dueDate: DateTime(2027, 1, 1),
      status: LoanStatus.active,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  @override
  Future<List<LendingRecord>> getAll() async => List.unmodifiable(_items);
  @override
  Future<LendingRecord?> getById(String id) async =>
      _items.where((e) => e.id == id).firstOrNull;
  @override
  Future<LendingRecord> create(LendingRecord record) async {
    _items.insert(0, record);
    return record;
  }

  @override
  Future<LendingRecord> update(LendingRecord record) async {
    final idx = _items.indexWhere((e) => e.id == record.id);
    if (idx != -1) _items[idx] = record;
    return record;
  }

  @override
  Future<void> delete(String id) async => _items.removeWhere((e) => e.id == id);
}

class _TestBorrowingRepo implements BorrowingRepository {
  @override
  Future<List<BorrowingRecord>> getAll() async => const [];
  @override
  Future<BorrowingRecord?> getById(String id) async => null;
  @override
  Future<BorrowingRecord> create(BorrowingRecord record) async => record;
  @override
  Future<BorrowingRecord> update(BorrowingRecord record) async => record;
  @override
  Future<void> delete(String id) async {}
}

class _TestSplitRepo implements SplitRepository {
  @override
  Future<List<SplitExpense>> getAll() async => const [];
  @override
  Future<SplitExpense?> getById(String id) async => null;
  @override
  Future<SplitExpense> create(SplitExpense split) async => split;
  @override
  Future<SplitExpense> update(SplitExpense split) async => split;
  @override
  Future<void> delete(String id) async {}
}

class _TestRepaymentRepo implements RepaymentRepository {
  final List<RepaymentRecord> _items = [];

  @override
  Future<List<RepaymentRecord>> getAll() async => List.unmodifiable(_items);
  @override
  Future<RepaymentRecord?> getById(String id) async =>
      _items.where((e) => e.id == id).firstOrNull;
  @override
  Future<RepaymentRecord> create(RepaymentRecord repayment) async {
    _items.insert(0, repayment);
    return repayment;
  }

  @override
  Future<void> delete(String id) async => _items.removeWhere((e) => e.id == id);
}

class _TestSettingsRepo implements SettingsRepository {
  AppSettings _settings = const AppSettings();
  UserProfile _profile = const UserProfile(
    id: 'test-user',
    name: 'Test User',
    email: 'test@example.com',
    phone: '',
    isLoggedIn: false,
  );

  @override
  Future<AppSettings> getSettings() async => _settings;
  @override
  Future<AppSettings> updateSettings(AppSettings settings) async =>
      _settings = settings;
  @override
  Future<UserProfile> getProfile() async => _profile;
  @override
  Future<UserProfile> updateProfile(UserProfile profile) async =>
      _profile = profile;
}

List<Override> _testOverrides() => [
  peopleRepoProvider.overrideWithValue(_TestPeopleRepo()),
  lendingRepoProvider.overrideWithValue(_TestLendingRepo()),
  borrowingRepoProvider.overrideWithValue(_TestBorrowingRepo()),
  splitRepoProvider.overrideWithValue(_TestSplitRepo()),
  repaymentRepoProvider.overrideWithValue(_TestRepaymentRepo()),
  settingsRepoProvider.overrideWithValue(_TestSettingsRepo()),
];

void main() {
  group('DecimalUtils financial calculations', () {
    test('calculates simple yearly interest accurately', () {
      final interest = DecimalUtils.calculateInterest(
        principal: Decimal.parse('1000.00'),
        ratePercent: Decimal.parse('10.0'),
        type: InterestType.simple,
        frequency: InterestFrequency.yearly,
        durationDays: 365,
      );
      expect(interest, Decimal.parse('100.00'));
    });

    test('calculates compound yearly interest accurately', () {
      final interest = DecimalUtils.calculateInterest(
        principal: Decimal.parse('1000.00'),
        ratePercent: Decimal.parse('10.0'),
        type: InterestType.compound,
        frequency: InterestFrequency.yearly,
        durationDays: 730,
      );
      expect(interest, Decimal.parse('210.00'));
    });

    test('splits equally with retained amount and exact cent distribution', () {
      final shares = DecimalUtils.splitEqually(
        totalAmount: Decimal.parse('100.00'),
        participantCount: 3,
        retainedAmount: Decimal.parse('0.00'),
      );
      expect(shares.length, 3);
      expect(shares[0], Decimal.parse('33.34'));
      expect(shares[1], Decimal.parse('33.33'));
      expect(shares[2], Decimal.parse('33.33'));
      final sum = shares.fold(Decimal.zero, (a, b) => a + b);
      expect(sum, Decimal.parse('100.00'));
    });

    test('splits by percentages summing to distributable total', () {
      final shares = DecimalUtils.splitByPercentages(
        totalAmount: Decimal.parse('500.00'),
        percentages: [
          Decimal.parse('50'),
          Decimal.parse('30'),
          Decimal.parse('20'),
        ],
      );
      expect(shares[0], Decimal.parse('250.00'));
      expect(shares[1], Decimal.parse('150.00'));
      expect(shares[2], Decimal.parse('100.00'));
    });
  });

  group('Riverpod state synchronization', () {
    test(
      'adding a full repayment settles target loan and updates dashboard',
      () async {
        final container = ProviderContainer(overrides: _testOverrides());
        addTearDown(container.dispose);

        await container.read(peopleProvider.notifier).load();
        await container.read(lendingProvider.notifier).load();
        await container.read(borrowingProvider.notifier).load();
        await container.read(splitsProvider.notifier).load();
        await container.read(repaymentsProvider.notifier).load();

        final initialSummary = container.read(dashboardSummaryProvider);
        final targetLoan = container
            .read(lendingProvider)
            .firstWhere((l) => l.status == LoanStatus.active);

        await container
            .read(repaymentsProvider.notifier)
            .addRepayment(
              RepaymentRecord(
                id: 'test-rep-1',
                targetType: RepaymentTargetType.lending,
                targetId: targetLoan.id,
                personId: targetLoan.personId,
                principalPaid: targetLoan.principalAmount,
                interestPaid: Decimal.zero,
                totalPaid: targetLoan.principalAmount,
                allocationType: RepaymentAllocationType.fullSettlement,
                paymentMethod: PaymentMethod.bankTransfer,
                paymentDate: DateTime.now(),
                createdAt: DateTime.now(),
              ),
            );

        final updatedLoan = container
            .read(lendingProvider)
            .firstWhere((l) => l.id == targetLoan.id);
        expect(updatedLoan.status, LoanStatus.settled);

        final updatedSummary = container.read(dashboardSummaryProvider);
        expect(
          updatedSummary.principalReceivable <
              initialSummary.principalReceivable,
          isTrue,
        );
      },
    );
  });

  group('LendLedger UI smoke test', () {
    testWidgets('Splash -> Login screen renders without UI changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(overrides: _testOverrides(), child: const LendLedgerApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Email *'), findsOneWidget);
      expect(find.text('Passcode *'), findsOneWidget);
    });
  });
}
