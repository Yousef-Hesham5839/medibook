import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../booking/domain/entities/appointment_entity.dart';
import '../../../doctors/data/models/doctor_model.dart';
import '../../../doctors/domain/repositories/doctors_repository.dart';
import '../../domain/repositories/appointments_repository.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  void _showAddDoctorDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final specCtrl = TextEditingController(text: 'Cardiology');
    final feeCtrl = TextEditingController(text: '400');
    final bioCtrl = TextEditingController(text: 'Experienced specialist.');
    final imageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Doctor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name (e.g. Dr. Ahmed)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: specCtrl,
                decoration: const InputDecoration(labelText: 'Specialty'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Fee (EGP)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: imageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Image URL (Optional)',
                  hintText: 'https://example.com/photo.jpg',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bioCtrl,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty) {
                final finalImageUrl = imageCtrl.text.trim().isNotEmpty
                    ? imageCtrl.text.trim()
                    : 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=500';

                final newDoctor = DoctorModel(
                  id: '',
                  name: nameCtrl.text.trim(),
                  specialty: specCtrl.text.trim(),
                  imageUrl: finalImageUrl,
                  rating: 5.0,
                  bio: bioCtrl.text.trim(),
                  availableSlots: const ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM'],
                  consultationFee: int.tryParse(feeCtrl.text) ?? 350,
                );

                await getIt<DoctorsRepository>().addDoctor(newDoctor);

                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Doctor added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = getIt<AppointmentsRepository>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.admin),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDoctorDialog(context),
        backgroundColor: const Color(0xFF0A6EBD),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Doctor', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<List<AppointmentEntity>>(
        stream: repo.getAllAppointments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('No system appointments found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              final isConfirmed = item.status == 'confirmed';
              final isCancelled = item.status == 'cancelled';

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Patient: ${item.patientName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            item.status.toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isConfirmed ? Colors.green : (isCancelled ? Colors.red : Colors.orange),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Doctor: ${item.doctorName} (${item.doctorSpecialty})', style: TextStyle(color: Colors.grey[700])),
                      Text('${item.date} at ${item.time} • ${item.fee} EGP (${item.paymentStatus})', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!isConfirmed && !isCancelled)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                minimumSize: const Size(100, 36),
                              ),
                              onPressed: () => repo.updateStatus(item.id, 'confirmed'),
                              child: const Text('Confirm'),
                            ),
                          const SizedBox(width: 8),
                          if (!isCancelled)
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                              onPressed: () => repo.updateStatus(item.id, 'cancelled'),
                              child: const Text('Cancel'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}