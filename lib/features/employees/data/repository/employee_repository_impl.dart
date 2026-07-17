import '../../domain/entities/employee_entity.dart';
import '../../domain/repository/employee_repository.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  @override
  Future<List<EmployeeEntity>> getEmployees() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      const EmployeeEntity(
        id: '1',
        name: 'Alice Johnson',
        email: 'alice@niagara.com',
        role: 'Software Engineer',
        department: 'Engineering',
        status: EmployeeStatus.active,
        performanceScore: 4.8,
      ),
      const EmployeeEntity(
        id: '2',
        name: 'Bob Smith',
        email: 'bob@niagara.com',
        role: 'UI/UX Designer',
        department: 'Design',
        status: EmployeeStatus.active,
        performanceScore: 4.5,
      ),
      const EmployeeEntity(
        id: '3',
        name: 'Charlie Davis',
        email: 'charlie@niagara.com',
        role: 'Technician',
        department: 'Field Operations',
        status: EmployeeStatus.onLeave,
        performanceScore: 4.2,
      ),
    ];
  }
}
