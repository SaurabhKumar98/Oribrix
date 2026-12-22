import 'package:housizy/features/payment/domain/datasource/razorpay_remote_datasource.dart';
import 'package:housizy/features/payment/domain/models/razorpay_create_order_model.dart';
import 'package:housizy/features/payment/domain/models/razorpay_verify_payment_model.dart';
import 'package:housizy/features/payment/domain/repository/razorpay_repository.dart';

class RazorpayRepositoryImpl implements RazorpayRepository {
  final RazorpayRemoteDatasource datasource;

  RazorpayRepositoryImpl(this.datasource);

  @override
  Future<RazorpayCreateOrderResponse> createOrder({
    required String notes,
    String? addressId,
    String? siteId,
    String? couponId,
    String? deliveryDate,
    String? rfqId,
    String? deliveryMethod,
    String? expressQuoteId,
  }) {
    return datasource.createOrder(
      notes: notes,
      addressId: addressId,
      siteId: siteId,
      couponId: couponId,
      deliveryDate: deliveryDate,
      rfqId: rfqId,
      deliveryMethod: deliveryMethod,
      expressQuoteId: expressQuoteId,
    );
  }

  @override
  Future<RazorpayVerifyPaymentResponse> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return datasource.verifyPayment(
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }

  @override
  Future<RazorpayCreateOrderResponse> createRFQorder({required String rfqId}) {
    return datasource.createRFQorder(rfqId: rfqId);
  }

  @override
  Future<RazorpayVerifyPaymentResponse> verifyRfqPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return datasource.verifyRfqPayment(
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }

  @override
  Future<RazorpayPaymentFailedResponse> reportRfqPaymentFailed({
    required String razorpayOrderId,
    required String reason,
  }) {
    return datasource.reportRfqPaymentFailed(
      razorpayOrderId: razorpayOrderId,
      reason: reason,
    );
  }
}
