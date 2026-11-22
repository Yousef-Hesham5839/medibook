import 'package:equatable/equatable.dart';
import '../../domain/entities/appointment_entity.dart';

abstract class BookingState extends Equatable {
  const BookingState();
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingSuccess extends BookingState {
  final AppointmentEntity appointment;
  const BookingSuccess(this.appointment);
  @override
  List<Object?> get props => [appointment];
}

class BookingError extends BookingState {
  final String message;
  const BookingError(this.message);
  @override
  List<Object?> get props => [message];
}