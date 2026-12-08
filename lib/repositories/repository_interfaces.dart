import '../models/app_settings.dart';
import '../models/borrowing_record.dart';
import '../models/lending_record.dart';
import '../models/person.dart';
import '../models/repayment_record.dart';
import '../models/split_expense.dart';

/// Abstract repository contracts so mock implementations can be swapped
/// with REST/GraphQL API repositories without modifying any UI screens.

abstract class PeopleRepository {
  Future<List<Person>> getAll();
  Future<Person?> getById(String id);
  Future<Person> create(Person person);
  Future<Person> update(Person person);
  Future<void> delete(String id);
}

abstract class LendingRepository {
  Future<List<LendingRecord>> getAll();
  Future<LendingRecord?> getById(String id);
  Future<LendingRecord> create(LendingRecord record);
  Future<LendingRecord> update(LendingRecord record);
  Future<void> delete(String id);
}

abstract class BorrowingRepository {
  Future<List<BorrowingRecord>> getAll();
  Future<BorrowingRecord?> getById(String id);
  Future<BorrowingRecord> create(BorrowingRecord record);
  Future<BorrowingRecord> update(BorrowingRecord record);
  Future<void> delete(String id);
}

abstract class SplitRepository {
  Future<List<SplitExpense>> getAll();
  Future<SplitExpense?> getById(String id);
  Future<SplitExpense> create(SplitExpense split);
  Future<SplitExpense> update(SplitExpense split);
  Future<void> delete(String id);
}

abstract class RepaymentRepository {
  Future<List<RepaymentRecord>> getAll();
  Future<RepaymentRecord?> getById(String id);
  Future<RepaymentRecord> create(RepaymentRecord repayment);
  Future<void> delete(String id);
}

abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<AppSettings> updateSettings(AppSettings settings);
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile(UserProfile profile);
}
