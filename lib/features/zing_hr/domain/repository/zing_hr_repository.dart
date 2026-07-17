import '../entities/payslip_entity.dart';
import '../entities/claim_entity.dart';
import '../entities/goal_entity.dart';

abstract class ZingHrRepository {
  Future<List<PayslipEntity>> getPayslips(String employeeId);
  Future<List<ClaimEntity>> getClaims(String employeeId);
  Future<void> submitClaim(ClaimEntity claim);
  Future<List<GoalEntity>> getGoals(String employeeId);
}
