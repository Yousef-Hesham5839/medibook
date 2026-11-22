import 'package:equatable/equatable.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}

class CreateAppointmentEvent extends BookingEvent {
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String date;
  final String time;
  final int fee;

  const CreateAppointmentEvent({
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.time,
    required this.fee,
  });

  @override
  List<Object?> get props => [
        patientId,
        patientName,
        doctorId,
        doctorName,
        doctorSpecialty,
        date,
        time,
        fee,
      ];
}