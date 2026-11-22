import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../doctors/domain/entities/doctor_entity.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import '../../../../core/services/notification_service.dart';
import '../../../payment/presentation/screens/payment_screen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final DoctorEntity doctor;
  final DateTime selectedDate;
  final String selectedTime;

  const BookingConfirmationScreen({
    super.key,
    required this.doctor,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BookingBloc>(),
      child: _BookingConfirmationView(
        doctor: doctor,
        selectedDate: selectedDate,
        selectedTime: selectedTime,
      ),
    );
  }
}

class _BookingConfirmationView extends StatelessWidget {
  final DoctorEntity doctor;
  final DateTime selectedDate;
  final String selectedTime;

  const _BookingConfirmationView({
    required this.doctor,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormatted = DateFormat('yyyy-MM-dd').format(selectedDate);
    final displayDate = DateFormat('EEE, d MMM yyyy').format(selectedDate);

    final authState = context.read<AuthBloc>().state;
    final user = (authState is Authenticated) ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.confirmBooking),
      ),
      body: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingSuccess) {
            NotificationService.showInAppNotification(
              title: 'Booking Confirmed! 🩺',
              body:
                  'Appointment with ${doctor.name} on $displayDate at $selectedTime is scheduled.',
            );

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => AlertDialog(
                icon: const Icon(Icons.check_circle_outline,
                    color: Colors.green, size: 60),
                title: const Text('Booking Confirmed!'),
                content: Text(
                  'Your appointment with ${doctor.name} on $displayDate at $selectedTime has been booked successfully.\n\nWould you like to pay the consultation fee online now?',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.pop(context); // Back from confirm
                      Navigator.pop(context); // Back to doctors list
                    },
                    child: const Text('Pay Later at Clinic'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PaymentScreen(appointment: state.appointment),
                        ),
                      );
                    },
                    child: Text(l10n.payNow),
                  ),
                ],
              ),
            );
          } else if (state is BookingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is BookingLoading;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(doctor.specialty,
                            style: TextStyle(color: Colors.grey[600])),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                size: 18, color: Color(0xFF0A6EBD)),
                            const SizedBox(width: 8),
                            Text(displayDate,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.access_time,
                                size: 18, color: Color(0xFF0A6EBD)),
                            const SizedBox(width: 8),
                            Text(selectedTime,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.fee,
                                style: const TextStyle(fontSize: 15)),
                            Text(
                              '${doctor.consultationFee} EGP',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0A6EBD),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: isLoading || user == null
                      ? null
                      : () {
                          context.read<BookingBloc>().add(
                                CreateAppointmentEvent(
                                  patientId: user.id,
                                  patientName: user.name,
                                  doctorId: doctor.id,
                                  doctorName: doctor.name,
                                  doctorSpecialty: doctor.specialty,
                                  date: dateFormatted,
                                  time: selectedTime,
                                  fee: doctor.consultationFee,
                                ),
                              );
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(l10n.confirmBooking,
                          style: const TextStyle(fontSize: 16)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
