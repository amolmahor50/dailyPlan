import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_settings.dart';
import '../models/borrowing_record.dart';
import '../models/ledger_transaction.dart';
import '../models/lending_record.dart';
import '../models/person.dart';
import '../models/repayment_record.dart';
import '../models/split_expense.dart';
import '../repositories/mock_repositories.dart';
import '../repositories/repository_interfaces.dart';

// ---------------------------------------------------------------------------
// Repository Providers (Swap these with API implementations in production)
// ---------------------------------------------------------------------------

final peopleRepoProvider = Provider<PeopleRepository>(
  (ref) => MockPeopleRepository(),
);
final lendingRepoProvider = Provider<LendingRepository>(
  (ref) => MockLendingRepository(),
);
final borrowingRepoProvider = Provider<BorrowingRepository>(
  (ref) => MockBorrowingRepository(),
);
final splitRepoProvider = Provider<SplitRepository>(
  (ref) => MockSplitRepository(),
);
final repaymentRepoProvider = Provider<RepaymentRepository>(
  (ref) => MockRepaymentRepository(),
);
final settingsRepoProvider = Provider<SettingsRepository>(
  (ref) => MockSettingsRepository(),
);

// ---------------------------------------------------------------------------
// State Notifiers
// ---------------------------------------------------------------------------

class PeopleNotifier extends StateNotifier<List<Person>> {
  PeopleNotifier(this._repo) : super([]) {
    load();
  }
  final PeopleRepository _repo;

  Future<void> load() async {
    state = await _repo.getAll();
  }

  Future<void> add(Person person) async {
    await _repo.create(person);
    await load();
  }

  Future<void> update(Person person) async {
    await _repo.update(person);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }

  void reset() {
    if (_repo is MockPeopleRepository) {
      _repo.reset();
      load();
    }
  }
}

final peopleProvider = StateNotifierProvider<PeopleNotifier, List<Person>>((
  ref,
) {
  return PeopleNotifier(ref.watch(peopleRepoProvider));
});

class LendingNotifier extends StateNotifier<List<LendingRecord>> {
  LendingNotifier(this._repo) : super([]) {
    load();
  }
  final LendingRepository _repo;

  Future<void> load() async {
    state = await _repo.getAll();
  }

  Future<void> add(LendingRecord record) async {
    await _repo.create(record);
    await load();
  }

  Future<void> update(LendingRecord record) async {
    await _repo.update(record);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }

  void reset() {
    if (_repo is MockLendingRepository) {
      _repo.reset();
      load();
    }
  }
}

final lendingProvider =
    StateNotifierProvider<LendingNotifier, List<LendingRecord>>((ref) {
      return LendingNotifier(ref.watch(lendingRepoProvider));
    });

class BorrowingNotifier extends StateNotifier<List<BorrowingRecord>> {
  BorrowingNotifier(this._repo) : super([]) {
    load();
  }
  final BorrowingRepository _repo;

  Future<void> load() async {
    state = await _repo.getAll();
  }

  Future<void> add(BorrowingRecord record) async {
    await _repo.create(record);
    await load();
  }

  Future<void> update(BorrowingRecord record) async {
    await _repo.update(record);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }

  void reset() {
    if (_repo is MockBorrowingRepository) {
      _repo.reset();
      load();
    }
  }
}

final borrowingProvider =
    StateNotifierProvider<BorrowingNotifier, List<BorrowingRecord>>((ref) {
      return BorrowingNotifier(ref.watch(borrowingRepoProvider));
    });

class SplitsNotifier extends StateNotifier<List<SplitExpense>> {
  SplitsNotifier(this._repo) : super([]) {
    load();
  }
  final SplitRepository _repo;

  Future<void> load() async {
    state = await _repo.getAll();
  }

  Future<void> add(SplitExpense split) async {
    await _repo.create(split);
    await load();
  }

  Future<void> update(SplitExpense split) async {
    await _repo.update(split);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }

