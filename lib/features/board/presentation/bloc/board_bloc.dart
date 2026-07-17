import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/board_repository.dart';
import 'board_event.dart';
import 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  final BoardRepository _repository;

  BoardBloc(this._repository) : super(BoardInitial()) {
    on<LoadBoardTasks>(_onLoadBoardTasks);
    on<UpdateTaskStatusRequested>(_onUpdateTaskStatusRequested);
    on<CreateTaskRequested>(_onCreateTaskRequested);
    on<UpdateTaskDetailsRequested>(_onUpdateTaskDetailsRequested);
    on<AddSubtaskRequested>(_onAddSubtaskRequested);
    on<ToggleSubtaskRequested>(_onToggleSubtaskRequested);
    on<AddCommentRequested>(_onAddCommentRequested);
  }

  Future<void> _onLoadBoardTasks(LoadBoardTasks event, Emitter<BoardState> emit) async {
    emit(BoardLoading());
    try {
      final tasks = await _repository.getTasks();
      if (tasks.isEmpty) {
        emit(BoardEmpty());
      } else {
        emit(BoardLoaded(List.from(tasks)));
      }
    } catch (e) {
      emit(BoardError(e.toString()));
    }
  }

  Future<void> _onUpdateTaskStatusRequested(UpdateTaskStatusRequested event, Emitter<BoardState> emit) async {
    await _repository.updateTaskStatus(event.taskId, event.newStatus);
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }

  Future<void> _onCreateTaskRequested(CreateTaskRequested event, Emitter<BoardState> emit) async {
    await _repository.createTask(event.task);
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }

  Future<void> _onUpdateTaskDetailsRequested(UpdateTaskDetailsRequested event, Emitter<BoardState> emit) async {
    await _repository.updateTaskDetails(
      event.taskId,
      title: event.title,
      description: event.description,
      status: event.status,
      priority: event.priority,
      assigneeName: event.assigneeName,
    );
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }

  Future<void> _onAddSubtaskRequested(AddSubtaskRequested event, Emitter<BoardState> emit) async {
    await _repository.addSubtask(event.taskId, event.subtaskTitle);
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }

  Future<void> _onToggleSubtaskRequested(ToggleSubtaskRequested event, Emitter<BoardState> emit) async {
    await _repository.toggleSubtask(event.taskId, event.subtaskIndex, event.isDone);
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }

  Future<void> _onAddCommentRequested(AddCommentRequested event, Emitter<BoardState> emit) async {
    await _repository.addComment(event.taskId, event.commentText, event.author);
    final tasks = await _repository.getTasks();
    emit(BoardLoaded(List.from(tasks)));
  }
}
