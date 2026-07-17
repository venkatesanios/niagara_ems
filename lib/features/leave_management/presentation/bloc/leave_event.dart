import 'package:equatable/equatable.dart';
import '../../domain/entities/leave_entity.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();
  @override
  List<Object?> get props => [];
}

class LoadLeaveRequests extends LeaveEvent {}

class UpdateLeaveStatusRequested extends LeaveEvent {
  final String leaveId;
  final LeaveStatus status;
  const UpdateLeaveStatusRequested(this.leaveId, this.status);
  @override
  List<Object?> get props => [leaveId, status];
}

class SubmitLeaveRequestRequested extends LeaveEvent {
  final LeaveEntity leave;
  const SubmitLeaveRequestRequested(this.leave);
  @override
  List<Object?> get props => [leave];
}
