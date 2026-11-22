import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/booking_repository.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository repository;

  BookingBloc({required this.repository}) : super(BookingInitial()) {
    on<CreateAppointmentEvent>((event, emit) async {
      emit(BookingLoading());

      final result = await repository.createAppointment(
        patientId: event.patientId,
        patientName: event.patientName,
        doctorId: event.doctorId,
        doctorName: event.doctorName,
        doctorSpecialty: event.doctorSpecialty,
        date: event.date,
        time: event.time,
        fee: event.fee,
      );

      if (result.failure != null) {
        emit(BookingError(result.failure!.message));
      } else if (result.appointment != null) {
        emit(BookingSuccess(result.appointment!));
      }
    });
  }
}