  void reset() {
    if (_repo is MockSplitRepository) {
      _repo.reset();
      load();
    }
  }
}

final splitsProvider =
    StateNotifierProvider<SplitsNotifier, List<SplitExpense>>((ref) {
      return SplitsNotifier(ref.watch(splitRepoProvider));
    });

class RepaymentsNotifier extends StateNotifier<List<RepaymentRecord>> {
  RepaymentsNotifier(this._repo, this._ref) : super([]) {
    load();
  }
  final RepaymentRepository _repo;
  final Ref _ref;

  Future<void> load() async {
    state = await _repo.getAll();
  }

  /// Adds a repayment and synchronizes the target Lending, Borrowing, or Split status.
  Future<void> addRepayment(RepaymentRecord repayment) async {
    await _repo.create(repayment);
    await load();

    if (repayment.targetType == RepaymentTargetType.lending) {
      final lendings = _ref.read(lendingProvider);
      final idx = lendings.indexWhere((l) => l.id == repayment.targetId);
      if (idx != -1) {
        final target = lendings[idx];
        final allForLoan = state
            .where(
              (r) =>
                  r.targetType == RepaymentTargetType.lending &&
                  r.targetId == target.id,
            )
            .toList();
        final paidPrincipal = allForLoan.fold(
          Decimal.zero,
          (sum, r) => sum + r.principalPaid,
        );
        final paidInterest = allForLoan.fold(
          Decimal.zero,
          (sum, r) => sum + r.interestPaid,
        );
        final accrued = target.accruedInterest();
        final remPrincipal = target.principalAmount - paidPrincipal;
        final remInterest = accrued - paidInterest;
        final isSettled =
            repayment.allocationType ==
                RepaymentAllocationType.fullSettlement ||
            (remPrincipal <= Decimal.zero && remInterest <= Decimal.zero);

        await _ref
            .read(lendingProvider.notifier)
            .update(
              target.copyWith(
                status: isSettled ? LoanStatus.settled : LoanStatus.partial,
              ),
            );
      }
    } else if (repayment.targetType == RepaymentTargetType.borrowing) {
      final borrowings = _ref.read(borrowingProvider);
      final idx = borrowings.indexWhere((b) => b.id == repayment.targetId);
      if (idx != -1) {
        final target = borrowings[idx];
        final allForLoan = state
            .where(
              (r) =>
                  r.targetType == RepaymentTargetType.borrowing &&
                  r.targetId == target.id,
            )
            .toList();
        final paidPrincipal = allForLoan.fold(
          Decimal.zero,
          (sum, r) => sum + r.principalPaid,
        );
        final paidInterest = allForLoan.fold(
          Decimal.zero,
          (sum, r) => sum + r.interestPaid,
        );
        final accrued = target.accruedInterest();
        final remPrincipal = target.principalAmount - paidPrincipal;
        final remInterest = accrued - paidInterest;
        final isSettled =
            repayment.allocationType ==
                RepaymentAllocationType.fullSettlement ||
            (remPrincipal <= Decimal.zero && remInterest <= Decimal.zero);

        await _ref
            .read(borrowingProvider.notifier)
            .update(
              target.copyWith(
                status: isSettled ? LoanStatus.settled : LoanStatus.partial,
              ),
            );
      }
    } else if (repayment.targetType == RepaymentTargetType.split &&
        repayment.participantId != null) {
      final splits = _ref.read(splitsProvider);
      final idx = splits.indexWhere((s) => s.id == repayment.targetId);
      if (idx != -1) {
        final split = splits[idx];
        final updatedParticipants = split.participants.map((p) {
          if (p.id == repayment.participantId) {
            final newPaid = p.paidAmount + repayment.totalPaid;
            return p.copyWith(
              paidAmount: newPaid > p.allocatedAmount
                  ? p.allocatedAmount
                  : newPaid,
            );
          }
          return p;
        }).toList();
        await _ref
            .read(splitsProvider.notifier)
            .update(
              split.copyWith(participants: updatedParticipants),
            );
      }
    }
  }

