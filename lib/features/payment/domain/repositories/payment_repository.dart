import '../../../../core/error/failures.dart';
import '../entities/payment_result_entity.dart';

abstract class PaymentRepository {
  Future<({Failure? failure, PaymentResultEntity? result})> processPayment({
    required String appointmentId,
    required int amountInEgp,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
  });
}