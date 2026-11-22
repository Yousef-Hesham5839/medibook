import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../booking/domain/entities/appointment_entity.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../datasources/appointments_remote_data_source.dart';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  final AppointmentsRemoteDataSource remoteDataSource;

  AppointmentsRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<AppointmentEntity>> getPatientAppointments(String patientId) {
    return remoteDataSource.getPatientAppointments(patientId);
  }

  @override
  Future<({Failure? failure, bool isSuccess})> cancelAppointment(String appointmentId) async {
    try {
      await remoteDataSource.cancelAppointment(appointmentId);
      return (failure: null, isSuccess: true);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), isSuccess: false);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), isSuccess: false);
    }
  }
}