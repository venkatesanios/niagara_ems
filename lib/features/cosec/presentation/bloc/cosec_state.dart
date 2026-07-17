import 'package:equatable/equatable.dart';
import '../../domain/entities/attendance_punch_entity.dart';
import '../../domain/entities/shift_entity.dart';
import '../../domain/entities/visitor_pass_entity.dart';
import '../../domain/entities/access_log_entity.dart';

abstract class CosecState extends Equatable {
  const CosecState();

  @override
  List<Object?> get props => [];
}

class CosecInitial extends CosecState {}

class CosecLoading extends CosecState {}

class CosecLoaded extends CosecState {
  final List<AttendancePunchEntity> punches;
  final List<ShiftEntity> shifts;
  final List<VisitorPassEntity> visitorPasses;
  final List<AccessLogEntity> accessLogs;

  const CosecLoaded({
    required this.punches,
    required this.shifts,
    required this.visitorPasses,
    required this.accessLogs,
  });

  @override
  List<Object?> get props => [punches, shifts, visitorPasses, accessLogs];
}

class CosecError extends CosecState {
  final String message;
  const CosecError(this.message);

  @override
  List<Object?> get props => [message];
}
