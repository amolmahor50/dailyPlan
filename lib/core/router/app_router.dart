import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/borrowing/borrowing_details_screen.dart';
import '../../features/borrowing/borrowing_screen.dart';
import '../../features/borrowing/create_borrowing_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/lending/create_lending_screen.dart';
import '../../features/lending/lending_details_screen.dart';
import '../../features/lending/lending_screen.dart';
import '../../features/people/people_screen.dart';
import '../../features/people/person_details_screen.dart';
import '../../features/repayments/add_payment_screen.dart';
import '../../features/repayments/repayments_screen.dart';
import '../../features/reports/report_details_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/settings/more_menu_screen.dart';
import '../../features/splits/create_split_screen.dart';
import '../../features/splits/split_details_screen.dart';
import '../../features/splits/splits_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import '../../shared_widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> _fastPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 140),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            _fastPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _fastPage(state, const LoginScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lending',
                builder: (context, state) => const LendingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/borrowing',
                builder: (context, state) => const BorrowingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/splits',
                builder: (context, state) => const SplitsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreMenuScreen(),
              ),
            ],
          ),
        ],
      ),

      // People (imported from contacts)
      GoRoute(
        path: '/people',
        pageBuilder: (context, state) =>
            _fastPage(state, const PeopleScreen()),
      ),
      GoRoute(
        path: '/people/:id',
        pageBuilder: (context, state) => _fastPage(
            state, PersonDetailsScreen(personId: state.pathParameters['id']!)),
      ),

      // Lending details & create/edit
      GoRoute(
        path: '/lending/create',
        pageBuilder: (context, state) => _fastPage(
          state,
          CreateLendingScreen(
            initialPersonId: state.uri.queryParameters['personId'],
          ),
        ),
      ),
      GoRoute(
        path: '/lending/:id',
        pageBuilder: (context, state) => _fastPage(
            state, LendingDetailsScreen(lendingId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/lending/:id/edit',
        pageBuilder: (context, state) => _fastPage(
            state, CreateLendingScreen(editId: state.pathParameters['id'])),
      ),

      // Borrowing details & create/edit
      GoRoute(
        path: '/borrowing/create',
        pageBuilder: (context, state) => _fastPage(
          state,
          CreateBorrowingScreen(
            initialPersonId: state.uri.queryParameters['personId'],
          ),
        ),
      ),
      GoRoute(
        path: '/borrowing/:id',
        pageBuilder: (context, state) => _fastPage(state,
            BorrowingDetailsScreen(borrowingId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/borrowing/:id/edit',
        pageBuilder: (context, state) => _fastPage(
            state, CreateBorrowingScreen(editId: state.pathParameters['id'])),
      ),

      // Splits details & create/edit
      GoRoute(
        path: '/splits/create',
        pageBuilder: (context, state) =>
            _fastPage(state, const CreateSplitScreen()),
      ),
      GoRoute(
        path: '/splits/:id',
        pageBuilder: (context, state) => _fastPage(
            state, SplitDetailsScreen(splitId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/splits/:id/edit',
        pageBuilder: (context, state) => _fastPage(
            state, CreateSplitScreen(editId: state.pathParameters['id'])),
      ),
      GoRoute(
        path: '/splits/:id/add-entry',
        pageBuilder: (context, state) => _fastPage(
          state,
          CreateSplitScreen(addEntryToSplitId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        path: '/splits/:id/edit-entry/:entryId',
        pageBuilder: (context, state) => _fastPage(
          state,
          CreateSplitScreen(
            editEntrySplitId: state.pathParameters['id'],
            editEntryId: state.pathParameters['entryId'],
          ),
        ),
      ),

      // Repayments
      GoRoute(
        path: '/repayments',
        pageBuilder: (context, state) =>
            _fastPage(state, const RepaymentsScreen()),
      ),
      GoRoute(
        path: '/repayments/add',
        pageBuilder: (context, state) => _fastPage(
          state,
          AddPaymentScreen(
            initialTargetType: state.uri.queryParameters['targetType'],
            initialTargetId: state.uri.queryParameters['targetId'],
            initialParticipantId: state.uri.queryParameters['participantId'],
          ),
        ),
      ),

      // Transactions
      GoRoute(
        path: '/transactions',
        pageBuilder: (context, state) =>
            _fastPage(state, const TransactionsScreen()),
      ),

      // Reports
      GoRoute(
        path: '/reports',
        pageBuilder: (context, state) =>
            _fastPage(state, const ReportsScreen()),
      ),
      GoRoute(
        path: '/reports/:type',
        pageBuilder: (context, state) => _fastPage(state,
            ReportDetailsScreen(reportType: state.pathParameters['type']!)),
      ),
    ],
  );
});
