import 'package:equatable/equatable.dart';

class AttendancePunchEntity extends Equatable {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime? firstIn;
  final DateTime? lastOut;
  final double totalHours;
  final String status;
  final double lateInMinutes;
  final double earlyOutMinutes;

  const AttendancePunchEntity({
    required this.id,
    required this.employeeId,
    required this.date,
    this.firstIn,
    this.lastOut,
    required this.totalHours,
    required this.status,
    required this.lateInMinutes,
    required this.earlyOutMinutes,
  });

  @override
  List<Object?> get props => [
        id,
        employeeId,
        date,
        firstIn,
        lastOut,
        totalHours,
        status,
        lateInMinutes,
        earlyOutMinutes,
      ];
}
