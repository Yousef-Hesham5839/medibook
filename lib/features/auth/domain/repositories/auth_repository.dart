import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({Failure? failure, UserEntity? user})> login(String email, String password);
  Future<({Failure? failure, UserEntity? user})> register(String name, String email, String password);
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
}