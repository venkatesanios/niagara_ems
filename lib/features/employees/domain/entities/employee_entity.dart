import 'package:equatable/equatable.dart';

enum EmployeeStatus { active, inactive, onLeave }

class EmployeeEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final EmployeeStatus status;
  final String? avatar;
  final double performanceScore;

  const EmployeeEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.status,
    this.avatar,
    this.performanceScore = 0.0,
  });

  @override
  List<Object?> get props => [id, name, email, role, department, status, performanceScore];
}
