import '../../domain/entities/user_entity.dart';
import '../../domain/repository/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<UserEntity> login(String email, String password) async {
    // Mock login logic
    await Future.delayed(const Duration(seconds: 1));
    if (email.contains('admin')) {
      return const UserModel(id: '1', name: 'Admin User', email: 'admin@niagara.com', role: UserRole.md);
    }
    return const UserModel(id: '2', name: 'John Employee', email: 'john@niagara.com', role: UserRole.employee);
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return null;
  }
}
