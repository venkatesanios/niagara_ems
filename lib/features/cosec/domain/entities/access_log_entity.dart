import 'package:equatable/equatable.dart';

class AccessLogEntity extends Equatable {
  final String id;
  final String employeeName;
  final String location;
  final DateTime timestamp;
  final String action;

  const AccessLogEntity({
    required this.id,
    required this.employeeName,
    required this.location,
    required this.timestamp,
    required this.action,
  });

  @override
  List<Object?> get props => [id, employeeName, location, timestamp, action];
}
