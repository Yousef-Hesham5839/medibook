import '../../../../core/error/failures.dart';
import '../entities/appointment_entity.dart';

abstract class BookingRepository {
  Future<({Failure? failure, AppointmentEntity? appointment})> createAppointment({
    required String patientId,
    required String patientName,
    required String doctorId,
    required String doctorName,
    required String doctorSpecialty,
    required String date,
    required String time,
    required int fee,
  });
}