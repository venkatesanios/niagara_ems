import 'package:equatable/equatable.dart';

class VisitorPassEntity extends Equatable {
  final String id;
  final String visitorName;
  final String company;
  final String purpose;
  final String hostName;
  final DateTime visitDate;
  final String gateNumber;
  final String qrCodeData;
  final String status;

  const VisitorPassEntity({
    required this.id,
    required this.visitorName,
    required this.company,
    required this.purpose,
    required this.hostName,
    required this.visitDate,
    required this.gateNumber,
    required this.qrCodeData,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        visitorName,
        company,
        purpose,
        hostName,
        visitDate,
        gateNumber,
        qrCodeData,
        status,
      ];
}
