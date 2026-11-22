import 'package:equatable/equatable.dart';
import '../../../booking/domain/entities/appointment_entity.dart';

abstract class AppointmentsEvent extends Equatable {
  const AppointmentsEvent();
  @override
  List<Object?> get props => [];
}

class SubscribeAppointmentsEvent extends AppointmentsEvent {
  final String patientId;
  const SubscribeAppointmentsEvent(this.patientId);
  @override
  List<Object?> get props => [patientId];
}

class AppointmentsUpdatedEvent extends AppointmentsEvent {
  final List<AppointmentEntity> appointments;
  const AppointmentsUpdatedEvent(this.appointments);
  @override
  List<Object?> get props => [appointments];
}

class CancelAppointmentEvent extends AppointmentsEvent {
  final String appointmentId;
  const CancelAppointmentEvent(this.appointmentId);
  @override
  List<Object?> get props => [appointmentId];
}