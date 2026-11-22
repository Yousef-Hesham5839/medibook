import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/appointments_repository.dart';
import 'appointments_event.dart';
import 'appointments_state.dart';

class AppointmentsBloc extends Bloc<AppointmentsEvent, AppointmentsState> {
  final AppointmentsRepository repository;
  StreamSubscription? _subscription;

  AppointmentsBloc({required this.repository}) : super(AppointmentsInitial()) {
    on<SubscribeAppointmentsEvent>((event, emit) {
      emit(AppointmentsLoading());
      _subscription?.cancel();
      _subscription = repository
          .getPatientAppointments(event.patientId)
          .listen((appointments) {
        add(AppointmentsUpdatedEvent(appointments));
      });
    });

    on<AppointmentsUpdatedEvent>((event, emit) {
      emit(AppointmentsLoaded(event.appointments));
    });

    on<CancelAppointmentEvent>((event, emit) async {
      await repository.cancelAppointment(event.appointmentId);
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}