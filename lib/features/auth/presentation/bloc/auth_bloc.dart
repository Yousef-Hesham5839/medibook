import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc({required this.repository}) : super(AuthInitial()) {
    on<CheckAuthStatusEvent>((event, emit) async {
      emit(AuthLoading());
      final user = await repository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    });

    on<LoginEvent>((event, emit) async {
      emit(AuthLoading());
      final result = await repository.login(event.email, event.password);
      if (result.failure != null) {
        emit(AuthError(result.failure!.message));
      } else if (result.user != null) {
        emit(Authenticated(result.user!));
      }
    });

    on<RegisterEvent>((event, emit) async {
      emit(AuthLoading());
      final result = await repository.register(event.name, event.email, event.password);
      if (result.failure != null) {
        emit(AuthError(result.failure!.message));
      } else if (result.user != null) {
        emit(Authenticated(result.user!));
      }
    });

    on<LogoutEvent>((event, emit) async {
      emit(AuthLoading());
      await repository.logout();
      emit(Unauthenticated());
    });
  }
}