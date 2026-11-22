import '../../../../core/error/failures.dart';
import '../entities/doctor_entity.dart';

abstract class DoctorsRepository {
  Stream<List<DoctorEntity>> getDoctorsStream();
  Future<({Failure? failure, bool isSuccess})> addDoctor(DoctorEntity doctor);
  Future<({Failure? failure, bool isSuccess})> updateDoctor(DoctorEntity doctor);
  Future<({Failure? failure, bool isSuccess})> deleteDoctor(String doctorId);
}