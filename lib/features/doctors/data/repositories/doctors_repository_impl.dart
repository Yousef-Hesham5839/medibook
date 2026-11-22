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
  Future<({Failure? failure, List<DoctorEntity>? doctors})> getDoctors() async {
    try {
      final doctors = await remoteDataSource.getDoctors();
      return (failure: null, doctors: doctors);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), doctors: null);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), doctors: null);
    }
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
}