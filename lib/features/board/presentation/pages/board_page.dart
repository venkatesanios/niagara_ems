import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:niagara_ems/core/di/injection.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import 'package:niagara_ems/features/auth/domain/entities/user_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/board_bloc.dart';
import '../bloc/board_event.dart';
import '../bloc/board_state.dart';
import '../widgets/board_column_widget.dart';
import '../widgets/create_task_dialog.dart';

class BoardPage extends StatefulWidget {
  const BoardPage({super.key});

  @override
  State<BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<BoardPage> {
  String _searchQuery = '';
  bool _onlyMyTasks = false;
  bool _highPriorityOnly = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final bool isEmployee = authState is AuthAuthenticated && authState.user.role == UserRole.employee;

    return BlocProvider(
      create: (context) => BoardBloc(getIt())..add(LoadBoardTasks()),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 12.0),
              child: Row(
                children: [
                  Text(
                    'Development Board', 
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  const Spacer(),
                  Builder(
                    builder: (context) => ElevatedButton.icon(
                      onPressed: () async {
                        final newTask = await showDialog<TaskEntity>(
                          context: context,
                          builder: (context) => const CreateTaskDialog(),
                        );
                        if (newTask != null && context.mounted) {
                          context.read<BoardBloc>().add(CreateTaskRequested(newTask));
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create Issue'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(140, 40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Filters Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Row(
                children: [
                  // Search Board
                  SizedBox(
                    width: 240,
                    height: 38,
                    child: TextField(
                      style: theme.textTheme.bodyMedium,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search board...',
                        prefixIcon: Icon(Icons.search, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        filled: true,
                        fillColor: theme.cardColor,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: theme.colorScheme.outline, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Filter by "Only My Tasks" (Hide if already restricted as employee)
                  if (!isEmployee) ...[
                    FilterChip(
                      label: const Text('Only My Tasks'),
                      selected: _onlyMyTasks,
                      labelStyle: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: _onlyMyTasks ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) => setState(() => _onlyMyTasks = val),
                    ),
                    const SizedBox(width: 8),
                  ],
                  
                  // Filter by "High Priority"
                  FilterChip(
                    label: const Text('High Priority'),
                    selected: _highPriorityOnly,
                    labelStyle: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: _highPriorityOnly ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) => setState(() => _highPriorityOnly = val),
                  ),
                  
                  const SizedBox(width: 16),
                  if (_searchQuery.isNotEmpty || (!isEmployee && _onlyMyTasks) || _highPriorityOnly)
                    TextButton(
                      onPressed: () => setState(() {
                        _searchQuery = '';
                        _onlyMyTasks = false;
                        _highPriorityOnly = false;
                      }),
                      child: Text(
                        'Clear filters', 
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Kanban Board
            Expanded(
              child: BlocBuilder<BoardBloc, BoardState>(
                builder: (context, state) {
                  if (state is BoardLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is BoardLoaded) {
                    return _buildBoard(state.tasks, theme);
                  }
                  return const Center(child: Text('Failed to load board'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(List<TaskEntity> tasks, ThemeData theme) {
    // Read user details from AuthBloc
    final authState = context.read<AuthBloc>().state;
    final bool isEmployee = authState is AuthAuthenticated && authState.user.role == UserRole.employee;
    final String currentUserName = authState is AuthAuthenticated ? authState.user.name : '';

    // Filter tasks dynamically
    final filtered = tasks.where((task) {
      // Employees only see their own assigned tasks
      if (isEmployee && task.assigneeName != currentUserName) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = task.title.toLowerCase().contains(query);
        final matchKey = task.key.toLowerCase().contains(query);
        final matchDesc = task.description?.toLowerCase().contains(query) ?? false;
        if (!matchTitle && !matchKey && !matchDesc) return false;
      }
      if (!isEmployee && _onlyMyTasks && task.assigneeName != 'John Doe') {
        return false;
      }
      if (_highPriorityOnly && task.priority != TaskPriority.high && task.priority != TaskPriority.urgent) {
        return false;
      }
      return true;
    }).toList();

    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        BoardColumnWidget(
          title: 'BACKLOG',
          status: TaskStatus.backlog,
          tasks: filtered.where((t) => t.status == TaskStatus.backlog).toList(),
          color: isDark ? AppColors.backlogDark : AppColors.backlogLight,
        ),
        BoardColumnWidget(
          title: 'TODO',
          status: TaskStatus.todo,
          tasks: filtered.where((t) => t.status == TaskStatus.todo).toList(),
          color: isDark ? AppColors.todoDark : AppColors.todoLight,
        ),
        BoardColumnWidget(
          title: 'IN PROGRESS',
          status: TaskStatus.inProgress,
          tasks: filtered.where((t) => t.status == TaskStatus.inProgress).toList(),
          color: isDark ? AppColors.inProgressDark : AppColors.inProgressLight,
        ),
        BoardColumnWidget(
          title: 'REVIEW',
          status: TaskStatus.review,
          tasks: filtered.where((t) => t.status == TaskStatus.review).toList(),
          color: isDark ? AppColors.reviewDark : AppColors.reviewLight,
        ),
        BoardColumnWidget(
          title: 'TESTING',
          status: TaskStatus.testing,
          tasks: filtered.where((t) => t.status == TaskStatus.testing).toList(),
          color: isDark ? AppColors.testingDark : AppColors.testingLight,
        ),
        BoardColumnWidget(
          title: 'DONE',
          status: TaskStatus.done,
          tasks: filtered.where((t) => t.status == TaskStatus.done).toList(),
          color: isDark ? AppColors.doneDark : AppColors.doneLight,
        ),
      ],
    );
  }
}
