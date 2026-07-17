import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/board_bloc.dart';
import '../bloc/board_event.dart';
import '../bloc/board_state.dart';

class TaskDetailsDialog extends StatefulWidget {
  final TaskEntity task;

  const TaskDetailsDialog({super.key, required this.task});

  @override
  State<TaskDetailsDialog> createState() => _TaskDetailsDialogState();
}

class _TaskDetailsDialogState extends State<TaskDetailsDialog> {
  bool _isEditingTitle = false;
  bool _isEditingDesc = false;
  bool _isAddingSubtask = false;

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _subtaskController = TextEditingController();
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task.title;
    _descController.text = widget.task.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subtaskController.dispose();
    _commentController.dispose();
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

    return Dialog(
      backgroundColor: theme.cardColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 1000,
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(24),
        child: BlocBuilder<BoardBloc, BoardState>(
          builder: (context, state) {
            TaskEntity currentTask = widget.task;
            if (state is BoardLoaded) {
              currentTask = state.tasks.firstWhere((t) => t.id == widget.task.id, orElse: () => widget.task);
            }

            return Column(
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.check_box, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      currentTask.key, 
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                      ),
                    ),
                    const Spacer(),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
                const Divider(),
                
                // Content
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Content Panel (Summary, Description, Subtasks, Activity)
                      Expanded(
                        flex: 3,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(right: 24, top: 12, bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title / Summary (Click to edit)
                              _isEditingTitle
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _titleController,
                                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 22),
                                            decoration: const InputDecoration(
                                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.check, color: Colors.green),
                                          onPressed: () {
                                            if (_titleController.text.trim().isNotEmpty) {
                                              context.read<BoardBloc>().add(
                                                UpdateTaskDetailsRequested(currentTask.id, title: _titleController.text.trim()),
                                              );
                                              setState(() => _isEditingTitle = false);
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            _titleController.text = currentTask.title;
                                            setState(() => _isEditingTitle = false);
                                          },
                                        ),
                                      ],
                                    )
                                  : InkWell(
                                      onTap: () => setState(() => _isEditingTitle = true),
                                      borderRadius: BorderRadius.circular(4),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                        child: Text(
                                          currentTask.title,
                                          style: theme.textTheme.headlineMedium?.copyWith(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                              const SizedBox(height: 24),
                              
                              // Description (Click to edit)
                              const _SectionTitle(title: 'Description'),
                              const SizedBox(height: 8),
                              _isEditingDesc
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        TextField(
                                          controller: _descController,
                                          maxLines: 4,
                                          style: theme.textTheme.bodyMedium,
                                          decoration: const InputDecoration(
                                            contentPadding: EdgeInsets.all(12),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            ElevatedButton(
                                              onPressed: () {
                                                context.read<BoardBloc>().add(
                                                  UpdateTaskDetailsRequested(currentTask.id, description: _descController.text.trim()),
                                                );
                                                setState(() => _isEditingDesc = false);
                                              },
                                              child: const Text('Save'),
                                            ),
                                            const SizedBox(width: 8),
                                            TextButton(
                                              onPressed: () {
                                                _descController.text = currentTask.description ?? '';
                                                setState(() => _isEditingDesc = false);
                                              },
                                              child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7))),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : InkWell(
                                      onTap: () {
                                        _descController.text = currentTask.description ?? '';
                                        setState(() => _isEditingDesc = true);
                                      },
                                      borderRadius: BorderRadius.circular(4),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.transparent),
                                        ),
                                        child: Text(
                                          currentTask.description?.isNotEmpty == true
                                              ? currentTask.description!
                                              : 'Add a description...',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: currentTask.description?.isNotEmpty == true
                                                ? null
                                                : theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                                          ),
                                        ),
                                      ),
                                    ),
                              const SizedBox(height: 32),
                              
