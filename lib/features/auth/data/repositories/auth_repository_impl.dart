import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({Failure? failure, UserEntity? user})> login(String email, String password) async {
    try {
      final user = await remoteDataSource.login(email: email, password: password);
      return (failure: null, user: user);
    } on AuthException catch (e) {
      return (failure: AuthFailure(e.message), user: null);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), user: null);
    }
  }

  @override
  Future<({Failure? failure, UserEntity? user})> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.register(name: name, email: email, password: password);
      return (failure: null, user: user);
    } on AuthException catch (e) {
      return (failure: AuthFailure(e.message), user: null);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), user: null);
    }
  }

  @override
  Future<void> logout() async {
    await remoteDataSource.logout();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return await remoteDataSource.getCurrentUser();
  }
}