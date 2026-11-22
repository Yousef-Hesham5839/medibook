import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/doctors_repository.dart';
import '../datasources/doctors_remote_data_source.dart';
import '../models/doctor_model.dart';

class DoctorsRepositoryImpl implements DoctorsRepository {
  final DoctorsRemoteDataSource remoteDataSource;

  DoctorsRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<DoctorEntity>> getDoctorsStream() {
    return remoteDataSource.getDoctorsStream();
  }

  @override
  Future<({Failure? failure, bool isSuccess})> addDoctor(DoctorEntity doctor) async {
    try {
      final model = DoctorModel(
        id: doctor.id,
        name: doctor.name,
        specialty: doctor.specialty,
        imageUrl: doctor.imageUrl,
        rating: doctor.rating,
        bio: doctor.bio,
        availableSlots: doctor.availableSlots,
        consultationFee: doctor.consultationFee,
      );
      await remoteDataSource.addDoctor(model);
      return (failure: null, isSuccess: true);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), isSuccess: false);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), isSuccess: false);
    }
  }

  @override
  Future<({Failure? failure, bool isSuccess})> updateDoctor(DoctorEntity doctor) async {
    try {
      final model = DoctorModel(
        id: doctor.id,
        name: doctor.name,
        specialty: doctor.specialty,
        imageUrl: doctor.imageUrl,
        rating: doctor.rating,
        bio: doctor.bio,
        availableSlots: doctor.availableSlots,
        consultationFee: doctor.consultationFee,
      );
      await remoteDataSource.updateDoctor(model);
      return (failure: null, isSuccess: true);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), isSuccess: false);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), isSuccess: false);
    }
  }

  @override
  Future<({Failure? failure, bool isSuccess})> deleteDoctor(String doctorId) async {
    try {
      await remoteDataSource.deleteDoctor(doctorId);
      return (failure: null, isSuccess: true);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), isSuccess: false);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), isSuccess: false);
    }
  }
}