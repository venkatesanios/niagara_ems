import 'package:equatable/equatable.dart';
import '../../domain/entities/payslip_entity.dart';
import '../../domain/entities/claim_entity.dart';
import '../../domain/entities/goal_entity.dart';

abstract class ZingHrState extends Equatable {
  const ZingHrState();

  @override
  List<Object?> get props => [];
}

class ZingHrInitial extends ZingHrState {}

class ZingHrLoading extends ZingHrState {}

class ZingHrLoaded extends ZingHrState {
  final List<PayslipEntity> payslips;
  final List<ClaimEntity> claims;
  final List<GoalEntity> goals;

  const ZingHrLoaded({
    required this.payslips,
    required this.claims,
    required this.goals,
  });

  @override
  List<Object?> get props => [payslips, claims, goals];
}

class ZingHrError extends ZingHrState {
  final String message;
  const ZingHrError(this.message);

  @override
  List<Object?> get props => [message];
}