  Future<void> deleteRepayment(String id) async {
    await _repo.delete(id);
    await load();
  }

  void reset() {
    if (_repo is MockRepaymentRepository) {
      _repo.reset();
      load();
    }
  }
}

final repaymentsProvider =
    StateNotifierProvider<RepaymentsNotifier, List<RepaymentRecord>>((ref) {
      return RepaymentsNotifier(ref.watch(repaymentRepoProvider), ref);
    });

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._repo) : super(const AppSettings()) {
    load();
  }
  final SettingsRepository _repo;

  Future<void> load() async {
    state = await _repo.getSettings();
  }

  Future<void> update(AppSettings settings) async {
    state = await _repo.updateSettings(settings);
  }

  void reset() {
    if (_repo is MockSettingsRepository) {
      _repo.reset();
      load();
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier(ref.watch(settingsRepoProvider));
});

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier(this._repo)
    : super(
        const UserProfile(
          id: 'user-demo-1',
          name: 'Alex Morgan',
          email: 'alex.morgan@lendledger.demo',
          phone: '+1 (555) 234-8910',
        ),
      ) {
    load();
  }
  final SettingsRepository _repo;

  Future<void> load() async {
    state = await _repo.getProfile();
  }

  Future<void> update(UserProfile profile) async {
    state = await _repo.updateProfile(profile);
  }

  Future<void> loginDemo({String? name, String? email}) async {
    final updated = state.copyWith(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : state.name,
      email: (email != null && email.trim().isNotEmpty)
          ? email.trim()
          : state.email,
      isLoggedIn: true,
    );
    state = await _repo.updateProfile(updated);
  }

  Future<void> logoutDemo() async {
    state = await _repo.updateProfile(state.copyWith(isLoggedIn: false));
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, UserProfile>((
  ref,
) {
  return ProfileNotifier(ref.watch(settingsRepoProvider));
});

/// Tracks initial app data loading with a short delay so content skeletons
/// are visible before data settles.
class InitialLoadNotifier extends StateNotifier<bool> {
  InitialLoadNotifier() : super(true) {
    _start();
  }

  Future<void> _start() async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (mounted) state = false;
  }
}

final isInitialLoadingProvider =
    StateNotifierProvider<InitialLoadNotifier, bool>((ref) {
      return InitialLoadNotifier();
    });

// ---------------------------------------------------------------------------
// Derived Financial Summaries & Ledger
// ---------------------------------------------------------------------------

class DashboardSummary {
  const DashboardSummary({
    required this.totalLentPrincipal,
    required this.totalBorrowedPrincipal,
    required this.principalReceivable,
    required this.principalPayable,
    required this.interestReceivable,
    required this.interestPayable,
    required this.totalRepaymentsReceived,
    required this.totalRepaymentsPaid,
    required this.splitReceivable,
    required this.overdueCount,
    required this.upcomingDueCount,
  });

  final Decimal totalLentPrincipal;
  final Decimal totalBorrowedPrincipal;
  final Decimal principalReceivable;
  final Decimal principalPayable;
  final Decimal interestReceivable;
  final Decimal interestPayable;
  final Decimal totalRepaymentsReceived;
  final Decimal totalRepaymentsPaid;
  final Decimal splitReceivable;
  final int overdueCount;
  final int upcomingDueCount;

