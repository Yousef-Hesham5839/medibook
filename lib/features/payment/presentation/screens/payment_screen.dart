import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/services/notification_service.dart';
import '../../../booking/domain/entities/appointment_entity.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';

class PaymentScreen extends StatelessWidget {
  final AppointmentEntity appointment;

  const PaymentScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PaymentBloc>(),
      child: _PaymentView(appointment: appointment),
    );
  }
}

class _PaymentView extends StatefulWidget {
  final AppointmentEntity appointment;

  const _PaymentView({required this.appointment});

  @override
  State<_PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<_PaymentView> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController(text: '4111 2222 3333 4444');
  final _expiryController = TextEditingController(text: '12/28');
  final _cvvController = TextEditingController(text: '123');

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _onPayPressed() {
    if (_formKey.currentState!.validate()) {
      context.read<PaymentBloc>().add(
            SubmitPaymentEvent(
              appointmentId: widget.appointment.id,
              amountInEgp: widget.appointment.fee,
              cardNumber: _cardNumberController.text,
              expiryDate: _expiryController.text,
              cvv: _cvvController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appointment = widget.appointment;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.payNow),
      ),
      body: BlocConsumer<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state is PaymentSuccess) {
            NotificationService.showInAppNotification(
              title: 'Payment Successful! 💳',
              body: '${appointment.fee} EGP paid for Dr. ${appointment.doctorName}. Transaction ID: ${state.result.transactionId}',
            );

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => AlertDialog(
                icon: const Icon(Icons.verified, color: Colors.green, size: 60),
                title: const Text('Payment Completed!'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Paid: ${appointment.fee} EGP'),
                    const SizedBox(height: 8),
                    Text(
                      'Ref: ${state.result.transactionId}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          } else if (state is PaymentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is PaymentLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0A6EBD), Color(0xFF00D4FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0A6EBD).withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Paymob Secure 3DS',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Icon(Icons.credit_card, color: Colors.white, size: 32),
                          ],
                        ),
                        Text(
                          _cardNumberController.text,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Amount', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                Text(
                                  '${appointment.fee} EGP',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Expires', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                Text(
                                  _expiryController.text,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  TextFormField(
                    controller: _cardNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Card Number',
                      prefixIcon: Icon(Icons.payment),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Enter card number' : null,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryController,
                          decoration: const InputDecoration(
                            labelText: 'MM/YY',
                            prefixIcon: Icon(Icons.date_range),
                          ),
                          validator: (v) => v == null || v.isEmpty ? 'Expiry required' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'CVV',
                            prefixIcon: Icon(Icons.security),
                          ),
                          validator: (v) => v == null || v.isEmpty ? 'CVV required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  ElevatedButton(
                    onPressed: isLoading ? null : _onPayPressed,
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text('${l10n.payNow} (${appointment.fee} EGP)', style: const TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}