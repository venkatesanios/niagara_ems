import 'package:equatable/equatable.dart';

enum VisitStatus { scheduled, inProgress, completed, cancelled }

class SiteVisitEntity extends Equatable {
  final String id;
  final String clientName;
  final String address;
  final DateTime scheduledAt;
  final VisitStatus status;
  final String technicianId;
  final String purpose;

  const SiteVisitEntity({
    required this.id,
    required this.clientName,
    required this.address,
    required this.scheduledAt,
    required this.status,
    required this.technicianId,
    required this.purpose,
  });

  @override
  List<Object?> get props => [id, clientName, status, technicianId];
}
