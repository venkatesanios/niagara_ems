import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/shell_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/board/presentation/pages/board_page.dart';
import '../../features/board/presentation/pages/backlog_page.dart';
import '../../features/employees/presentation/pages/employee_list_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/site_visits/presentation/pages/site_visit_list_page.dart';
import '../../features/leave_management/presentation/pages/leave_request_page.dart';
import '../../features/calendar/presentation/pages/calendar_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/zing_hr/presentation/pages/zing_hr_page.dart';
import '../../features/cosec/presentation/pages/cosec_page.dart';

class AppRouter {
  static const String login = '/login';
  static const String dashboard = '/';
  static const String board = '/board';
  static const String backlog = '/backlog';
  static const String employees = '/employees';
  static const String reports = '/reports';
  static const String siteVisits = '/site-visits';
  static const String leaves = '/leaves';
  static const String calendar = '/calendar';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String zingHr = '/zing-hr';
  static const String cosec = '/cosec';

  static final router = GoRouter(
    initialLocation: login,
    routes: [
      GoRoute(
        path: login,
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellPage(child: child),
        routes: [
          GoRoute(
            path: dashboard,
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: board,
            builder: (context, state) => const BoardPage(),
          ),
          GoRoute(
            path: backlog,
            builder: (context, state) => const BacklogPage(),
          ),
          GoRoute(
            path: employees,
            builder: (context, state) => const EmployeeListPage(),
          ),
          GoRoute(
            path: reports,
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: siteVisits,
            builder: (context, state) => const SiteVisitListPage(),
          ),
          GoRoute(
            path: leaves,
            builder: (context, state) => const LeaveRequestPage(),
          ),
          GoRoute(
            path: calendar,
            builder: (context, state) => const CalendarPage(),
          ),
          GoRoute(
            path: settings,
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: profile,
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: zingHr,
            builder: (context, state) => const ZingHrPage(),
          ),
          GoRoute(
            path: cosec,
            builder: (context, state) => const CosecPage(),
          ),
        ],
      ),
    ],
  );
}

