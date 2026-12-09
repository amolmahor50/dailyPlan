import 'package:go_router/go_router.dart';
import '../../features/people/people_screen.dart';
import '../../features/people/person_details_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> peopleRoutes = [
  GoRoute(
    path: '/people',
    pageBuilder: (context, state) => fastPage(state, const PeopleScreen()),
  ),
  GoRoute(
    path: '/people/:id',
    pageBuilder: (context, state) => fastPage(
      state,
      PersonDetailsScreen(personId: state.pathParameters['id']!),
    ),
  ),
];
