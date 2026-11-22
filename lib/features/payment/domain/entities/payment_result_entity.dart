import 'package:equatable/equatable.dart';

class PaymentResultEntity extends Equatable {
  final bool isSuccess;
  final String transactionId;
  final String message;

  const PaymentResultEntity({
    required this.isSuccess,
    required this.transactionId,
    required this.message,
  });

  @override
  List<Object?> get props => [isSuccess, transactionId, message];
}