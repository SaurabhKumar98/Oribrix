import 'package:equatable/equatable.dart';
import 'package:housizy/features/payment/domain/models/razorpay_create_order_model.dart';

class RazorpayState extends Equatable {
  final bool loading;
  final bool verifying;
  final bool paymentSuccess;

  final String? errorMessage;
  final String? successMessage;

  final RazorpayCreateOrderData? orderData;

  const RazorpayState({
    this.loading = false,
    this.verifying = false,
    this.paymentSuccess = false,
    this.errorMessage,
    this.successMessage,
    this.orderData,
  });

  RazorpayState copyWith({
    bool? loading,
    bool? verifying,
    bool? paymentSuccess,
    String? errorMessage,
    String? successMessage,
    RazorpayCreateOrderData? orderData,
    bool clearError = false,
  }) {
    return RazorpayState(
      loading: loading ?? this.loading,
      verifying: verifying ?? this.verifying,
      paymentSuccess: paymentSuccess ?? this.paymentSuccess,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      orderData: orderData ?? this.orderData,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    verifying,
    paymentSuccess,
    errorMessage,
    successMessage,
    orderData,
  ];
}
