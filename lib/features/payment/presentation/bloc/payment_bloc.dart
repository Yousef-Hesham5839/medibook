import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/payment_repository.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository repository;

  PaymentBloc({required this.repository}) : super(PaymentInitial()) {
    on<SubmitPaymentEvent>((event, emit) async {
      emit(PaymentLoading());

      final result = await repository.processPayment(
        appointmentId: event.appointmentId,
        amountInEgp: event.amountInEgp,
        cardNumber: event.cardNumber,
        expiryDate: event.expiryDate,
        cvv: event.cvv,
      );

      if (result.failure != null) {
        emit(PaymentError(result.failure!.message));
      } else if (result.result != null) {
        emit(PaymentSuccess(result.result!));
      }
    });
  }
}