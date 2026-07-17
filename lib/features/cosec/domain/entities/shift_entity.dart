import 'package:equatable/equatable.dart';

class ShiftEntity extends Equatable {
  final String id;
  final String name;
  final String timing;
  final String employeeId;
  final String employeeName;
  final String dayOfWeek;

  const ShiftEntity({
    required this.id,
    required this.name,
    required this.timing,
    required this.employeeId,
    required this.employeeName,
    required this.dayOfWeek,
  });

  @override
  List<Object?> get props => [id, name, timing, employeeId, employeeName, dayOfWeek];
}
