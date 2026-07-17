import 'package:flutter_test/flutter_test.dart';
import 'package:niagara_ems/features/cosec/domain/entities/attendance_punch_entity.dart';
import 'package:niagara_ems/features/cosec/domain/entities/shift_entity.dart';
import 'package:niagara_ems/features/cosec/domain/entities/visitor_pass_entity.dart';
import 'package:niagara_ems/features/cosec/domain/entities/access_log_entity.dart';
import 'package:niagara_ems/features/cosec/domain/repository/cosec_repository.dart';
import 'package:niagara_ems/features/cosec/presentation/bloc/cosec_bloc.dart';
import 'package:niagara_ems/features/cosec/presentation/bloc/cosec_event.dart';
import 'package:niagara_ems/features/cosec/presentation/bloc/cosec_state.dart';

class StubCosecRepository implements CosecRepository {
  final List<AttendancePunchEntity> punches = [];
  final List<ShiftEntity> shifts = [];
  final List<VisitorPassEntity> visitorPasses = [];
  final List<AccessLogEntity> accessLogs = [];

  @override
  Future<List<AttendancePunchEntity>> getPunches(String employeeId) async => List.from(punches);

  @override
  Future<void> punchIn(String employeeId, String location) async {
    punches.add(AttendancePunchEntity(
      id: '1',
      employeeId: employeeId,
      date: DateTime.now(),
      firstIn: DateTime.now(),
      lastOut: null,
      totalHours: 0.0,
      status: 'Present',
      lateInMinutes: 0.0,
      earlyOutMinutes: 0.0,
    ));
  }

  @override
  Future<void> punchOut(String employeeId) async {
    if (punches.isNotEmpty) {
      final last = punches.last;
      punches[punches.length - 1] = AttendancePunchEntity(
        id: last.id,
        employeeId: last.employeeId,
        date: last.date,
        firstIn: last.firstIn,
        lastOut: DateTime.now(),
        totalHours: 8.0,
        status: last.status,
        lateInMinutes: last.lateInMinutes,
        earlyOutMinutes: last.earlyOutMinutes,
      );
    }
  }

  @override
  Future<List<ShiftEntity>> getShifts(String employeeId) async => List.from(shifts);

  @override
  Future<void> requestShiftSwap(String shiftId, String targetEmployeeId) async {}

  @override
  Future<List<VisitorPassEntity>> getVisitorPasses() async => List.from(visitorPasses);

  @override
  Future<void> createVisitorPass(VisitorPassEntity pass) async {
    visitorPasses.add(pass);
  }

  @override
  Future<List<AccessLogEntity>> getAccessLogs() async => List.from(accessLogs);
}

void main() {
  group('CosecBloc Tests', () {
    late StubCosecRepository repository;
    late CosecBloc bloc;

    setUp(() {
      repository = StubCosecRepository();
      bloc = CosecBloc(repository);
    });

    tearDown(() {
      bloc.close();
    });

    test('initial state is CosecInitial', () {
      expect(bloc.state, equals(CosecInitial()));
    });

    test('LoadCosecData emits CosecLoading and CosecLoaded', () async {
      final expectedStates = [
        CosecLoading(),
        CosecLoaded(
          punches: repository.punches,
          shifts: repository.shifts,
          visitorPasses: repository.visitorPasses,
          accessLogs: repository.accessLogs,
        ),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(const LoadCosecData('2'));
    });

    test('PunchInRequested dispatches punchIn and reloads CosecLoaded', () async {
      final futureLoaded = bloc.stream.firstWhere((state) => state is CosecLoaded);
      bloc.add(const LoadCosecData('2'));
      await futureLoaded;

      final futurePunched = bloc.stream.firstWhere((state) => state is CosecLoaded);
      bloc.add(const PunchInRequested(employeeId: '2', location: 'Gate 1'));
      await futurePunched;

      expect(repository.punches.length, equals(1));
      expect(repository.punches.first.lastOut, isNull);
    });
  });
}