  Decimal get totalReceivable =>
      principalReceivable + interestReceivable + splitReceivable;
  Decimal get totalPayable => principalPayable + interestPayable;
  Decimal get netPosition => totalReceivable - totalPayable;
}

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final lendings = ref.watch(lendingProvider);
  final borrowings = ref.watch(borrowingProvider);
  final splits = ref.watch(splitsProvider);
  final repayments = ref.watch(repaymentsProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  var totalLentPrincipal = Decimal.zero;
  var principalReceivable = Decimal.zero;
  var interestReceivable = Decimal.zero;
  var overdueCount = 0;
  var upcomingDueCount = 0;

  for (final l in lendings) {
    totalLentPrincipal += l.principalAmount;
    final loanRepayments = repayments.where(
      (r) => r.targetType == RepaymentTargetType.lending && r.targetId == l.id,
    );
    final paidP = loanRepayments.fold(
      Decimal.zero,
      (s, r) => s + r.principalPaid,
    );
    final paidI = loanRepayments.fold(
      Decimal.zero,
      (s, r) => s + r.interestPaid,
    );

    if (l.status != LoanStatus.settled) {
      final remP = l.principalAmount - paidP;
      if (remP > Decimal.zero) principalReceivable += remP;
      final remI = l.accruedInterest(asOfDate: now) - paidI;
      if (remI > Decimal.zero) interestReceivable += remI;

      final dueDay = DateTime(l.dueDate.year, l.dueDate.month, l.dueDate.day);
      if (dueDay.isBefore(today)) {
        overdueCount++;
      } else if (dueDay.difference(today).inDays <= 14) {
        upcomingDueCount++;
      }
    }
  }

  var totalBorrowedPrincipal = Decimal.zero;
  var principalPayable = Decimal.zero;
  var interestPayable = Decimal.zero;

  for (final b in borrowings) {
    totalBorrowedPrincipal += b.principalAmount;
    final loanRepayments = repayments.where(
      (r) =>
          r.targetType == RepaymentTargetType.borrowing && r.targetId == b.id,
    );
    final paidP = loanRepayments.fold(
      Decimal.zero,
      (s, r) => s + r.principalPaid,
    );
    final paidI = loanRepayments.fold(
      Decimal.zero,
      (s, r) => s + r.interestPaid,
    );

    if (b.status != LoanStatus.settled) {
      final remP = b.principalAmount - paidP;
      if (remP > Decimal.zero) principalPayable += remP;
      final remI = b.accruedInterest(asOfDate: now) - paidI;
      if (remI > Decimal.zero) interestPayable += remI;

      final dueDay = DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day);
      if (dueDay.isBefore(today)) {
        overdueCount++;
      } else if (dueDay.difference(today).inDays <= 14) {
        upcomingDueCount++;
      }
    }
  }

  var splitReceivable = Decimal.zero;
  for (final s in splits) {
    splitReceivable += s.totalReceivable;
    if (!s.isFullySettled) {
      final dueDay = DateTime(s.dueDate.year, s.dueDate.month, s.dueDate.day);
      if (dueDay.isBefore(today)) {
        overdueCount++;
      } else if (dueDay.difference(today).inDays <= 14) {
        upcomingDueCount++;
      }
    }
  }

  final totalRepaymentsReceived = repayments
      .where(
        (r) =>
            r.targetType == RepaymentTargetType.lending ||
            r.targetType == RepaymentTargetType.split,
      )
      .fold(Decimal.zero, (s, r) => s + r.totalPaid);

  final totalRepaymentsPaid = repayments
      .where((r) => r.targetType == RepaymentTargetType.borrowing)
      .fold(Decimal.zero, (s, r) => s + r.totalPaid);

  return DashboardSummary(
    totalLentPrincipal: totalLentPrincipal,
    totalBorrowedPrincipal: totalBorrowedPrincipal,
    principalReceivable: principalReceivable,
    principalPayable: principalPayable,
    interestReceivable: interestReceivable,
    interestPayable: interestPayable,
    totalRepaymentsReceived: totalRepaymentsReceived,
    totalRepaymentsPaid: totalRepaymentsPaid,
    splitReceivable: splitReceivable,
    overdueCount: overdueCount,
    upcomingDueCount: upcomingDueCount,
  );
});

