import 'package:housizy/features/payment/domain/models/razorpay_create_order_model.dart';
import 'package:housizy/features/payment/domain/models/razorpay_verify_payment_model.dart';

abstract class RazorpayRemoteDatasource {
  Future<RazorpayCreateOrderResponse> createOrder({
    required String notes,
    String? addressId,
    String? siteId,
    String? couponId,
    String? deliveryDate,
    String? rfqId,
  });

  Future<RazorpayVerifyPaymentResponse> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<RazorpayCreateOrderResponse> createRFQorder({required String rfqId});

  Future<RazorpayVerifyPaymentResponse> verifyRfqPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<RazorpayPaymentFailedResponse> reportRfqPaymentFailed({
    required String razorpayOrderId,
    required String reason,
  });
}
