import 'package:go_router/go_router.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/procedures/ui/procedures_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/reports/ui/reports_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/procedures',
      builder: (context, state) => const ProceduresScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
  ],
);
