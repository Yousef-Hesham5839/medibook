import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/payment_result_entity.dart';

abstract class PaymobRemoteDataSource {
  Future<PaymentResultEntity> processMockPayment({
    required String appointmentId,
    required int amountInEgp,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
  });
}

class PaymobRemoteDataSourceImpl implements PaymobRemoteDataSource {
  final FirebaseFirestore firestore;
  final http.Client client;

  static const String baseUrl = 'https://accept.paymob.com/api';

  PaymobRemoteDataSourceImpl({
    required this.firestore,
    required this.client,
  });

  @override
  Future<PaymentResultEntity> processMockPayment({
    required String appointmentId,
    required int amountInEgp,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
  }) async {
    try {
      await Future.delayed(const Duration(seconds: 2));

      final cleanCard = cardNumber.replaceAll(' ', '');
      if (cleanCard.length < 16) {
        throw const ServerException('Invalid card number. Must be 16 digits.');
      }
      if (cvv.length < 3) {
        throw const ServerException('Invalid CVV code.');
      }

      final transactionId = 'PAYMOB-${DateTime.now().millisecondsSinceEpoch}';

      await firestore.collection('appointments').doc(appointmentId).update({
        'paymentStatus': 'paid',
        'status': 'confirmed',
        'transactionId': transactionId,
        'paidAt': FieldValue.serverTimestamp(),
      });

      return PaymentResultEntity(
        isSuccess: true,
        transactionId: transactionId,
        message: 'Payment of $amountInEgp EGP completed successfully via Paymob.',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}