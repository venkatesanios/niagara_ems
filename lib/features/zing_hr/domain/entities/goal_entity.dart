import 'package:equatable/equatable.dart';

enum GoalStatus { onTrack, behind, achieved }

class GoalEntity extends Equatable {
  final String id;
  final String employeeId;
  final String title;
  final double targetValue;
  final double currentValue;
  final String unit;
  final GoalStatus status;
  final DateTime deadline;

  const GoalEntity({
    required this.id,
    required this.employeeId,
    required this.title,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.status,
    required this.deadline,
  });

  double get progressPercentage => (currentValue / targetValue * 100).clamp(0.0, 100.0);

  @override
  List<Object?> get props => [id, employeeId, title, targetValue, currentValue, unit, status, deadline];
}
