import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_event.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import 'package:niagara_ems/features/auth/domain/entities/user_entity.dart';

class _SidebarItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;

  const _SidebarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
}

class ShellPage extends StatelessWidget {
  final Widget child;
  const ShellPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    final theme = Theme.of(context);
    
    // Read the logged in user role from AuthBloc
    final authState = context.watch<AuthBloc>().state;
    final UserRole role = authState is AuthAuthenticated ? authState.user.role : UserRole.md;

    final allItems = [
      const _SidebarItem(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'Dashboard', route: '/'),
      const _SidebarItem(icon: Icons.view_kanban_outlined, selectedIcon: Icons.view_kanban, label: 'Board', route: '/board'),
      const _SidebarItem(icon: Icons.calendar_today_outlined, selectedIcon: Icons.calendar_today, label: 'Calendar', route: '/calendar'),
      const _SidebarItem(icon: Icons.list_alt_outlined, selectedIcon: Icons.list_alt, label: 'Backlog', route: '/backlog'),
      const _SidebarItem(icon: Icons.people_outline, selectedIcon: Icons.people, label: 'Employees', route: '/employees'),
      const _SidebarItem(icon: Icons.bar_chart_outlined, selectedIcon: Icons.bar_chart, label: 'Reports', route: '/reports'),
      const _SidebarItem(icon: Icons.location_on_outlined, selectedIcon: Icons.location_on, label: 'Site Visits', route: '/site-visits'),
      const _SidebarItem(icon: Icons.event_busy_outlined, selectedIcon: Icons.event_busy, label: 'Leaves', route: '/leaves'),
      const _SidebarItem(icon: Icons.badge_outlined, selectedIcon: Icons.badge, label: 'ZingHR', route: '/zing-hr'),
      const _SidebarItem(icon: Icons.fingerprint_outlined, selectedIcon: Icons.fingerprint, label: 'COSEC', route: '/cosec'),
      const _SidebarItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: 'Settings', route: '/settings'),
    ];

    // Filter sidebar navigation items based on UserRole
    final allowedItems = allItems.where((item) {
      if (role == UserRole.employee) {
        if (item.route == '/employees' || item.route == '/reports' || item.route == '/site-visits') {
          return false;
        }
      }
      return true;
    }).toList();

    // Compute active selection index dynamically
    final int? selectedIndex = allowedItems.any((item) => location == item.route || (item.route != '/' && location.startsWith(item.route)))
        ? allowedItems.indexWhere((item) => location == item.route || (item.route != '/' && location.startsWith(item.route)))
        : null;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          NavigationRail(
            backgroundColor: theme.colorScheme.surface,
            elevation: 1,
            extended: MediaQuery.of(context).size.width > 1200,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_graph, color: theme.colorScheme.primary, size: 32),
                  if (MediaQuery.of(context).size.width > 1200) ...[
                    const SizedBox(width: 12),
                    Text(
                      'NIAGARA EMS',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ]
                ],
              ),
            ),
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              context.go(allowedItems[index].route);
            },
            destinations: allowedItems.map((item) {
              return NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon, color: theme.colorScheme.primary),
                label: Text(item.label),
              );
            }).toList(),
            trailing: Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.logout, color: theme.colorScheme.onSurface.withOpacity(0.7)),
                    onPressed: () {
                      context.read<AuthBloc>().add(LogoutRequested());
                      context.go('/login');
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(bottom: BorderSide(color: theme.dividerColor)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _getPageTitle(location),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.search, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                      const SizedBox(width: 20),
                      IconButton(
                        icon: Icon(Icons.notifications_none, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                        onPressed: () {},
                      ),
                      const SizedBox(width: 20),
                      InkWell(
                        onTap: () => context.go('/profile'),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: theme.colorScheme.primary,
                          child: const Text('JD', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPageTitle(String location) {
    if (location == '/') return 'Dashboard Overview';
    if (location.startsWith('/board')) return 'Kanban Board';
    if (location.startsWith('/calendar')) return 'Schedule';
    if (location.startsWith('/backlog')) return 'Backlog';
    if (location.startsWith('/employees')) return 'Employee Directory';
    if (location.startsWith('/reports')) return 'Project Reports';
    if (location.startsWith('/site-visits')) return 'Site Visits';
    if (location.startsWith('/leaves')) return 'Leave Requests';
    if (location.startsWith('/zing-hr')) return 'ZingHR Portal';
    if (location.startsWith('/cosec')) return 'COSEC Biometrics';
    if (location.startsWith('/settings')) return 'Settings';
    if (location.startsWith('/profile')) return 'My Profile';
    return 'Niagara EMS';
  }
}
