import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../l10n/locale_cubit.dart';
import '../services/notification_service.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/doctors/data/datasources/doctors_remote_data_source.dart';
import '../../features/doctors/data/repositories/doctors_repository_impl.dart';
import '../../features/doctors/domain/repositories/doctors_repository.dart';
import '../../features/doctors/presentation/bloc/doctors_bloc.dart';
import '../../features/booking/data/datasources/booking_remote_data_source.dart';
import '../../features/booking/data/repositories/booking_repository_impl.dart';
import '../../features/booking/domain/repositories/booking_repository.dart';
import '../../features/booking/presentation/bloc/booking_bloc.dart';
import '../../features/payment/data/datasources/paymob_remote_data_source.dart';
import '../../features/payment/data/repositories/payment_repository_impl.dart';
import '../../features/payment/domain/repositories/payment_repository.dart';
import '../../features/payment/presentation/bloc/payment_bloc.dart';
import '../../features/appointments/data/datasources/appointments_remote_data_source.dart';
import '../../features/appointments/data/repositories/appointments_repository_impl.dart';
import '../../features/appointments/domain/repositories/appointments_repository.dart';
import '../../features/appointments/presentation/bloc/appointments_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // External
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton<FirebaseMessaging>(() => FirebaseMessaging.instance);
  getIt.registerLazySingleton<http.Client>(() => http.Client());

  // Core Services
  getIt.registerLazySingleton<LocaleCubit>(() => LocaleCubit());
  getIt.registerLazySingleton<NotificationService>(
    () => NotificationService(
      messaging: getIt(),
      firestore: getIt(),
      auth: getIt(),
    ),
  );

  // Auth Feature
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: getIt(),
      firestore: getIt(),
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(repository: getIt()),
  );

  // Doctors Feature
  getIt.registerLazySingleton<DoctorsRemoteDataSource>(
    () => DoctorsRemoteDataSourceImpl(firestore: getIt()),
  );
  getIt.registerLazySingleton<DoctorsRepository>(
    () => DoctorsRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerFactory<DoctorsBloc>(
    () => DoctorsBloc(repository: getIt()),
  );

  // Booking Feature
  getIt.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(firestore: getIt()),
  );
  getIt.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerFactory<BookingBloc>(
    () => BookingBloc(repository: getIt()),
  );

  // Payment Feature
  getIt.registerLazySingleton<PaymobRemoteDataSource>(
    () => PaymobRemoteDataSourceImpl(firestore: getIt(), client: getIt()),
  );
  getIt.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerFactory<PaymentBloc>(
    () => PaymentBloc(repository: getIt()),
  );

  // Appointments Feature
  getIt.registerLazySingleton<AppointmentsRemoteDataSource>(
    () => AppointmentsRemoteDataSourceImpl(firestore: getIt()),
  );
  getIt.registerLazySingleton<AppointmentsRepository>(
    () => AppointmentsRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerFactory<AppointmentsBloc>(
    () => AppointmentsBloc(repository: getIt()),
  );
}