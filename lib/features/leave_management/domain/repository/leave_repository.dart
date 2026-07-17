import '../entities/leave_entity.dart';

abstract class LeaveRepository {
  Future<List<LeaveEntity>> getLeaveRequests();
  Future<void> submitLeaveRequest(LeaveEntity leave);
  Future<void> updateLeaveStatus(String leaveId, LeaveStatus status);
}
