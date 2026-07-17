import 'package:flutter_test/flutter_test.dart';
import 'package:niagara_ems/features/zing_hr/domain/entities/payslip_entity.dart';
import 'package:niagara_ems/features/zing_hr/domain/entities/claim_entity.dart';
import 'package:niagara_ems/features/zing_hr/domain/entities/goal_entity.dart';
import 'package:niagara_ems/features/zing_hr/domain/repository/zing_hr_repository.dart';
import 'package:niagara_ems/features/zing_hr/presentation/bloc/zing_hr_bloc.dart';
import 'package:niagara_ems/features/zing_hr/presentation/bloc/zing_hr_event.dart';
import 'package:niagara_ems/features/zing_hr/presentation/bloc/zing_hr_state.dart';

class StubZingHrRepository implements ZingHrRepository {
  final List<PayslipEntity> payslips = [];
  final List<ClaimEntity> claims = [];
  final List<GoalEntity> goals = [];

  @override
  Future<List<PayslipEntity>> getPayslips(String employeeId) async => List.from(payslips);

  @override
  Future<List<ClaimEntity>> getClaims(String employeeId) async => List.from(claims);

  @override
  Future<void> submitClaim(ClaimEntity claim) async {
    claims.add(claim);
  }

  @override
  Future<List<GoalEntity>> getGoals(String employeeId) async => List.from(goals);
}

void main() {
  group('ZingHrBloc Tests', () {
    late StubZingHrRepository repository;
    late ZingHrBloc bloc;

    setUp(() {
      repository = StubZingHrRepository();
      bloc = ZingHrBloc(repository);
    });

    tearDown(() {
      bloc.close();
    });

    test('initial state is ZingHrInitial', () {
      expect(bloc.state, equals(ZingHrInitial()));
    });

    test('LoadZingHrData emits ZingHrLoading and ZingHrLoaded', () async {
      final expectedStates = [
        ZingHrLoading(),
        ZingHrLoaded(
          payslips: repository.payslips,
          claims: repository.claims,
          goals: repository.goals,
        ),
      ];

      expectLater(bloc.stream, emitsInOrder(expectedStates));

      bloc.add(const LoadZingHrData('2'));
    });

    test('SubmitClaimRequested submits claim and reloads data', () async {
      final claim = ClaimEntity(
        id: '1',
        employeeId: '2',
        title: 'Internet',
        type: ClaimType.internet,
        amount: 500,
        date: DateTime.now(),
        status: ClaimStatus.pending,
        description: 'Test claim',
      );

      // Preload data so the BLoC is aware of the employee ID
      final futureLoaded = bloc.stream.firstWhere((state) => state is ZingHrLoaded);
      bloc.add(const LoadZingHrData('2'));
      await futureLoaded;

      final futureClaimSubmitted = bloc.stream.firstWhere((state) => state is ZingHrLoaded);
      bloc.add(SubmitClaimRequested(claim));
      await futureClaimSubmitted;
      expect(repository.claims.length, equals(1));
      expect(repository.claims.first.title, equals('Internet'));
    });
  });
}
