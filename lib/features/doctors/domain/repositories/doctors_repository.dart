import '../../../../core/error/failures.dart';
import '../entities/doctor_entity.dart';

abstract class DoctorsRepository {
  Future<({Failure? failure, List<DoctorEntity>? doctors})> getDoctors();
}