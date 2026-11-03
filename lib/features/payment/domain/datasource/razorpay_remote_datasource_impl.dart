import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/payment/domain/datasource/razorpay_remote_datasource.dart';
import 'package:housizy/features/payment/domain/models/razorpay_create_order_model.dart';
import 'package:housizy/features/payment/domain/models/razorpay_verify_payment_model.dart';

class RazorpayRemoteDatasourceImpl implements RazorpayRemoteDatasource {
  final ApiClient apiClient;

  RazorpayRemoteDatasourceImpl(this.apiClient);

  @override
  Future<RazorpayCreateOrderResponse> createOrder({
    required String notes,
    String? addressId,
    String? siteId,
    String? couponId,
  }) async {
    return await apiClient.post(
      url: ApiConstants.orders,
      data: {
        'paymentMethod': 'ONLINE',
        'notes': notes,
        if (addressId != null) 'addressId': addressId,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (couponId != null) 'couponId': couponId,
      },
      parser: RazorpayCreateOrderResponse.fromJson,
    );
  }

  @override
  Future<RazorpayVerifyPaymentResponse> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    return apiClient.post(
      url: ApiConstants.verifyPayment,
      data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
      parser: RazorpayVerifyPaymentResponse.fromJson,
    );
  }

  @override
  Future<RazorpayCreateOrderResponse> createRFQorder({required String rfqId}) {
    final url = "${ApiConstants.RFQ}/$rfqId/accept";
    return apiClient.post(
      url: url,
      data: {"paymentMethod": "ONLINE"},
      parser: RazorpayCreateOrderResponse.fromJson,
    );
  }
}
