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

class BacklogPage extends StatefulWidget {
  const BacklogPage({super.key});

  @override
  State<BacklogPage> createState() => _BacklogPageState();
}

class _BacklogPageState extends State<BacklogPage> {
  TaskEntity? _selectedTask;
  final _quickCreateController = TextEditingController();
  final _subtaskController = TextEditingController();
  final _commentController = TextEditingController();

  bool _isEditingTitle = false;
  bool _isEditingDesc = false;
  bool _isAddingSubtask = false;

  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _quickCreateController.dispose();
    _subtaskController.dispose();
    _commentController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 10) return 'just now';
    if (diff.inMinutes < 1) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Read the logged in user details from AuthBloc
    final authState = context.read<AuthBloc>().state;
    final bool isEmployee = authState is AuthAuthenticated && authState.user.role == UserRole.employee;
    final String currentUserName = authState is AuthAuthenticated ? authState.user.name : '';

    return BlocProvider(
      create: (context) => BoardBloc(getIt())..add(LoadBoardTasks()),
      child: Scaffold(
        body: BlocBuilder<BoardBloc, BoardState>(
          builder: (context, state) {
            if (state is BoardLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is BoardLoaded) {
              final tasks = state.tasks;
              final backlogTasks = tasks.where((t) => t.status == TaskStatus.backlog).toList();

              // Filter backlog tasks dynamically for employees
              final filteredBacklogTasks = isEmployee
                  ? backlogTasks.where((t) => t.assigneeName == currentUserName).toList()
                  : backlogTasks;

              // Update selected task reference to the latest version from Bloc
              TaskEntity? activeTask;
              if (_selectedTask != null) {
                final found = tasks.where((t) => t.id == _selectedTask!.id);
                if (found.isNotEmpty) {
                  activeTask = found.first;
                }
              }

              return Row(
                children: [
                  // Left Side: Backlog Issues List
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Backlog',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${filteredBacklogTasks.length} issues in backlog',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Quick Create Issue Bar
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              border: Border.all(color: theme.colorScheme.outline, width: 1.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Builder(
                              builder: (context) => TextField(
                                controller: _quickCreateController,
                                style: theme.textTheme.bodyMedium,
                                decoration: const InputDecoration(
                                  hintText: '+ Create issue (Type summary and press Enter)',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                  filled: false,
                                ),
                                onSubmitted: (val) {
                                  if (val.trim().isNotEmpty) {
                                    final number = 100 + DateTime.now().millisecond % 900;
                                    final newTask = TaskEntity(
                                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                                      title: val.trim(),
                                      status: TaskStatus.backlog,
                                      priority: TaskPriority.medium,
                                      assigneeName: isEmployee ? currentUserName : null,
                                      projectKey: 'NEM',
                                      taskNumber: number,
                                      createdAt: DateTime.now(),
                                      subtasks: const [],
                                      comments: const [],
                                    );
                                    context.read<BoardBloc>().add(CreateTaskRequested(newTask));
                                    _quickCreateController.clear();
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Issues List
                          Expanded(
                            child: filteredBacklogTasks.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.checklist, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Your backlog is empty',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: filteredBacklogTasks.length,
                                    itemBuilder: (context, index) {
                                      final task = filteredBacklogTasks[index];
                                      final isSelected = activeTask?.id == task.id;
                                      return Card(
                                        color: isSelected
                                            ? (isDark ? Colors.blue[900]?.withOpacity(0.2) : Colors.blue[50]?.withOpacity(0.7))
                                            : theme.cardColor,
                                        margin: const EdgeInsets.only(bottom: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4),
                                          side: BorderSide(
                                            color: isSelected
                                                ? theme.colorScheme.primary
                                                : theme.colorScheme.outline,
                                            width: isSelected ? 1.5 : 1,
                                          ),
                                        ),
                                        child: InkWell(
                                          onTap: () {
                                            setState(() {
                                              _selectedTask = task;
                                              _isEditingTitle = false;
                                              _isEditingDesc = false;
                                              _titleController.text = task.title;
                                              _descController.text = task.description ?? '';
                                            });
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                            child: Row(
                                              children: [
                                                _PriorityIcon(priority: task.priority),
                                                const SizedBox(width: 12),
                                                Text(
                                                  task.key,
                                                  style: theme.textTheme.bodyMedium?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: Text(
                                                    task.title,
                                                    style: theme.textTheme.bodyMedium,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (task.assigneeName != null)
                                                  CircleAvatar(
                                                    radius: 10,
                                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                                    child: Text(
                                                      task.assigneeName![0],
                                                      style: TextStyle(color: theme.colorScheme.primary, fontSize: 8, fontWeight: FontWeight.bold),
                                                    ),
                                                  )
                                                else
                                                  Icon(Icons.account_circle, size: 20, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  
                  // Right Side: Details Preview Panel
                  Container(
                    width: 450,
                    color: isDark ? theme.cardColor : Colors.grey[50],
                    child: activeTask == null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.description_outlined, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.2)),
                                const SizedBox(height: 16),
                                Text(
                                  'Select an issue to view details',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Builder(
                            builder: (context) => SingleChildScrollView(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Detail header (Key)
                                  Row(
                                    children: [
                                      const Icon(Icons.check_box, color: Colors.blue, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        activeTask!.key,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () => setState(() => _selectedTask = null),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 16),

                                  // Click-to-edit Title
                                  _isEditingTitle
                                      ? Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: _titleController,
                                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                                decoration: const InputDecoration(
                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: const Icon(Icons.check, color: Colors.green),
                                              onPressed: () {
                                                if (_titleController.text.trim().isNotEmpty) {
                                                  context.read<BoardBloc>().add(
                                                        UpdateTaskDetailsRequested(activeTask!.id, title: _titleController.text.trim()),
                                                      );
                                                  setState(() => _isEditingTitle = false);
                                                }
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.close),
                                              onPressed: () {
                                                _titleController.text = activeTask!.title;
                                                setState(() => _isEditingTitle = false);
                                              },
                                            ),
                                          ],
                                        )
                                      : InkWell(
                                          onTap: () => setState(() => _isEditingTitle = true),
                                          borderRadius: BorderRadius.circular(4),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Text(
                                              activeTask!.title,
                                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                                            ),
                                          ),
                                        ),
                                  const SizedBox(height: 24),

                                  // Status drop down
                                  _buildSidebarPicker(
                                    context,
                                    'STATUS',
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<TaskStatus>(
                                        value: activeTask!.status,
                                        dropdownColor: theme.cardColor,
                                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                        isExpanded: true,
                                        items: TaskStatus.values.map((status) {
                                          return DropdownMenuItem(
                                            value: status,
                                            child: Text(status.name.toUpperCase()),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            context.read<BoardBloc>().add(UpdateTaskDetailsRequested(activeTask!.id, status: val));
                                          }
                                        },
                                      ),
                                    ),
                                  ),

                                  // Assignee drop down
                                  _buildSidebarPicker(
                                    context,
                                    'ASSIGNEE',
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: activeTask!.assigneeName ?? 'Unassigned',
                                        dropdownColor: theme.cardColor,
                                        style: theme.textTheme.bodyMedium,
                                        isExpanded: true,
                                        items: (isEmployee ? [currentUserName] : ['Unassigned', 'John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Miller'])
                                            .map((name) {
                                          return DropdownMenuItem(
                                            value: name,
                                            child: Text(name),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            context.read<BoardBloc>().add(
                                                  UpdateTaskDetailsRequested(
                                                    activeTask!.id,
                                                    assigneeName: val == 'Unassigned' ? null : val,
                                                  ),
                                                );
                                          }
                                        },
                                      ),
                                    ),
                                  ),

                                  // Priority drop down
                                  _buildSidebarPicker(
                                    context,
                                    'PRIORITY',
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<TaskPriority>(
                                        value: activeTask!.priority,
                                        dropdownColor: theme.cardColor,
                                        style: theme.textTheme.bodyMedium,
                                        isExpanded: true,
                                        items: TaskPriority.values.map((priority) {
                                          return DropdownMenuItem(
                                            value: priority,
                                            child: Text(priority.name.toUpperCase()),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            context.read<BoardBloc>().add(UpdateTaskDetailsRequested(activeTask!.id, priority: val));
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 16),

                                  // Description (Click to edit)
                                  Text('DESCRIPTION', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6))),
                                  const SizedBox(height: 8),
                                  _isEditingDesc
                                      ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextField(
                                              controller: _descController,
                                              maxLines: 3,
                                              style: theme.textTheme.bodyMedium,
                                              decoration: const InputDecoration(
                                                contentPadding: EdgeInsets.all(8),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                ElevatedButton(
                                                  onPressed: () {
                                                    context.read<BoardBloc>().add(
                                                          UpdateTaskDetailsRequested(activeTask!.id, description: _descController.text.trim()),
                                                        );
                                                    setState(() => _isEditingDesc = false);
                                                  },
                                                  style: ElevatedButton.styleFrom(minimumSize: const Size(60, 30)),
                                                  child: const Text('Save', style: TextStyle(fontSize: 12)),
                                                ),
                                                const SizedBox(width: 8),
                                                TextButton(
                                                  onPressed: () {
                                                    _descController.text = activeTask!.description ?? '';
                                                    setState(() => _isEditingDesc = false);
                                                  },
                                                  child: Text('Cancel', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.7))),
                                                ),
                                              ],
                                            ),
                                          ],
                                        )
                                      : InkWell(
                                          onTap: () {
                                            _descController.text = activeTask!.description ?? '';
                                            setState(() => _isEditingDesc = true);
                                          },
                                          borderRadius: BorderRadius.circular(4),
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              activeTask!.description?.isNotEmpty == true ? activeTask!.description! : 'Add a description...',
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                color: activeTask!.description?.isNotEmpty == true ? null : theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                                              ),
                                            ),
                                          ),
                                        ),
                                  const SizedBox(height: 24),

                                  // Subtasks
                                  Text('SUBTASKS', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6))),
                                  const SizedBox(height: 8),
                                  ...activeTask!.subtasks.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final sub = entry.value;
                                    return Row(
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: Checkbox(
                                            value: sub.isDone,
                                            onChanged: (val) {
                                              if (val != null) {
                                                context.read<BoardBloc>().add(ToggleSubtaskRequested(activeTask!.id, idx, val));
                                              }
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          sub.title,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 13,
                                            decoration: sub.isDone ? TextDecoration.lineThrough : null,
                                            color: sub.isDone ? theme.textTheme.bodyMedium?.color?.withOpacity(0.5) : null,
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                  const SizedBox(height: 8),
                                  _isAddingSubtask
                                      ? Row(
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 32,
                                                child: TextField(
                                                  controller: _subtaskController,
                                                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                                                  decoration: const InputDecoration(
                                                    hintText: 'Add subtask...',
                                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  ),
                                                  onSubmitted: (val) {
                                                    if (val.trim().isNotEmpty) {
                                                      context.read<BoardBloc>().add(AddSubtaskRequested(activeTask!.id, val.trim()));
                                                      _subtaskController.clear();
                                                      setState(() => _isAddingSubtask = false);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.check, size: 16, color: Colors.green),
                                              onPressed: () {
                                                if (_subtaskController.text.trim().isNotEmpty) {
                                                  context.read<BoardBloc>().add(AddSubtaskRequested(activeTask!.id, _subtaskController.text.trim()));
                                                  _subtaskController.clear();
                                                  setState(() => _isAddingSubtask = false);
                                                }
                                              },
                                            ),
                                          ],
                                        )
                                      : TextButton.icon(
                                          onPressed: () => setState(() => _isAddingSubtask = true),
                                          icon: const Icon(Icons.add, size: 16),
                                          label: const Text('Add subtask', style: TextStyle(fontSize: 12)),
                                        ),
                                  const SizedBox(height: 24),

                                  // Comments
                                  Text('COMMENTS', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6))),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 36,
                                          child: TextField(
                                            controller: _commentController,
                                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                                            decoration: const InputDecoration(
                                              hintText: 'Add comment...',
                                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          if (_commentController.text.trim().isNotEmpty) {
                                            context.read<BoardBloc>().add(AddCommentRequested(activeTask!.id, _commentController.text.trim(), 'John Doe'));
                                            _commentController.clear();
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(minimumSize: const Size(60, 36)),
                                        child: const Text('Save', style: TextStyle(fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ...activeTask!.comments.reversed.map((cmt) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            radius: 12,
                                            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                            child: Text(cmt.author[0], style: TextStyle(color: theme.colorScheme.primary, fontSize: 8)),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(cmt.author, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 12)),
                                                Text(cmt.text, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              );
            }
            return const Center(child: Text('Failed to load backlog'));
          },
        ),
      ),
    );
  }

  Widget _buildSidebarPicker(BuildContext context, String label, Widget child) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label, 
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold, 
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline, width: 1.5),
              borderRadius: BorderRadius.circular(4),
              color: theme.cardColor,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _PriorityIcon extends StatelessWidget {
  final TaskPriority priority;
  const _PriorityIcon({required this.priority});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (priority) {
      case TaskPriority.low:
        icon = Icons.arrow_downward;
        color = Colors.blue;
        break;
      case TaskPriority.medium:
        icon = Icons.menu;
        color = Colors.orange;
        break;
      case TaskPriority.high:
        icon = Icons.arrow_upward;
        color = Colors.redAccent;
        break;
      case TaskPriority.urgent:
        icon = Icons.double_arrow;
        color = Colors.red;
        break;
    }
    return Icon(icon, color: color, size: 14);
  }
}
