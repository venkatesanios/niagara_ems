import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/cosec_repository.dart';
import 'cosec_event.dart';
import 'cosec_state.dart';

class CosecBloc extends Bloc<CosecEvent, CosecState> {
  final CosecRepository _repository;
  String? _lastEmployeeId;

  CosecBloc(this._repository) : super(CosecInitial()) {
    on<LoadCosecData>(_onLoadCosecData);
    on<PunchInRequested>(_onPunchInRequested);
    on<PunchOutRequested>(_onPunchOutRequested);
    on<CreateVisitorPassRequested>(_onCreateVisitorPassRequested);
    on<RequestShiftSwapRequested>(_onRequestShiftSwapRequested);
  }

  Future<void> _onLoadCosecData(LoadCosecData event, Emitter<CosecState> emit) async {
    _lastEmployeeId = event.employeeId;
    emit(CosecLoading());
    try {
      final punches = await _repository.getPunches(event.employeeId);
      final shifts = await _repository.getShifts(event.employeeId);
      final visitorPasses = await _repository.getVisitorPasses();
      final accessLogs = await _repository.getAccessLogs();
      emit(CosecLoaded(
        punches: punches,
        shifts: shifts,
        visitorPasses: visitorPasses,
        accessLogs: accessLogs,
      ));
    } catch (e) {
      emit(CosecError(e.toString()));
    }
  }

  Future<void> _onPunchInRequested(PunchInRequested event, Emitter<CosecState> emit) async {
    try {
      await _repository.punchIn(event.employeeId, event.location);
      if (_lastEmployeeId != null) {
        final punches = await _repository.getPunches(_lastEmployeeId!);
        final shifts = await _repository.getShifts(_lastEmployeeId!);
        final visitorPasses = await _repository.getVisitorPasses();
        final accessLogs = await _repository.getAccessLogs();
        emit(CosecLoaded(
          punches: punches,
          shifts: shifts,
          visitorPasses: visitorPasses,
          accessLogs: accessLogs,
        ));
      }
    } catch (e) {
      emit(CosecError(e.toString()));
    }
  }

  Future<void> _onPunchOutRequested(PunchOutRequested event, Emitter<CosecState> emit) async {
    try {
      await _repository.punchOut(event.employeeId);
      if (_lastEmployeeId != null) {
        final punches = await _repository.getPunches(_lastEmployeeId!);
        final shifts = await _repository.getShifts(_lastEmployeeId!);
        final visitorPasses = await _repository.getVisitorPasses();
        final accessLogs = await _repository.getAccessLogs();
        emit(CosecLoaded(
          punches: punches,
          shifts: shifts,
          visitorPasses: visitorPasses,
          accessLogs: accessLogs,
        ));
      }
    } catch (e) {
      emit(CosecError(e.toString()));
    }
  }

  Future<void> _onCreateVisitorPassRequested(CreateVisitorPassRequested event, Emitter<CosecState> emit) async {
    try {
      await _repository.createVisitorPass(event.pass);
      if (_lastEmployeeId != null) {
        final punches = await _repository.getPunches(_lastEmployeeId!);
        final shifts = await _repository.getShifts(_lastEmployeeId!);
        final visitorPasses = await _repository.getVisitorPasses();
        final accessLogs = await _repository.getAccessLogs();
        emit(CosecLoaded(
          punches: punches,
          shifts: shifts,
          visitorPasses: visitorPasses,
          accessLogs: accessLogs,
        ));
      }
    } catch (e) {
      emit(CosecError(e.toString()));
    }
  }

  Future<void> _onRequestShiftSwapRequested(RequestShiftSwapRequested event, Emitter<CosecState> emit) async {
    try {
      await _repository.requestShiftSwap(event.shiftId, event.targetEmployeeId);
      if (_lastEmployeeId != null) {
        final punches = await _repository.getPunches(_lastEmployeeId!);
        final shifts = await _repository.getShifts(_lastEmployeeId!);
        final visitorPasses = await _repository.getVisitorPasses();
        final accessLogs = await _repository.getAccessLogs();
        emit(CosecLoaded(
          punches: punches,
          shifts: shifts,
          visitorPasses: visitorPasses,
          accessLogs: accessLogs,
        ));
      }
    } catch (e) {
      emit(CosecError(e.toString()));
    }
  }
}
