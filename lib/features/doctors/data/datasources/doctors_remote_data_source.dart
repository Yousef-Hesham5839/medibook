import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/doctor_model.dart';

abstract class DoctorsRemoteDataSource {
  Stream<List<DoctorModel>> getDoctorsStream();
  Future<void> addDoctor(DoctorModel doctor);
  Future<void> updateDoctor(DoctorModel doctor);
  Future<void> deleteDoctor(String doctorId);
  Future<void> seedMockDoctors();
}

class DoctorsRemoteDataSourceImpl implements DoctorsRemoteDataSource {
  final FirebaseFirestore firestore;

  DoctorsRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<DoctorModel>> getDoctorsStream() {
    return firestore.collection('doctors').snapshots().asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        await seedMockDoctors();
        final freshSnapshot = await firestore.collection('doctors').get();
        return freshSnapshot.docs
            .map((doc) => DoctorModel.fromJson(doc.data(), doc.id))
            .toList();
      }
      return snapshot.docs
          .map((doc) => DoctorModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> addDoctor(DoctorModel doctor) async {
    try {
      await firestore.collection('doctors').add(doctor.toJson());
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> updateDoctor(DoctorModel doctor) async {
    try {
      await firestore.collection('doctors').doc(doctor.id).update(doctor.toJson());
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteDoctor(String doctorId) async {
    try {
      await firestore.collection('doctors').doc(doctorId).delete();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> seedMockDoctors() async {
    final batch = firestore.batch();
    final doctorsCollection = firestore.collection('doctors');

    final mockDoctors = [
      {
        'name': 'Dr. Sarah Ahmed',
        'specialty': 'Cardiology',
        'imageUrl': 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=500',
        'rating': 4.9,
        'bio': 'Senior Consultant Cardiologist with 12+ years of experience in cardiovascular diseases.',
        'availableSlots': ['09:00 AM', '10:30 AM', '01:00 PM', '04:00 PM'],
        'consultationFee': 450,
      },
      {
        'name': 'Dr. Omar Khaled',
        'specialty': 'Dermatology',
        'imageUrl': 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=500',
        'rating': 4.8,
        'bio': 'Specialist in clinical dermatology, laser therapy, and advanced skin care.',
        'availableSlots': ['11:00 AM', '12:30 PM', '03:00 PM', '05:30 PM'],
        'consultationFee': 350,
      },
      {
        'name': 'Dr. Mona Hassan',
        'specialty': 'Dentistry',
        'imageUrl': 'https://images.unsplash.com/photo-1594824813633-82084c718b56?w=500',
        'rating': 4.7,
        'bio': 'Orthodontist and cosmetic dental surgeon specialized in smile makeovers.',
        'availableSlots': ['10:00 AM', '02:00 PM', '06:00 PM'],
        'consultationFee': 300,
      },
      {
        'name': 'Dr. Tarek Youssef',
        'specialty': 'Pediatrics',
        'imageUrl': 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=500',
        'rating': 4.9,
        'bio': 'Consultant Pediatrician providing newborn care and childhood development programs.',
        'availableSlots': ['09:30 AM', '12:00 PM', '03:30 PM'],
        'consultationFee': 400,
      },
    ];

    for (var doctor in mockDoctors) {
      final docRef = doctorsCollection.doc();
      batch.set(docRef, doctor);
    }
    await batch.commit();
  }
}