                              // Subtasks Section
                              const _SectionTitle(title: 'Subtasks'),
                              const SizedBox(height: 12),
                              if (currentTask.subtasks.isNotEmpty)
                                Column(
                                  children: currentTask.subtasks.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final sub = entry.value;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 6.0),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: Checkbox(
                                              value: sub.isDone,
                                              onChanged: (val) {
                                                if (val != null) {
                                                  context.read<BoardBloc>().add(
                                                    ToggleSubtaskRequested(currentTask.id, idx, val),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            sub.title,
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              decoration: sub.isDone ? TextDecoration.lineThrough : null,
                                              color: sub.isDone
                                                  ? theme.textTheme.bodyMedium?.color?.withOpacity(0.5)
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              const SizedBox(height: 8),
                              
                              // Add Subtask Box
                              _isAddingSubtask
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 38,
                                            child: TextField(
                                              controller: _subtaskController,
                                              style: theme.textTheme.bodyMedium,
                                              decoration: const InputDecoration(
                                                hintText: 'What needs to be done?',
                                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              ),
                                              onSubmitted: (val) {
                                                if (val.trim().isNotEmpty) {
                                                  context.read<BoardBloc>().add(AddSubtaskRequested(currentTask.id, val.trim()));
                                                  _subtaskController.clear();
                                                  setState(() => _isAddingSubtask = false);
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.check, color: Colors.green),
                                          onPressed: () {
                                            if (_subtaskController.text.trim().isNotEmpty) {
                                              context.read<BoardBloc>().add(
                                                AddSubtaskRequested(currentTask.id, _subtaskController.text.trim()),
                                              );
                                              _subtaskController.clear();
                                              setState(() => _isAddingSubtask = false);
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () => setState(() => _isAddingSubtask = false),
                                        ),
                                      ],
                                    )
                                  : TextButton.icon(
                                      onPressed: () => setState(() => _isAddingSubtask = true),
                                      icon: const Icon(Icons.add, size: 18),
                                      label: const Text('Add subtask'),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      ),
                                    ),
                              const SizedBox(height: 32),
                              
                              // Comment Activity
                              const _SectionTitle(title: 'Activity'),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                    child: Text(
                                      'JD',
                                      style: TextStyle(color: theme.colorScheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _commentController,
                                      style: theme.textTheme.bodyMedium,
                                      decoration: const InputDecoration(
                                        hintText: 'Add a comment...',
                                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                      onSubmitted: (val) {
                                        if (val.trim().isNotEmpty) {
                                          context.read<BoardBloc>().add(
                                                AddCommentRequested(currentTask.id, val.trim(), 'John Doe'),
                                              );
                                          _commentController.clear();
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (_commentController.text.trim().isNotEmpty) {
                                        context.read<BoardBloc>().add(
                                              AddCommentRequested(currentTask.id, _commentController.text.trim(), 'John Doe'),
                                            );
                                        _commentController.clear();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(80, 38),
                                    ),
                                    child: const Text('Save'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              
                              // Comments Stream
                              ...currentTask.comments.reversed.map((cmt) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                        child: Text(
                                          cmt.author[0],
                                          style: TextStyle(
                                            color: theme.colorScheme.primary,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  cmt.author,
                                                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _formatTimestamp(cmt.timestamp),
                                                  style: theme.textTheme.bodySmall?.copyWith(
                                                    fontSize: 10,
                                                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(cmt.text, style: theme.textTheme.bodyMedium),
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
                      const VerticalDivider(),
                      
                      // Right Content Panel (Details sidebar: Status, Assignee, Priority)
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(left: 24, top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Status Field Picker
                              _buildDetailField(
                                'Status',
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: theme.colorScheme.outline, width: 1.5),
                                    borderRadius: BorderRadius.circular(4),
                                    color: theme.colorScheme.background,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<TaskStatus>(
                                      value: currentTask.status,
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
                                          context.read<BoardBloc>().add(
                                                UpdateTaskDetailsRequested(currentTask.id, status: val),
                                              );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              
                              // Assignee Field Picker
                              _buildDetailField(
                                'Assignee',
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: theme.colorScheme.outline, width: 1.5),
                                    borderRadius: BorderRadius.circular(4),
                                    color: theme.colorScheme.background,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: currentTask.assigneeName ?? 'Unassigned',
                                      dropdownColor: theme.cardColor,
                                      style: theme.textTheme.bodyMedium,
                                      isExpanded: true,
                                      items: ['Unassigned', 'John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Miller']
                                          .map((name) {
                                        return DropdownMenuItem(
                                          value: name,
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 8,
                                                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                                child: Text(
                                                  name[0],
                                                  style: TextStyle(color: theme.colorScheme.primary, fontSize: 8),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(name),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          context.read<BoardBloc>().add(
                                                UpdateTaskDetailsRequested(
                                                  currentTask.id,
                                                  assigneeName: val == 'Unassigned' ? null : val,
                                                ),
                                              );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              
                              // Priority Field Picker
                              _buildDetailField(
                                'Priority',
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: theme.colorScheme.outline, width: 1.5),
                                    borderRadius: BorderRadius.circular(4),
                                    color: theme.colorScheme.background,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<TaskPriority>(
                                      value: currentTask.priority,
                                      dropdownColor: theme.cardColor,
                                      style: theme.textTheme.bodyMedium,
                                      isExpanded: true,
                                      items: TaskPriority.values.map((priority) {
                                        return DropdownMenuItem(
                                          value: priority,
                                          child: Row(
                                            children: [
                                              Icon(
                                                priority == TaskPriority.urgent || priority == TaskPriority.high
                                                    ? Icons.arrow_upward
                                                    : Icons.arrow_downward,
                                                size: 14,
                                                color: priority == TaskPriority.urgent || priority == TaskPriority.high
                                                    ? Colors.red
                                                    : Colors.blue,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(priority.name.toUpperCase()),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          context.read<BoardBloc>().add(
                                                UpdateTaskDetailsRequested(currentTask.id, priority: val),
                                              );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              
                              _buildDetailField(
                                'Created',
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                  child: Text(
                                    currentTask.createdAt.toString().split('.').first,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, Widget child) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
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
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title, 
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }
}
