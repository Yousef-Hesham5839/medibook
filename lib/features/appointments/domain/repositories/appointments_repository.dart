import '../../../../core/error/failures.dart';
import '../../../booking/domain/entities/appointment_entity.dart';

abstract class AppointmentsRepository {
  Stream<List<AppointmentEntity>> getPatientAppointments(String patientId);
  Stream<List<AppointmentEntity>> getAllAppointments();
  Future<({Failure? failure, bool isSuccess})> cancelAppointment(String appointmentId);
  Future<({Failure? failure, bool isSuccess})> updateStatus(String appointmentId, String newStatus);
}