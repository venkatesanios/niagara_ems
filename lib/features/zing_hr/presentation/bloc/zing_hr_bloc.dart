import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/zing_hr_repository.dart';
import 'zing_hr_event.dart';
import 'zing_hr_state.dart';

class ZingHrBloc extends Bloc<ZingHrEvent, ZingHrState> {
  final ZingHrRepository _repository;
  String? _lastEmployeeId;

  ZingHrBloc(this._repository) : super(ZingHrInitial()) {
    on<LoadZingHrData>(_onLoadZingHrData);
    on<SubmitClaimRequested>(_onSubmitClaimRequested);
  }

  Future<void> _onLoadZingHrData(LoadZingHrData event, Emitter<ZingHrState> emit) async {
    _lastEmployeeId = event.employeeId;
    emit(ZingHrLoading());
    try {
      final payslips = await _repository.getPayslips(event.employeeId);
      final claims = await _repository.getClaims(event.employeeId);
      final goals = await _repository.getGoals(event.employeeId);
      emit(ZingHrLoaded(
        payslips: payslips,
        claims: claims,
        goals: goals,
      ));
    } catch (e) {
      emit(ZingHrError(e.toString()));
    }
  }

  Future<void> _onSubmitClaimRequested(SubmitClaimRequested event, Emitter<ZingHrState> emit) async {
    try {
      await _repository.submitClaim(event.claim);
      if (_lastEmployeeId != null) {
        // Reload data after submitting a claim
        final payslips = await _repository.getPayslips(_lastEmployeeId!);
        final claims = await _repository.getClaims(_lastEmployeeId!);
        final goals = await _repository.getGoals(_lastEmployeeId!);
        emit(ZingHrLoaded(
          payslips: payslips,
          claims: claims,
          goals: goals,
        ));
      }
    } catch (e) {
      emit(ZingHrError(e.toString()));
    }
  }
}
