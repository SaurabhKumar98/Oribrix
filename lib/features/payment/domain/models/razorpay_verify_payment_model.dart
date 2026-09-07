class RazorpayVerifyPaymentResponse {
  final bool success;
  final String message;
  final RazorpayVerifyPaymentData? data;

  const RazorpayVerifyPaymentResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory RazorpayVerifyPaymentResponse.fromJson(Map<String, dynamic> json) {
    return RazorpayVerifyPaymentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? RazorpayVerifyPaymentData.fromJson(json['data'])
          : null,
    );
  }
}

class RazorpayVerifyPaymentData {
  final String message;
  final String orderId;

  const RazorpayVerifyPaymentData({
    required this.message,
    required this.orderId,
  });

  factory RazorpayVerifyPaymentData.fromJson(Map<String, dynamic> json) {
    return RazorpayVerifyPaymentData(
      message: json['message'] ?? '',
      orderId: json['orderId'] ?? '',
    );
  }
}
