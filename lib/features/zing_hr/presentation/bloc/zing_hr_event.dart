import 'package:equatable/equatable.dart';
import '../../domain/entities/claim_entity.dart';

abstract class ZingHrEvent extends Equatable {
  const ZingHrEvent();

  @override
  List<Object?> get props => [];
}

class LoadZingHrData extends ZingHrEvent {
  final String employeeId;
  const LoadZingHrData(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

class SubmitClaimRequested extends ZingHrEvent {
  final ClaimEntity claim;
  const SubmitClaimRequested(this.claim);

  @override
  List<Object?> get props => [claim];
}
