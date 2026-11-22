import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/payment_result_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/paymob_remote_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymobRemoteDataSource remoteDataSource;

  PaymentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({Failure? failure, PaymentResultEntity? result})> processPayment({
    required String appointmentId,
    required int amountInEgp,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
  }) async {
    try {
      final result = await remoteDataSource.processMockPayment(
        appointmentId: appointmentId,
        amountInEgp: amountInEgp,
        cardNumber: cardNumber,
        expiryDate: expiryDate,
        cvv: cvv,
      );
      return (failure: null, result: result);
    } on ServerException catch (e) {
      return (failure: ServerFailure(e.message), result: null);
    } catch (e) {
      return (failure: ServerFailure(e.toString()), result: null);
    }
  }
}