import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../../../booking/data/models/appointment_model.dart';

abstract class AppointmentsRemoteDataSource {
  Stream<List<AppointmentModel>> getPatientAppointments(String patientId);
  Future<void> cancelAppointment(String appointmentId);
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
      // ترتيب في الذاكرة لتجنب الحاجة لـ Composite Index
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Future<void> cancelAppointment(String appointmentId) async {
    try {
      await firestore.collection('appointments').doc(appointmentId).update({
        'status': 'cancelled',
      });
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}