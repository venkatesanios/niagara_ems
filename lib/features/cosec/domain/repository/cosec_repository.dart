import '../entities/attendance_punch_entity.dart';
import '../entities/shift_entity.dart';
import '../entities/visitor_pass_entity.dart';
import '../entities/access_log_entity.dart';

abstract class CosecRepository {
  Future<List<AttendancePunchEntity>> getPunches(String employeeId);
  Future<void> punchIn(String employeeId, String location);
  Future<void> punchOut(String employeeId);
  Future<List<ShiftEntity>> getShifts(String employeeId);
  Future<void> requestShiftSwap(String shiftId, String targetEmployeeId);
  Future<List<VisitorPassEntity>> getVisitorPasses();
  Future<void> createVisitorPass(VisitorPassEntity pass);
  Future<List<AccessLogEntity>> getAccessLogs();
}
