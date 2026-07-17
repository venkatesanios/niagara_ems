import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import 'package:niagara_ems/features/auth/domain/entities/user_entity.dart';
import '../../domain/entities/task_entity.dart';

class CreateTaskDialog extends StatefulWidget {
  const CreateTaskDialog({super.key});

  @override
  State<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<CreateTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  TaskStatus _selectedStatus = TaskStatus.todo;
  TaskPriority _selectedPriority = TaskPriority.medium;
  String _assigneeName = 'Unassigned';

  final List<String> _assignees = ['Unassigned', 'John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Miller'];

  @override
  void initState() {
    super.initState();
    // Pre-populate assignee with the logged-in employee's name if applicable
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user.role == UserRole.employee) {
      _assigneeName = authState.user.name;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final bool isEmployee = authState is AuthAuthenticated && authState.user.role == UserRole.employee;

    // Limit assignee items if the logged-in user is an employee
    final allowedAssignees = isEmployee ? [_assigneeName] : _assignees;

    return Dialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Issue',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Title Field
                Text(
                  'Summary *',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  style: theme.textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Provide a brief summary of the issue',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Summary is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                
                // Description Field
                Text(
                  'Description',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  style: theme.textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Describe the issue in detail...',
                  ),
                ),
                const SizedBox(height: 20),

                // Row for Status and Priority
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status',
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<TaskStatus>(
                            value: _selectedStatus,
                            dropdownColor: theme.cardColor,
                            style: theme.textTheme.bodyMedium,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: TaskStatus.values.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status.name.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedStatus = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Priority',
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<TaskPriority>(
                            value: _selectedPriority,
                            dropdownColor: theme.cardColor,
                            style: theme.textTheme.bodyMedium,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: TaskPriority.values.map((priority) {
                              return DropdownMenuItem(
                                value: priority,
                                child: Text(priority.name.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedPriority = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Assignee Pick
                Text(
                  'Assignee',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _assigneeName,
                  dropdownColor: theme.cardColor,
                  style: theme.textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: allowedAssignees.map((name) {
                    return DropdownMenuItem(
                      value: name,
                      child: Text(name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _assigneeName = val);
                  },
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel', 
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final number = 100 + DateTime.now().millisecond % 900;
                          final newTask = TaskEntity(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            title: _titleController.text.trim(),
                            description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
                            status: _selectedStatus,
                            priority: _selectedPriority,
                            assigneeName: _assigneeName == 'Unassigned' ? null : _assigneeName,
                            projectKey: 'NEM',
                            taskNumber: number,
                            createdAt: DateTime.now(),
                            subtasks: const [],
                            comments: const [],
                          );
                          Navigator.pop(context, newTask);
                        }
                      },
                      child: const Text('Create'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
