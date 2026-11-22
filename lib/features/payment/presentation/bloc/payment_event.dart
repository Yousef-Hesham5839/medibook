import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();
  @override
  List<Object?> get props => [];
}

class SubmitPaymentEvent extends PaymentEvent {
  final String appointmentId;
  final int amountInEgp;
  final String cardNumber;
  final String expiryDate;
  final String cvv;

  const SubmitPaymentEvent({
    required this.appointmentId,
    required this.amountInEgp,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
  });

  @override
  List<Object?> get props => [appointmentId, amountInEgp, cardNumber, expiryDate, cvv];
}