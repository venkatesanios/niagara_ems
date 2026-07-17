import 'package:equatable/equatable.dart';

enum ClaimStatus { pending, approved, rejected }
enum ClaimType { travel, food, internet, device, miscellaneous }

class ClaimEntity extends Equatable {
  final String id;
  final String employeeId;
  final String title;
  final ClaimType type;
  final double amount;
  final DateTime date;
  final ClaimStatus status;
  final String description;

  const ClaimEntity({
    required this.id,
    required this.employeeId,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
    required this.description,
  });

  @override
  List<Object?> get props => [id, employeeId, title, type, amount, date, status, description];
}
