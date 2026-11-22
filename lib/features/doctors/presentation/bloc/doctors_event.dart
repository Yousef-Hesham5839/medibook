import 'package:equatable/equatable.dart';
import '../../domain/entities/doctor_entity.dart';

abstract class DoctorsEvent extends Equatable {
  const DoctorsEvent();
  @override
  List<Object?> get props => [];
}

class FetchDoctorsEvent extends DoctorsEvent {}

class DoctorsUpdatedEvent extends DoctorsEvent {
  final List<DoctorEntity> doctors;
  const DoctorsUpdatedEvent(this.doctors);
  @override
  List<Object?> get props => [doctors];
}

class FilterBySpecialtyEvent extends DoctorsEvent {
  final String specialty;
  const FilterBySpecialtyEvent(this.specialty);
  @override
  List<Object?> get props => [specialty];
}

class SearchDoctorsEvent extends DoctorsEvent {
  final String query;
  const SearchDoctorsEvent(this.query);
  @override
  List<Object?> get props => [query];
}