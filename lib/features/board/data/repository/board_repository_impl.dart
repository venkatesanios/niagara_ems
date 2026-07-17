import '../../domain/entities/task_entity.dart';
import '../../domain/repository/board_repository.dart';

class BoardRepositoryImpl implements BoardRepository {
  final List<TaskEntity> _mockTasks = [
    TaskEntity(
      id: '1',
      title: 'Initialize Clean Architecture Structure',
      description: 'Set up features directory, data/domain/presentation layers, and basic route management using GoRouter. Register dependency injection classes in GetIt.',
      status: TaskStatus.todo,
      priority: TaskPriority.high,
      assigneeName: 'John Doe',
      projectKey: 'NEM',
      taskNumber: 101,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      subtasks: const [
        TaskSubtask(title: 'Set up core theme and app structure', isDone: true),
        TaskSubtask(title: 'Configure GoRouter mapping', isDone: true),
        TaskSubtask(title: 'Implement base Bloc architecture', isDone: false),
      ],
      comments: [
        TaskComment(
          author: 'Alice Johnson',
          text: 'Make sure to separate the routes shell configuration so we can easily swap navigation bars.',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
    ),
    TaskEntity(
      id: '2',
      title: 'Design Dashboard and Analytics Charts',
      description: 'Implement fl_chart for displaying project progress, Sprint burndown charts, and weekly productivity data.',
      status: TaskStatus.inProgress,
      priority: TaskPriority.medium,
      assigneeName: 'Jane Smith',
      projectKey: 'NEM',
      taskNumber: 102,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      subtasks: const [
        TaskSubtask(title: 'Integrate fl_chart package', isDone: true),
        TaskSubtask(title: 'Build burndown line chart widget', isDone: false),
        TaskSubtask(title: 'Build task status distribution pie chart', isDone: false),
      ],
      comments: const [],
    ),
    TaskEntity(
      id: '3',
      title: 'Fix Sidebar Navigation Sync and Text Contrast',
      description: 'Identify the issue where text fields and text are invisible in dark theme, and synchronize the NavigationRail with GoRouter location path.',
      status: TaskStatus.backlog,
      priority: TaskPriority.low,
      assigneeName: 'Unassigned',
      projectKey: 'NEM',
      taskNumber: 103,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      subtasks: const [
        TaskSubtask(title: 'Synchronize SelectedIndex with router configurations', isDone: false),
        TaskSubtask(title: 'Write global inputDecorationTheme for dark mode', isDone: false),
      ],
      comments: [
        TaskComment(
          author: 'John Doe',
          text: 'This is a high priority bug that affects usability in Dark Mode. Please prioritize!',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        ),
      ],
    ),
    TaskEntity(
      id: '4',
      title: 'Implement Drag and Drop Task transitions',
      description: 'Set up Flutter Draggable and DragTarget widgets on the Kanban columns so cards can be transitioned smoothly between statuses.',
      status: TaskStatus.done,
      priority: TaskPriority.high,
      assigneeName: 'John Doe',
      projectKey: 'NEM',
      taskNumber: 104,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      subtasks: const [
        TaskSubtask(title: 'Create Draggable TaskCard widget', isDone: true),
        TaskSubtask(title: 'Create DragTarget BoardColumn widget', isDone: true),
      ],
      comments: const [],
    ),
  ];

  @override
  Future<List<TaskEntity>> getTasks() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockTasks;
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus) async {
    final index = _mockTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _mockTasks[index] = _mockTasks[index].copyWith(status: newStatus);
    }
  }

  @override
  Future<void> createTask(TaskEntity task) async {
    _mockTasks.add(task);
  }

  @override
  Future<void> updateTaskDetails(
    String taskId, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeName,
  }) async {
    final index = _mockTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _mockTasks[index] = _mockTasks[index].copyWith(
        title: title ?? _mockTasks[index].title,
        description: description ?? _mockTasks[index].description,
        status: status ?? _mockTasks[index].status,
        priority: priority ?? _mockTasks[index].priority,
        assigneeName: assigneeName ?? _mockTasks[index].assigneeName,
      );
    }
  }

  @override
  Future<void> addSubtask(String taskId, String subtaskTitle) async {
    final index = _mockTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updatedSubtasks = List<TaskSubtask>.from(_mockTasks[index].subtasks)
        ..add(TaskSubtask(title: subtaskTitle, isDone: false));
      _mockTasks[index] = _mockTasks[index].copyWith(subtasks: updatedSubtasks);
    }
  }

  @override
  Future<void> toggleSubtask(String taskId, int subtaskIndex, bool isDone) async {
    final index = _mockTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _mockTasks[index];
      if (subtaskIndex >= 0 && subtaskIndex < task.subtasks.length) {
        final updatedSubtasks = List<TaskSubtask>.from(task.subtasks);
        updatedSubtasks[subtaskIndex] = updatedSubtasks[subtaskIndex].copyWith(isDone: isDone);
        _mockTasks[index] = task.copyWith(subtasks: updatedSubtasks);
      }
    }
  }

  @override
  Future<void> addComment(String taskId, String commentText, String author) async {
    final index = _mockTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updatedComments = List<TaskComment>.from(_mockTasks[index].comments)
        ..add(TaskComment(author: author, text: commentText, timestamp: DateTime.now()));
      _mockTasks[index] = _mockTasks[index].copyWith(comments: updatedComments);
    }
  }
}
