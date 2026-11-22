import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/doctors_repository.dart';
import 'doctors_event.dart';
import 'doctors_state.dart';

class DoctorsBloc extends Bloc<DoctorsEvent, DoctorsState> {
  final DoctorsRepository repository;
  StreamSubscription? _subscription;

  DoctorsBloc({required this.repository}) : super(DoctorsInitial()) {
    on<FetchDoctorsEvent>((event, emit) {
      emit(DoctorsLoading());
      _subscription?.cancel();
      _subscription = repository.getDoctorsStream().listen(
        (doctors) {
          add(DoctorsUpdatedEvent(doctors));
        },
        onError: (error) {
          emit(DoctorsError(error.toString()));
        },
      );
    });

    on<DoctorsUpdatedEvent>((event, emit) {
      String currentSpecialty = 'All';
      String currentQuery = '';

      if (state is DoctorsLoaded) {
        currentSpecialty = (state as DoctorsLoaded).selectedSpecialty;
        currentQuery = (state as DoctorsLoaded).searchQuery;
      }

      final filtered = _filter(event.doctors, currentSpecialty, currentQuery);
      emit(DoctorsLoaded(
        allDoctors: event.doctors,
        filteredDoctors: filtered,
        selectedSpecialty: currentSpecialty,
        searchQuery: currentQuery,
      ));
    });

    on<FilterBySpecialtyEvent>((event, emit) {
      if (state is DoctorsLoaded) {
        final current = state as DoctorsLoaded;
        final filtered = _filter(current.allDoctors, event.specialty, current.searchQuery);
        emit(DoctorsLoaded(
          allDoctors: current.allDoctors,
          filteredDoctors: filtered,
          selectedSpecialty: event.specialty,
          searchQuery: current.searchQuery,
        ));
      }
    });

    on<SearchDoctorsEvent>((event, emit) {
      if (state is DoctorsLoaded) {
        final current = state as DoctorsLoaded;
        final filtered = _filter(current.allDoctors, current.selectedSpecialty, event.query);
        emit(DoctorsLoaded(
          allDoctors: current.allDoctors,
          filteredDoctors: filtered,
          selectedSpecialty: current.selectedSpecialty,
          searchQuery: event.query,
        ));
      }
    });
  }

  List<DoctorEntity> _filter(List<DoctorEntity> list, String specialty, String query) {
    return list.where((doc) {
      final matchesSpecialty = specialty == 'All' || doc.specialty.toLowerCase() == specialty.toLowerCase();
      final matchesQuery = query.isEmpty ||
          doc.name.toLowerCase().contains(query.toLowerCase()) ||
          doc.specialty.toLowerCase().contains(query.toLowerCase());
      return matchesSpecialty && matchesQuery;
    }).toList();
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}