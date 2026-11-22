import 'package:equatable/equatable.dart';

class DoctorEntity extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final String imageUrl;
  final double rating;
  final String bio;
  final List<String> availableSlots;
  final int consultationFee;

  const DoctorEntity({
    required this.id,
    required this.name,
    required this.specialty,
    required this.imageUrl,
    required this.rating,
    required this.bio,
    required this.availableSlots,
    required this.consultationFee,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        imageUrl,
        rating,
        bio,
        availableSlots,
        consultationFee,
      ];
}