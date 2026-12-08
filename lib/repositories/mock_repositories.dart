import '../mock_data/seed_data.dart';
import '../models/app_settings.dart';
import '../models/borrowing_record.dart';
import '../models/lending_record.dart';
import '../models/person.dart';
import '../models/repayment_record.dart';
import '../models/split_expense.dart';
import 'repository_interfaces.dart';

/// In-memory mock implementations of all LendLedger repositories.
/// Simulates realistic async latency (optional) while maintaining local state.

class MockPeopleRepository implements PeopleRepository {
  List<Person> _items = List.of(SeedData.initialPeople());

  void reset() => _items = List.of(SeedData.initialPeople());

  @override
  Future<List<Person>> getAll() async => List.unmodifiable(_items);

  @override
  Future<Person?> getById(String id) async {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Person> create(Person person) async {
    _items = [person, ..._items];
    return person;
  }

  @override
  Future<Person> update(Person person) async {
    _items = _items.map((e) => e.id == person.id ? person : e).toList();
    return person;
  }

  @override
  Future<void> delete(String id) async {
    _items = _items.where((e) => e.id != id).toList();
  }
}

class MockLendingRepository implements LendingRepository {
  List<LendingRecord> _items = List.of(SeedData.initialLendings());

  void reset() => _items = List.of(SeedData.initialLendings());

  @override
  Future<List<LendingRecord>> getAll() async => List.unmodifiable(_items);

  @override
  Future<LendingRecord?> getById(String id) async {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<LendingRecord> create(LendingRecord record) async {
    _items = [record, ..._items];
    return record;
  }

  @override
  Future<LendingRecord> update(LendingRecord record) async {
    _items = _items.map((e) => e.id == record.id ? record : e).toList();
    return record;
  }

  @override
  Future<void> delete(String id) async {
    _items = _items.where((e) => e.id != id).toList();
  }
}

class MockBorrowingRepository implements BorrowingRepository {
  List<BorrowingRecord> _items = List.of(SeedData.initialBorrowings());

  void reset() => _items = List.of(SeedData.initialBorrowings());

  @override
  Future<List<BorrowingRecord>> getAll() async => List.unmodifiable(_items);

  @override
  Future<BorrowingRecord?> getById(String id) async {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<BorrowingRecord> create(BorrowingRecord record) async {
    _items = [record, ..._items];
    return record;
  }

  @override
  Future<BorrowingRecord> update(BorrowingRecord record) async {
    _items = _items.map((e) => e.id == record.id ? record : e).toList();
    return record;
  }

  @override
  Future<void> delete(String id) async {
    _items = _items.where((e) => e.id != id).toList();
  }
}

class MockSplitRepository implements SplitRepository {
  List<SplitExpense> _items = List.of(SeedData.initialSplits());

  void reset() => _items = List.of(SeedData.initialSplits());

  @override
  Future<List<SplitExpense>> getAll() async => List.unmodifiable(_items);

  @override
  Future<SplitExpense?> getById(String id) async {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<SplitExpense> create(SplitExpense split) async {
    _items = [split, ..._items];
    return split;
  }

  @override
  Future<SplitExpense> update(SplitExpense split) async {
    _items = _items.map((e) => e.id == split.id ? split : e).toList();
    return split;
  }

  @override
  Future<void> delete(String id) async {
    _items = _items.where((e) => e.id != id).toList();
  }
}

class MockRepaymentRepository implements RepaymentRepository {
  List<RepaymentRecord> _items = List.of(SeedData.initialRepayments());

  void reset() => _items = List.of(SeedData.initialRepayments());

  @override
  Future<List<RepaymentRecord>> getAll() async => List.unmodifiable(_items);

  @override
  Future<RepaymentRecord?> getById(String id) async {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<RepaymentRecord> create(RepaymentRecord repayment) async {
    _items = [repayment, ..._items];
    return repayment;
  }

  @override
  Future<void> delete(String id) async {
    _items = _items.where((e) => e.id != id).toList();
  }
}

class MockSettingsRepository implements SettingsRepository {
  AppSettings _settings = SeedData.initialSettings();
  UserProfile _profile = SeedData.initialProfile();

  void reset() {
    _settings = SeedData.initialSettings();
    _profile = SeedData.initialProfile();
  }

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    _settings = settings;
    return _settings;
  }

  @override
  Future<UserProfile> getProfile() async => _profile;

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _profile = profile;
    return _profile;
  }
}
