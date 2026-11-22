import '../../../../core/error/failures.dart';
import '../../../booking/domain/entities/appointment_entity.dart';

abstract class AppointmentsRepository {
  Stream<List<AppointmentEntity>> getPatientAppointments(String patientId);
  Future<({Failure? failure, bool isSuccess})> cancelAppointment(String appointmentId);
}