/// Unified ledger combining lendings, borrowings, splits, and repayments.
final ledgerTransactionsProvider = Provider<List<LedgerTransaction>>((ref) {
  final people = ref.watch(peopleProvider);
  final lendings = ref.watch(lendingProvider);
  final borrowings = ref.watch(borrowingProvider);
  final splits = ref.watch(splitsProvider);
  final repayments = ref.watch(repaymentsProvider);

  String personName(String id) {
    final p = people.where((e) => e.id == id).firstOrNull;
    return p?.name ?? 'Unknown Contact';
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final list = <LedgerTransaction>[];

  for (final l in lendings) {
    final isOverdue =
        l.status != LoanStatus.settled &&
        DateTime(
          l.dueDate.year,
          l.dueDate.month,
          l.dueDate.day,
        ).isBefore(today);
    list.add(
      LedgerTransaction(
        id: 'tx-l-${l.id}',
        kind: TransactionKind.lent,
        referenceId: l.id,
        personId: l.personId,
        personName: personName(l.personId),
        title: l.title,
        principalAmount: l.principalAmount,
        interestAmount: l.accruedInterest(),
        totalAmount: l.principalAmount + l.accruedInterest(),
        date: l.startDate,
        dueDate: l.dueDate,
        isOverdue: isOverdue,
        statusLabel: isOverdue ? 'Overdue' : l.status.name.toUpperCase(),
        notes: l.notes,
      ),
    );
  }

  for (final b in borrowings) {
    final isOverdue =
        b.status != LoanStatus.settled &&
        DateTime(
          b.dueDate.year,
          b.dueDate.month,
          b.dueDate.day,
        ).isBefore(today);
    list.add(
      LedgerTransaction(
        id: 'tx-b-${b.id}',
        kind: TransactionKind.borrowed,
        referenceId: b.id,
        personId: b.personId,
        personName: personName(b.personId),
        title: b.title,
        principalAmount: b.principalAmount,
        interestAmount: b.accruedInterest(),
        totalAmount: b.principalAmount + b.accruedInterest(),
        date: b.startDate,
        dueDate: b.dueDate,
        isOverdue: isOverdue,
        statusLabel: isOverdue ? 'Overdue' : b.status.name.toUpperCase(),
        notes: b.notes,
      ),
    );
  }

  for (final s in splits) {
    final isOverdue =
        !s.isFullySettled &&
        DateTime(
          s.dueDate.year,
          s.dueDate.month,
          s.dueDate.day,
        ).isBefore(today);
    list.add(
      LedgerTransaction(
        id: 'tx-s-${s.id}',
        kind: TransactionKind.splitCreated,
        referenceId: s.id,
        personId: s.participants.isNotEmpty
            ? s.participants.first.personId
            : '',
        personName: '${s.participants.length} Participants',
        title: s.title,
        principalAmount: s.totalAllocated,
        interestAmount: Decimal.zero,
        totalAmount: s.totalAmount,
        date: s.date,
        dueDate: s.dueDate,
        isOverdue: isOverdue,
        statusLabel: s.isFullySettled
            ? 'SETTLED'
            : (isOverdue ? 'Overdue' : 'OPEN'),
        notes: s.notes,
      ),
    );
  }

  for (final r in repayments) {
    final kind = r.targetType == RepaymentTargetType.borrowing
        ? TransactionKind.repaymentPaid
        : (r.targetType == RepaymentTargetType.split
              ? TransactionKind.splitPaymentReceived
              : TransactionKind.repaymentReceived);
    list.add(
      LedgerTransaction(
        id: 'tx-r-${r.id}',
        kind: kind,
        referenceId: r.id,
        personId: r.personId,
        personName: personName(r.personId),
        title: r.referenceNote.isNotEmpty
            ? r.referenceNote
            : 'Repayment (${r.targetType.name})',
        principalAmount: r.principalPaid,
        interestAmount: r.interestPaid,
        totalAmount: r.totalPaid,
        date: r.paymentDate,
        isOverdue: false,
        statusLabel: 'COMPLETED',
        notes: '${r.paymentMethod.name} • ${r.allocationType.name}',
      ),
    );
  }

  list.sort((a, b) => b.date.compareTo(a.date));
  return list;
});
