import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/splash_screen.dart';
import 'route_helpers.dart';

final List<RouteBase> authRoutes = [
  GoRoute(
    path: '/splash',
    pageBuilder: (context, state) => fastPage(state, const SplashScreen()),
  ),
  GoRoute(
    path: '/login',
    pageBuilder: (context, state) => fastPage(state, const LoginScreen()),
  ),
];
