import 'package:equatable/equatable.dart';
import '../../domain/entities/task_entity.dart';

abstract class BoardState extends Equatable {
  const BoardState();
  @override
  List<Object?> get props => [];
}

class BoardInitial extends BoardState {}
class BoardLoading extends BoardState {}
class BoardLoaded extends BoardState {
  final List<TaskEntity> tasks;
  const BoardLoaded(this.tasks);
  @override
  List<Object?> get props => [tasks];
}
class BoardError extends BoardState {
  final String message;
  const BoardError(this.message);
  @override
  List<Object?> get props => [message];
}
class BoardEmpty extends BoardState {}
