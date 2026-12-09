import 'package:go_router/go_router.dart';
import '../../features/lending/create_lending_screen.dart';
import '../../features/lending/lending_details_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> lendingRoutes = [
  GoRoute(
    path: '/lending/create',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateLendingScreen(
        initialPersonId: state.uri.queryParameters['personId'],
      ),
    ),
  ),
  GoRoute(
    path: '/lending/:id',
    pageBuilder: (context, state) => fastPage(
      state,
      LendingDetailsScreen(lendingId: state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: '/lending/:id/edit',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateLendingScreen(editId: state.pathParameters['id']),
    ),
  ),
];
