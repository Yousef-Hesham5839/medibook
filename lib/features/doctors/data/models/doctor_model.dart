import '../../domain/entities/doctor_entity.dart';

class DoctorModel extends DoctorEntity {
  const DoctorModel({
    required super.id,
    required super.name,
    required super.specialty,
    required super.imageUrl,
    required super.rating,
    required super.bio,
    required super.availableSlots,
    required super.consultationFee,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json, String id) {
    return DoctorModel(
      id: id,
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      imageUrl: json['imageUrl'] ?? 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=500',
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 4.8,
      bio: json['bio'] ?? '',
      availableSlots: List<String>.from(json['availableSlots'] ?? []),
      consultationFee: json['consultationFee'] ?? 300,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'specialty': specialty,
      'imageUrl': imageUrl,
      'rating': rating,
      'bio': bio,
      'availableSlots': availableSlots,
      'consultationFee': consultationFee,
    };
  }
}