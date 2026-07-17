import '../../domain/entities/leave_entity.dart';
import '../../domain/repository/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final List<LeaveEntity> _mockLeaves = [
    LeaveEntity(
      id: '1',
      employeeId: '2',
      employeeName: 'Bob Smith',
      type: LeaveType.annual,
      startDate: DateTime.now().add(const Duration(days: 10)),
      endDate: DateTime.now().add(const Duration(days: 15)),
      reason: 'Family vacation',
      status: LeaveStatus.pending,
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Future<List<LeaveEntity>> getLeaveRequests() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockLeaves;
  }

  @override
  Future<void> submitLeaveRequest(LeaveEntity leave) async {
    _mockLeaves.add(leave);
  }

  @override
  Future<void> updateLeaveStatus(String leaveId, LeaveStatus status) async {
    final index = _mockLeaves.indexWhere((l) => l.id == leaveId);
    if (index != -1) {
      _mockLeaves[index] = LeaveEntity(
        id: _mockLeaves[index].id,
        employeeId: _mockLeaves[index].employeeId,
        employeeName: _mockLeaves[index].employeeName,
        type: _mockLeaves[index].type,
        startDate: _mockLeaves[index].startDate,
        endDate: _mockLeaves[index].endDate,
        reason: _mockLeaves[index].reason,
        status: status,
        createdAt: _mockLeaves[index].createdAt,
      );
    }
  }
}
