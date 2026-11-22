import 'package:equatable/equatable.dart';
import '../../domain/entities/doctor_entity.dart';

abstract class DoctorsState extends Equatable {
  const DoctorsState();
  @override
  List<Object?> get props => [];
}

class DoctorsInitial extends DoctorsState {}

class DoctorsLoading extends DoctorsState {}

class DoctorsLoaded extends DoctorsState {
  final List<DoctorEntity> allDoctors;
  final List<DoctorEntity> filteredDoctors;
  final String selectedSpecialty;
  final String searchQuery;

  const DoctorsLoaded({
    required this.allDoctors,
    required this.filteredDoctors,
    this.selectedSpecialty = 'All',
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [allDoctors, filteredDoctors, selectedSpecialty, searchQuery];
}

class DoctorsError extends DoctorsState {
  final String message;
  const DoctorsError(this.message);
  @override
  List<Object?> get props => [message];
}