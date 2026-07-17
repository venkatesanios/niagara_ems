import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/mock_api_service.dart';
import '../../features/auth/domain/repository/auth_repository.dart';
import '../../features/auth/data/repository/auth_repository_impl.dart';
import '../../features/board/domain/repository/board_repository.dart';
import '../../features/board/data/repository/board_repository_impl.dart';
import '../../features/employees/domain/repository/employee_repository.dart';
import '../../features/employees/data/repository/employee_repository_impl.dart';
import '../../features/leave_management/domain/repository/leave_repository.dart';
import '../../features/leave_management/data/repository/leave_repository_impl.dart';
import '../../features/zing_hr/domain/repository/zing_hr_repository.dart';
import '../../features/zing_hr/data/repository/zing_hr_repository_impl.dart';
import '../../features/cosec/domain/repository/cosec_repository.dart';
import '../../features/cosec/data/repository/cosec_repository_impl.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton(() => sharedPrefs);

  // Core
  getIt.registerLazySingleton(() => MockApiService());

  // Features
  // Auth
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  
  // Board
  getIt.registerLazySingleton<BoardRepository>(() => BoardRepositoryImpl());

  // Employees
  getIt.registerLazySingleton<EmployeeRepository>(() => EmployeeRepositoryImpl());

  // Leave Management
  getIt.registerLazySingleton<LeaveRepository>(() => LeaveRepositoryImpl());

  // ZingHR
  getIt.registerLazySingleton<ZingHrRepository>(() => ZingHrRepositoryImpl());

  // COSEC
  getIt.registerLazySingleton<CosecRepository>(() => CosecRepositoryImpl());
}
