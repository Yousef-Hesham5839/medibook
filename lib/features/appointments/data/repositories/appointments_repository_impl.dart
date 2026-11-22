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
  Stream<List<AppointmentEntity>> getAllAppointments() {
    return remoteDataSource.getAllAppointments();
  }

  @override
  Future<({Failure? failure, bool isSuccess})> cancelAppointment(String appointmentId) async {
    return updateStatus(appointmentId, 'cancelled');
  }

  @override
  Future<({Failure? failure, bool isSuccess})> updateStatus(String appointmentId, String newStatus) async {
    try {
      await remoteDataSource.updateAppointmentStatus(appointmentId, newStatus);
      return (failure: null, isSuccess: true);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), isSuccess: false);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), isSuccess: false);
    }
  }
}