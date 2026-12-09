import 'package:go_router/go_router.dart';
import '../../features/repayments/add_payment_screen.dart';
import '../../features/repayments/repayments_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> repaymentsRoutes = [
  GoRoute(
    path: '/repayments',
    pageBuilder: (context, state) => fastPage(state, const RepaymentsScreen()),
  ),
  GoRoute(
    path: '/repayments/add',
    pageBuilder: (context, state) => fastPage(
      state,
      AddPaymentScreen(
        initialTargetType: state.uri.queryParameters['targetType'],
        initialTargetId: state.uri.queryParameters['targetId'],
        initialParticipantId: state.uri.queryParameters['participantId'],
      ),
    ),
  ),
];
