import '../../domain/entities/payslip_entity.dart';
import '../../domain/entities/claim_entity.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/repository/zing_hr_repository.dart';

class ZingHrRepositoryImpl implements ZingHrRepository {
  final List<PayslipEntity> _mockPayslips = [
    const PayslipEntity(
      id: 'PS-001',
      employeeId: '2',
      month: 'June 2026',
      basic: 45000.0,
      hra: 18000.0,
      lta: 5000.0,
      specialAllowance: 12000.0,
      pfDeduction: 5400.0,
      taxDeduction: 7500.0,
      netPay: 67100.0,
    ),
    const PayslipEntity(
      id: 'PS-002',
      employeeId: '2',
      month: 'May 2026',
      basic: 45000.0,
      hra: 18000.0,
      lta: 5000.0,
      specialAllowance: 12000.0,
      pfDeduction: 5400.0,
      taxDeduction: 7500.0,
      netPay: 67100.0,
    ),
    const PayslipEntity(
      id: 'PS-003',
      employeeId: '2',
      month: 'April 2026',
      basic: 45000.0,
      hra: 18000.0,
      lta: 5000.0,
      specialAllowance: 12000.0,
      pfDeduction: 5400.0,
      taxDeduction: 7500.0,
      netPay: 67100.0,
    ),
  ];

  final List<ClaimEntity> _mockClaims = [
    ClaimEntity(
      id: 'CLM-001',
      employeeId: '2',
      title: 'Client Visit Fuel Reimbursement',
      type: ClaimType.travel,
      amount: 1500.0,
      date: DateTime.now().subtract(const Duration(days: 5)),
      status: ClaimStatus.approved,
      description: 'Fuel expenses for onsite deployment visit at Niagara HQ.',
    ),
    ClaimEntity(
      id: 'CLM-002',
      employeeId: '2',
      title: 'Broadband Wi-Fi Allowance',
      type: ClaimType.internet,
      amount: 850.0,
      date: DateTime.now().subtract(const Duration(days: 2)),
      status: ClaimStatus.pending,
      description: 'Monthly home office internet connection expenses.',
    ),
  ];

  final List<GoalEntity> _mockGoals = [
    GoalEntity(
      id: 'G-001',
      employeeId: '2',
      title: 'Resolve Critical System Incidents',
      targetValue: 100.0,
      currentValue: 88.0,
      unit: '%',
      status: GoalStatus.onTrack,
      deadline: DateTime.now().add(const Duration(days: 45)),
    ),
    GoalEntity(
      id: 'G-002',
      employeeId: '2',
      title: 'Conduct Site Inspection Visits',
      targetValue: 12.0,
      currentValue: 10.0,
      unit: 'Visits',
      status: GoalStatus.onTrack,
      deadline: DateTime.now().add(const Duration(days: 30)),
    ),
    GoalEntity(
      id: 'G-003',
      employeeId: '2',
      title: 'Optimize Database Query Latency',
      targetValue: 200.0,
      currentValue: 120.0,
      unit: 'ms',
      status: GoalStatus.behind,
      deadline: DateTime.now().add(const Duration(days: 15)),
    ),
  ];

  @override
  Future<List<PayslipEntity>> getPayslips(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockPayslips.toList(); // Return all for simulation convenience
  }

  @override
  Future<List<ClaimEntity>> getClaims(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockClaims.toList();
  }

  @override
  Future<void> submitClaim(ClaimEntity claim) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _mockClaims.add(claim);
  }

  @override
  Future<List<GoalEntity>> getGoals(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockGoals.toList();
  }
}
