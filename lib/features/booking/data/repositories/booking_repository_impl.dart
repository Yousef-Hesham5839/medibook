import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/appointment_entity.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;

  BookingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({Failure? failure, AppointmentEntity? appointment})> createAppointment({
    required String patientId,
    required String patientName,
    required String doctorId,
    required String doctorName,
    required String doctorSpecialty,
    required String date,
    required String time,
    required int fee,
  }) async {
    try {
      final appointment = await remoteDataSource.createAppointment(
        patientId: patientId,
        patientName: patientName,
        doctorId: doctorId,
        doctorName: doctorName,
        doctorSpecialty: doctorSpecialty,
        date: date,
        time: time,
        fee: fee,
      );
      return (failure: null, appointment: appointment);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), appointment: null);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), appointment: null);
    }
  }
}