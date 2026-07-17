import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/board_bloc.dart';
import '../../domain/entities/task_entity.dart';
import 'task_details_dialog.dart';

class TaskCard extends StatelessWidget {
  final TaskEntity task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBgColor = theme.cardColor;

    return Draggable<TaskEntity>(
      data: task,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        color: Colors.transparent,
        child: Container(
          width: 284,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outline, width: 1.5),
          ),
          child: _CardContent(task: task),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.2,
        child: Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            child: _CardContent(task: task),
          ),
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: cardBgColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: theme.colorScheme.outline, width: 1),
        ),
        child: InkWell(
          onTap: () {
            final bloc = context.read<BoardBloc>();
            showDialog(
              context: context,
              builder: (context) => BlocProvider.value(
                value: bloc,
                child: TaskDetailsDialog(task: task),
              ),
            );
          },
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.all(12),
            child: _CardContent(task: task),
          ),
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final TaskEntity task;
  const _CardContent({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _PriorityIcon(priority: task.priority),
            const SizedBox(width: 8),
            Text(
              task.key,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            if (task.assigneeName != null && task.assigneeName != 'Unassigned')
              CircleAvatar(
                radius: 10,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                child: Text(
                  task.assigneeName![0],
                  style: TextStyle(
                    color: theme.colorScheme.primary, 
                    fontSize: 8, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              )
            else
              Icon(
                Icons.account_circle, 
                size: 20, 
                color: theme.colorScheme.onSurface.withOpacity(0.3)
              ),
          ],
        ),
      ],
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
