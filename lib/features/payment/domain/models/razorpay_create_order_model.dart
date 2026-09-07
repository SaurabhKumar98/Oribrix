class RazorpayCreateOrderResponse {
  final bool success;
  final String message;
  final RazorpayCreateOrderData? data;

  const RazorpayCreateOrderResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory RazorpayCreateOrderResponse.fromJson(Map<String, dynamic> json) {
    return RazorpayCreateOrderResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? RazorpayCreateOrderData.fromJson(json['data'])
          : null,
    );
  }
}

class RazorpayCreateOrderData {
  final String orderId;
  final String id;
  final String razorpayOrderId;
  final String razorpayKeyId;

  const RazorpayCreateOrderData({
    required this.orderId,
    required this.id,
    required this.razorpayOrderId,
    required this.razorpayKeyId,
  });

  factory RazorpayCreateOrderData.fromJson(Map<String, dynamic> json) {
    return RazorpayCreateOrderData(
      orderId: json['orderId'] ?? '',
      id: json['_id'] ?? '',
      razorpayOrderId: json['razorpayOrderId'] ?? '',
      razorpayKeyId: json['razorpayKeyId'] ?? '',
    );
  }
}
