import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/admin/admin_users_screen.dart';
import '../../features/borrowing/borrowing_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/lending/lending_screen.dart';
import '../../features/settings/more_menu_screen.dart';
import '../../features/splits/splits_screen.dart';
import '../../shared_widgets/app_shell.dart';
import 'auth_routes.dart';
import 'borrowing_routes.dart';
import 'lending_routes.dart';
import 'people_routes.dart';
import 'repayments_routes.dart';
import 'reports_routes.dart';
import 'splits_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  var isLoggedIn = false;
  try {
    isLoggedIn = Supabase.instance.client.auth.currentSession != null;
  } catch (_) {}

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: isLoggedIn ? '/dashboard' : '/splash',
    routes: [
      ...authRoutes,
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
      ...peopleRoutes,
      ...lendingRoutes,
      ...borrowingRoutes,
      ...splitsRoutes,
      ...repaymentsRoutes,
      ...reportsRoutes,
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
    ],
  );
});
