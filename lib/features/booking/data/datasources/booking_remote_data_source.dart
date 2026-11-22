import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/appointment_model.dart';

abstract class BookingRemoteDataSource {
  Future<AppointmentModel> createAppointment({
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

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final FirebaseFirestore firestore;

  BookingRemoteDataSourceImpl({required this.firestore});

  @override
  Future<AppointmentModel> createAppointment({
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
      final docRef = firestore.collection('appointments').doc();

      final appointment = AppointmentModel(
        id: docRef.id,
        patientId: patientId,
        patientName: patientName,
        doctorId: doctorId,
        doctorName: doctorName,
        doctorSpecialty: doctorSpecialty,
        date: date,
        time: time,
        fee: fee,
        status: 'pending',
        paymentStatus: 'unpaid',
        createdAt: DateTime.now(),
      );

      await docRef.set(appointment.toJson());
      return appointment;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}