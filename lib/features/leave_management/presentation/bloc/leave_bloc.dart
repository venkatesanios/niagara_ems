import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/leave_repository.dart';
import 'leave_event.dart';
import 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final LeaveRepository _repository;

  LeaveBloc(this._repository) : super(LeaveInitial()) {
    on<LoadLeaveRequests>(_onLoadLeaveRequests);
    on<UpdateLeaveStatusRequested>(_onUpdateLeaveStatusRequested);
    on<SubmitLeaveRequestRequested>(_onSubmitLeaveRequestRequested);
  }

  Future<void> _onLoadLeaveRequests(LoadLeaveRequests event, Emitter<LeaveState> emit) async {
    emit(LeaveLoading());
    try {
      final requests = await _repository.getLeaveRequests();
      emit(LeaveLoaded(List.from(requests)));
    } catch (e) {
      emit(LeaveError(e.toString()));
    }
  }

  Future<void> _onUpdateLeaveStatusRequested(UpdateLeaveStatusRequested event, Emitter<LeaveState> emit) async {
    await _repository.updateLeaveStatus(event.leaveId, event.status);
    add(LoadLeaveRequests());
  }

  Future<void> _onSubmitLeaveRequestRequested(SubmitLeaveRequestRequested event, Emitter<LeaveState> emit) async {
    await _repository.submitLeaveRequest(event.leave);
    add(LoadLeaveRequests());
  }
}
