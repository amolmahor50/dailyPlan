import 'package:go_router/go_router.dart';
import '../../features/splits/create_split_screen.dart';
import '../../features/splits/split_details_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> splitsRoutes = [
  GoRoute(
    path: '/splits/create',
    pageBuilder: (context, state) => fastPage(state, const CreateSplitScreen()),
  ),
  GoRoute(
    path: '/splits/:id',
    pageBuilder: (context, state) => fastPage(
      state,
      SplitDetailsScreen(splitId: state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: '/splits/:id/edit',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateSplitScreen(editId: state.pathParameters['id']),
    ),
  ),
  GoRoute(
    path: '/splits/:id/add-entry',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateSplitScreen(addEntryToSplitId: state.pathParameters['id']),
    ),
  ),
  GoRoute(
    path: '/splits/:id/edit-entry/:entryId',
    pageBuilder: (context, state) => fastPage(
      state,
      CreateSplitScreen(
        editEntrySplitId: state.pathParameters['id'],
        editEntryId: state.pathParameters['entryId'],
      ),
    ),
  ),
];
