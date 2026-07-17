import 'package:equatable/equatable.dart';

enum UserRole { md, lead, employee, technician }

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatar;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatar,
  });

  @override
  List<Object?> get props => [id, name, email, role, avatar];
}
