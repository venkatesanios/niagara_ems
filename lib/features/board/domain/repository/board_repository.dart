import '../entities/task_entity.dart';

abstract class BoardRepository {
  Future<List<TaskEntity>> getTasks();
  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus);
  Future<void> createTask(TaskEntity task);
  
  Future<void> updateTaskDetails(
    String taskId, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeName,
  });

  Future<void> addSubtask(String taskId, String subtaskTitle);
  Future<void> toggleSubtask(String taskId, int subtaskIndex, bool isDone);
  Future<void> addComment(String taskId, String commentText, String author);
}
