import 'package:equatable/equatable.dart';

enum TaskStatus { backlog, todo, inProgress, review, testing, done, support }
enum TaskPriority { low, medium, high, urgent }

class TaskComment extends Equatable {
  final String author;
  final String text;
  final DateTime timestamp;

  const TaskComment({
    required this.author,
    required this.text,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [author, text, timestamp];
}

class TaskSubtask extends Equatable {
  final String title;
  final bool isDone;

  const TaskSubtask({
    required this.title,
    this.isDone = false,
  });

  TaskSubtask copyWith({String? title, bool? isDone}) {
    return TaskSubtask(
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  List<Object?> get props => [title, isDone];
}

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final TaskStatus status;
  final TaskPriority priority;
  final String? assigneeId;
  final String? assigneeName;
  final String? assigneeAvatar;
  final String projectKey;
  final int taskNumber;
  final DateTime createdAt;
  final List<TaskSubtask> subtasks;
  final List<TaskComment> comments;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.assigneeId,
    this.assigneeName,
    this.assigneeAvatar,
    required this.projectKey,
    required this.taskNumber,
    required this.createdAt,
    this.subtasks = const [],
    this.comments = const [],
  });

  String get key => '$projectKey-$taskNumber';

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeId,
    String? assigneeName,
    String? assigneeAvatar,
    String? projectKey,
    int? taskNumber,
    DateTime? createdAt,
    List<TaskSubtask>? subtasks,
    List<TaskComment>? comments,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      assigneeAvatar: assigneeAvatar ?? this.assigneeAvatar,
      projectKey: projectKey ?? this.projectKey,
      taskNumber: taskNumber ?? this.taskNumber,
      createdAt: createdAt ?? this.createdAt,
      subtasks: subtasks ?? this.subtasks,
      comments: comments ?? this.comments,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        priority,
        assigneeId,
        assigneeName,
        projectKey,
        taskNumber,
        subtasks,
        comments
      ];
}
