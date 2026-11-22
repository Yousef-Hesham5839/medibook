import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../../../booking/data/models/appointment_model.dart';

abstract class AppointmentsRemoteDataSource {
  Stream<List<AppointmentModel>> getPatientAppointments(String patientId);
  Stream<List<AppointmentModel>> getAllAppointments();
  Future<void> cancelAppointment(String appointmentId);
  Future<void> updateAppointmentStatus(String appointmentId, String newStatus);
}

class AppointmentsRemoteDataSourceImpl implements AppointmentsRemoteDataSource {
  final FirebaseFirestore firestore;

  AppointmentsRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<AppointmentModel>> getPatientAppointments(String patientId) {
    return firestore
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => AppointmentModel.fromJson(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Stream<List<AppointmentModel>> getAllAppointments() {
    return firestore.collection('appointments').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => AppointmentModel.fromJson(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Future<void> cancelAppointment(String appointmentId) async {
    await updateAppointmentStatus(appointmentId, 'cancelled');
  }

  @override
  Future<void> updateAppointmentStatus(String appointmentId, String newStatus) async {
    try {
      await firestore.collection('appointments').doc(appointmentId).update({
        'status': newStatus,
      });
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}