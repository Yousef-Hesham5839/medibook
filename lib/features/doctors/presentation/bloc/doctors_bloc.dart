import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/doctors_repository.dart';
import 'doctors_event.dart';
import 'doctors_state.dart';

class DoctorsBloc extends Bloc<DoctorsEvent, DoctorsState> {
  final DoctorsRepository repository;

  DoctorsBloc({required this.repository}) : super(DoctorsInitial()) {
    on<FetchDoctorsEvent>((event, emit) async {
      emit(DoctorsLoading());
      final result = await repository.getDoctors();
      if (result.failure != null) {
        emit(DoctorsError(result.failure!.message));
      } else {
        final doctors = result.doctors ?? [];
        emit(DoctorsLoaded(allDoctors: doctors, filteredDoctors: doctors));
      }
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
}