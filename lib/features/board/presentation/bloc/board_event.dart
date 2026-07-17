import 'package:equatable/equatable.dart';
import '../../domain/entities/task_entity.dart';

abstract class BoardEvent extends Equatable {
  const BoardEvent();
  @override
  List<Object?> get props => [];
}

class LoadBoardTasks extends BoardEvent {}

class UpdateTaskStatusRequested extends BoardEvent {
  final String taskId;
  final TaskStatus newStatus;
  const UpdateTaskStatusRequested(this.taskId, this.newStatus);
  @override
  List<Object?> get props => [taskId, newStatus];
}

class CreateTaskRequested extends BoardEvent {
  final TaskEntity task;
  const CreateTaskRequested(this.task);
  @override
  List<Object?> get props => [task];
}

class UpdateTaskDetailsRequested extends BoardEvent {
  final String taskId;
  final String? title;
  final String? description;
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? assigneeName;

  const UpdateTaskDetailsRequested(
    this.taskId, {
    this.title,
    this.description,
    this.status,
    this.priority,
    this.assigneeName,
  });

  @override
  List<Object?> get props => [taskId, title, description, status, priority, assigneeName];
}

class AddSubtaskRequested extends BoardEvent {
  final String taskId;
  final String subtaskTitle;
  const AddSubtaskRequested(this.taskId, this.subtaskTitle);
  @override
  List<Object?> get props => [taskId, subtaskTitle];
}

class ToggleSubtaskRequested extends BoardEvent {
  final String taskId;
  final int subtaskIndex;
  final bool isDone;
  const ToggleSubtaskRequested(this.taskId, this.subtaskIndex, this.isDone);
  @override
  List<Object?> get props => [taskId, subtaskIndex, isDone];
}

class AddCommentRequested extends BoardEvent {
  final String taskId;
  final String commentText;
  final String author;
  const AddCommentRequested(this.taskId, this.commentText, this.author);
  @override
  List<Object?> get props => [taskId, commentText, author];
}
