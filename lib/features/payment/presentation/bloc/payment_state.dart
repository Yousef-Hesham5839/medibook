import 'package:equatable/equatable.dart';
import '../../domain/entities/payment_result_entity.dart';

abstract class PaymentState extends Equatable {
  const PaymentState();
  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}

class PaymentLoading extends PaymentState {}

class PaymentSuccess extends PaymentState {
  final PaymentResultEntity result;
  const PaymentSuccess(this.result);
  @override
  List<Object?> get props => [result];
}

class PaymentError extends PaymentState {
  final String message;
  const PaymentError(this.message);
  @override
  List<Object?> get props => [message];
}