import '../../domain/entities/attendance_punch_entity.dart';
import '../../domain/entities/shift_entity.dart';
import '../../domain/entities/visitor_pass_entity.dart';
import '../../domain/entities/access_log_entity.dart';
import '../../domain/repository/cosec_repository.dart';

class CosecRepositoryImpl implements CosecRepository {
  final List<AttendancePunchEntity> _mockPunches = [
    AttendancePunchEntity(
      id: 'P-001',
      employeeId: '2',
      date: DateTime.now().subtract(const Duration(days: 2)),
      firstIn: DateTime.now().subtract(const Duration(days: 2)).copyWith(hour: 9, minute: 5, second: 0, millisecond: 0),
      lastOut: DateTime.now().subtract(const Duration(days: 2)).copyWith(hour: 18, minute: 15, second: 0, millisecond: 0),
      totalHours: 9.16,
      status: 'Present',
      lateInMinutes: 5.0,
      earlyOutMinutes: 0.0,
    ),
    AttendancePunchEntity(
      id: 'P-002',
      employeeId: '2',
      date: DateTime.now().subtract(const Duration(days: 1)),
      firstIn: DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 8, minute: 55, second: 0, millisecond: 0),
      lastOut: DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 18, minute: 0, second: 0, millisecond: 0),
      totalHours: 9.08,
      status: 'Present',
      lateInMinutes: 0.0,
      earlyOutMinutes: 0.0,
    ),
  ];

  final List<ShiftEntity> _mockShifts = [
    const ShiftEntity(
      id: 'S-001',
      name: 'Morning Shift A',
      timing: '09:00 AM - 06:00 PM',
      employeeId: '2',
      employeeName: 'John Doe',
      dayOfWeek: 'Monday',
    ),
    const ShiftEntity(
      id: 'S-002',
      name: 'Morning Shift A',
      timing: '09:00 AM - 06:00 PM',
      employeeId: '2',
      employeeName: 'John Doe',
      dayOfWeek: 'Tuesday',
    ),
    const ShiftEntity(
      id: 'S-003',
      name: 'Morning Shift A',
      timing: '09:00 AM - 06:00 PM',
      employeeId: '2',
      employeeName: 'John Doe',
      dayOfWeek: 'Wednesday',
    ),
    const ShiftEntity(
      id: 'S-004',
      name: 'Morning Shift A',
      timing: '09:00 AM - 06:00 PM',
      employeeId: '2',
      employeeName: 'John Doe',
      dayOfWeek: 'Thursday',
    ),
    const ShiftEntity(
      id: 'S-005',
      name: 'Morning Shift A',
      timing: '09:00 AM - 06:00 PM',
      employeeId: '2',
      employeeName: 'John Doe',
      dayOfWeek: 'Friday',
    ),
  ];

  final List<VisitorPassEntity> _mockVisitorPasses = [
    VisitorPassEntity(
      id: 'VP-9021',
      visitorName: 'Robert Vance',
      company: 'Vance Refrigeration',
      purpose: 'HVAC Maintenance Inspection',
      hostName: 'John Doe',
      visitDate: DateTime.now().add(const Duration(days: 1)),
      gateNumber: 'Gate 2 (Warehouse)',
      qrCodeData: 'NIAGARA-VP-9021-ROBERT-VANCE',
      status: 'Active',
    ),
    VisitorPassEntity(
      id: 'VP-8812',
      visitorName: 'Sarah Jenkins',
      company: 'General Consulting',
      purpose: 'Project Review Meeting',
      hostName: 'Alice Johnson',
      visitDate: DateTime.now().subtract(const Duration(days: 3)),
      gateNumber: 'Gate 1 (Main Lobby)',
      qrCodeData: 'NIAGARA-VP-8812-SARAH-JENKINS',
      status: 'Expired',
    ),
  ];

  final List<AccessLogEntity> _mockAccessLogs = [
    AccessLogEntity(
      id: 'L-101',
      employeeName: 'John Doe',
      location: 'Main Office Gate 1',
      timestamp: DateTime.now().subtract(const Duration(minutes: 42)),
      action: 'Swipe In',
    ),
    AccessLogEntity(
      id: 'L-102',
      employeeName: 'Alice Johnson',
      location: 'Server Room Door B',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      action: 'Swipe In',
    ),
    AccessLogEntity(
      id: 'L-103',
      employeeName: 'Bob Smith',
      location: 'Warehouse Gate 3',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      action: 'Swipe Out',
    ),
    AccessLogEntity(
      id: 'L-104',
      employeeName: 'John Doe',
      location: 'Server Room Door B',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      action: 'Access Denied',
    ),
  ];

  @override
  Future<List<AttendancePunchEntity>> getPunches(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockPunches.where((p) => p.employeeId == employeeId).toList();
  }

  @override
  Future<void> punchIn(String employeeId, String location) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final today = DateTime.now();
    _mockPunches.removeWhere((p) =>
        p.employeeId == employeeId &&
        p.date.year == today.year &&
        p.date.month == today.month &&
        p.date.day == today.day);

    _mockPunches.add(AttendancePunchEntity(
      id: 'P-${_mockPunches.length + 100}',
      employeeId: employeeId,
      date: today,
      firstIn: today,
      lastOut: null,
      totalHours: 0.0,
      status: 'Present',
      lateInMinutes: today.hour > 9 ? (today.hour - 9) * 60.0 + today.minute : 0.0,
      earlyOutMinutes: 0.0,
    ));

    _mockAccessLogs.insert(
        0,
        AccessLogEntity(
          id: 'L-${_mockAccessLogs.length + 100}',
          employeeName: 'John Doe',
          location: location,
          timestamp: today,
          action: 'Swipe In',
        ));
  }

  @override
  Future<void> punchOut(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final today = DateTime.now();
    final index = _mockPunches.indexWhere((p) =>
        p.employeeId == employeeId &&
        p.date.year == today.year &&
        p.date.month == today.month &&
        p.date.day == today.day &&
        p.lastOut == null);
    if (index != -1) {
      final punch = _mockPunches[index];
      final firstIn = punch.firstIn!;
      final diff = today.difference(firstIn);
      final totalHrs = diff.inMinutes / 60.0;
      _mockPunches[index] = AttendancePunchEntity(
        id: punch.id,
        employeeId: punch.employeeId,
        date: punch.date,
        firstIn: punch.firstIn,
        lastOut: today,
        totalHours: double.parse(totalHrs.toStringAsFixed(2)),
        status: punch.status,
        lateInMinutes: punch.lateInMinutes,
        earlyOutMinutes: today.hour < 18 ? (18 - today.hour) * 60.0 + (60 - today.minute) : 0.0,
      );

      _mockAccessLogs.insert(
          0,
          AccessLogEntity(
            id: 'L-${_mockAccessLogs.length + 100}',
            employeeName: 'John Doe',
            location: 'Main Office Gate 1',
            timestamp: today,
            action: 'Swipe Out',
          ));
    }
  }

  @override
  Future<List<ShiftEntity>> getShifts(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockShifts.where((s) => s.employeeId == employeeId).toList();
  }

  @override
  Future<void> requestShiftSwap(String shiftId, String targetEmployeeId) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<List<VisitorPassEntity>> getVisitorPasses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockVisitorPasses;
  }

  @override
  Future<void> createVisitorPass(VisitorPassEntity pass) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _mockVisitorPasses.insert(0, pass);
  }

  @override
  Future<List<AccessLogEntity>> getAccessLogs() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockAccessLogs;
  }
}
