import 'package:equatable/equatable.dart';

enum LeaveStatus { pending, approved, rejected }
enum LeaveType { annual, sick, casual, maternity, paternity }

class LeaveEntity extends Equatable {
  final String id;
  final String employeeId;
  final String employeeName;
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final LeaveStatus status;
  final DateTime createdAt;

  const LeaveEntity({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, employeeId, type, startDate, endDate, status];
}
