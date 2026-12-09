import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lend_ledger/core/utils/decimal_utils.dart';
import 'package:lend_ledger/main.dart';
import 'package:lend_ledger/mock_data/seed_data.dart';
import 'package:lend_ledger/models/lending_record.dart';
import 'package:lend_ledger/models/repayment_record.dart';
import 'package:lend_ledger/providers/app_providers.dart';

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
      // 1000 * (1.1^2 - 1) = 210.00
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

  group('Mock data & Riverpod state synchronization', () {
    test('seed data includes at least 10 people and consistent records', () {
      final people = SeedData.initialPeople();
      final lendings = SeedData.initialLendings();
      final borrowings = SeedData.initialBorrowings();
      final splits = SeedData.initialSplits();
      final repayments = SeedData.initialRepayments();

      expect(people.length, greaterThanOrEqualTo(10));
      expect(lendings.length, greaterThanOrEqualTo(5));
      expect(borrowings.length, greaterThanOrEqualTo(4));
      expect(splits.length, greaterThanOrEqualTo(3));
      expect(repayments.length, greaterThanOrEqualTo(6));
    });

    test(
      'adding a full repayment settles target loan and updates dashboard',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        // Wait for initial async loads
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
    testWidgets('Splash -> Login -> Dashboard navigation shows KPIs', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: LendLedgerApp()));
      await tester.pumpAndSettle();

      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Instant Demo Access'), findsNothing);

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Alex Morgan'), findsOneWidget);
      expect(find.text('Net Position'), findsOneWidget);
      expect(find.text('Total Lent'), findsOneWidget);
      expect(find.text('Total Borrowed'), findsOneWidget);

      // Navigate to Lending tab
      await tester.tap(find.text('Lending'));
      await tester.pumpAndSettle();
      expect(find.text('Principal Receivable'), findsOneWidget);

      // Navigate to Shared tab
      await tester.tap(find.text('Shared'));
      await tester.pumpAndSettle();
      expect(find.text('Shared Receivable'), findsOneWidget);
    });
  });
}
