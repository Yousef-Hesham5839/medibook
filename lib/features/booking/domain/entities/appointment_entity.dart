import 'package:equatable/equatable.dart';

class AppointmentEntity extends Equatable {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String date;
  final String time;
  final int fee;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;

  const AppointmentEntity({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.time,
    required this.fee,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        patientName,
        doctorId,
        doctorName,
        doctorSpecialty,
        date,
        time,
        fee,
        status,
        paymentStatus,
        createdAt,
      ];
}