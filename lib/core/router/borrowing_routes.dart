import 'package:go_router/go_router.dart';
import '../../features/borrowing/borrowing_details_screen.dart';
import '../../features/borrowing/create_borrowing_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> borrowingRoutes = [
  GoRoute(
    path: '/borrowing/create',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateBorrowingScreen(
        initialPersonId: state.uri.queryParameters['personId'],
      ),
    ),
  ),
  GoRoute(
    path: '/borrowing/:id',
    pageBuilder: (context, state) => fastPage(
      state,
      BorrowingDetailsScreen(borrowingId: state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: '/borrowing/:id/edit',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateBorrowingScreen(editId: state.pathParameters['id']),
    ),
  ),
];
