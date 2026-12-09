import 'package:go_router/go_router.dart';
import '../../features/reports/report_details_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> reportsRoutes = [
  GoRoute(
    path: '/transactions',
    pageBuilder: (context, state) =>
        fastPage(state, const TransactionsScreen()),
  ),
  GoRoute(
    path: '/reports',
    pageBuilder: (context, state) => fastPage(state, const ReportsScreen()),
  ),
  GoRoute(
    path: '/reports/:type',
    pageBuilder: (context, state) => fastPage(
      state,
      ReportDetailsScreen(reportType: state.pathParameters['type']!),
    ),
  ),
];
