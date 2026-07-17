import 'package:equatable/equatable.dart';
import '../../domain/entities/visitor_pass_entity.dart';

abstract class CosecEvent extends Equatable {
  const CosecEvent();

  @override
  List<Object?> get props => [];
}

class LoadCosecData extends CosecEvent {
  final String employeeId;
  const LoadCosecData(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

class PunchInRequested extends CosecEvent {
  final String employeeId;
  final String location;
  const PunchInRequested({required this.employeeId, required this.location});

  @override
  List<Object?> get props => [employeeId, location];
}

class PunchOutRequested extends CosecEvent {
  final String employeeId;
  const PunchOutRequested(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

class CreateVisitorPassRequested extends CosecEvent {
  final VisitorPassEntity pass;
  const CreateVisitorPassRequested(this.pass);

  @override
  List<Object?> get props => [pass];
}

class RequestShiftSwapRequested extends CosecEvent {
  final String shiftId;
  final String targetEmployeeId;
  const RequestShiftSwapRequested({required this.shiftId, required this.targetEmployeeId});

  @override
  List<Object?> get props => [shiftId, targetEmployeeId];
}
