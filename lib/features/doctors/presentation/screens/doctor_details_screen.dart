import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../data/models/doctor_model.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/doctors_repository.dart';
import '../../../booking/presentation/screens/booking_confirmation_screen.dart';

class DoctorDetailsScreen extends StatefulWidget {
  final DoctorEntity doctor;

  const DoctorDetailsScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  late DoctorEntity _currentDoctor;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _currentDoctor = widget.doctor;
    if (_currentDoctor.availableSlots.isNotEmpty) {
      _selectedSlot = _currentDoctor.availableSlots.first;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showEditDoctorDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: _currentDoctor.name);
    final specCtrl = TextEditingController(text: _currentDoctor.specialty);
    final feeCtrl = TextEditingController(text: _currentDoctor.consultationFee.toString());
    final imageCtrl = TextEditingController(text: _currentDoctor.imageUrl);
    final bioCtrl = TextEditingController(text: _currentDoctor.bio);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Doctor Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 8),
              TextField(controller: specCtrl, decoration: const InputDecoration(labelText: 'Specialty')),
              const SizedBox(height: 8),
              TextField(controller: feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fee (EGP)')),
              const SizedBox(height: 8),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
              const SizedBox(height: 8),
              TextField(controller: bioCtrl, decoration: const InputDecoration(labelText: 'Bio')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty) {
                final updated = DoctorModel(
                  id: _currentDoctor.id,
                  name: nameCtrl.text.trim(),
                  specialty: specCtrl.text.trim(),
                  imageUrl: imageCtrl.text.trim().isNotEmpty ? imageCtrl.text.trim() : _currentDoctor.imageUrl,
                  rating: _currentDoctor.rating,
                  bio: bioCtrl.text.trim(),
                  availableSlots: _currentDoctor.availableSlots,
                  consultationFee: int.tryParse(feeCtrl.text) ?? _currentDoctor.consultationFee,
                );

                await getIt<DoctorsRepository>().updateDoctor(updated);
                setState(() {
                  _currentDoctor = updated;
                });

                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Doctor updated successfully!')),
                  );
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteDoctor(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Doctor'),
        content: Text('Are you sure you want to remove ${_currentDoctor.name} from the system?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await getIt<DoctorsRepository>().deleteDoctor(_currentDoctor.id);
              if (ctx.mounted) Navigator.pop(ctx); // Close dialog
              if (context.mounted) {
                Navigator.pop(context); // Go back to doctors list
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${_currentDoctor.name} was removed.')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final doctor = _currentDoctor;
    final dateFormat = DateFormat('EEE, d MMM yyyy');

    final authState = context.watch<AuthBloc>().state;
    final isAdmin = (authState is Authenticated) && (authState.user.role == 'admin');

    return Scaffold(
      appBar: AppBar(
        title: Text(doctor.name),
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Doctor',
              onPressed: () => _showEditDoctorDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              tooltip: 'Delete Doctor',
              onPressed: () => _confirmDeleteDoctor(context),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Doctor Header Card
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: doctor.imageUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        width: 100,
                        height: 100,
                        color: Colors.grey[200],
                        child: const Icon(Icons.person, size: 50),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialty,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${doctor.rating}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${doctor.consultationFee} EGP',
                              style: const TextStyle(
                                color: Color(0xFF0A6EBD),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // About / Bio Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Doctor',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    doctor.bio,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (!isAdmin) ...[
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.selectDate,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _selectDate(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Color(0xFF0A6EBD)),
                            const SizedBox(width: 12),
                            Text(
                              dateFormat.format(_selectedDate),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.availableSlots,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: doctor.availableSlots.map((slot) {
                      final isSelected = _selectedSlot == slot;

                      return ChoiceChip(
                        label: Text(slot),
                        selected: !isAdmin && isSelected,
                        selectedColor: const Color(0xFF0A6EBD),
                        labelStyle: TextStyle(
                          color: (!isAdmin && isSelected) ? Colors.white : Colors.black87,
                          fontWeight: (!isAdmin && isSelected) ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: isAdmin
                            ? null
                            : (_) {
                                setState(() {
                                  _selectedSlot = slot;
                                });
                              },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            if (isAdmin)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber[700]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.admin_panel_settings, color: Colors.amber[800]),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Admin Mode Active\nManage this doctor with the Edit & Delete buttons in the top bar.',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomSheet: isAdmin
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _selectedSlot == null
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingConfirmationScreen(
                              doctor: doctor,
                              selectedDate: _selectedDate,
                              selectedTime: _selectedSlot!,
                            ),
                          ),
                        );
                      },
                child: Text(l10n.bookNow, style: const TextStyle(fontSize: 16)),
              ),
            ),
    );
  }
}