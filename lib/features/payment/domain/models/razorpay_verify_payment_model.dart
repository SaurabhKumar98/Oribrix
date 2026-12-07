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

class RazorpayPaymentFailedResponse {
  final bool success;
  final String message;
  final String failureReason;
  final String reason;

  const RazorpayPaymentFailedResponse({
    required this.success,
    required this.message,
    required this.failureReason,
    this.reason = '',
  });

  String get displayMessage {
    final dataMessage = message.trim();
    if (dataMessage.isNotEmpty) return dataMessage;
    final failed = failureReason.trim();
    if (failed.isNotEmpty) return failed;
    return reason.trim();
  }

  factory RazorpayPaymentFailedResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : const <String, dynamic>{};
    final nestedRaw = data['data'];
    final nested = nestedRaw is Map
        ? Map<String, dynamic>.from(nestedRaw)
        : const <String, dynamic>{};
    final message = (json['message'] ?? data['message'])?.toString().trim() ?? '';
    final failureReason =
        (data['failureReason'] ??
                nested['failureReason'] ??
                json['failureReason'])
            ?.toString()
            .trim() ??
        '';
    final reason =
        (data['reason'] ?? nested['reason'] ?? json['reason'])
            ?.toString()
            .trim() ??
        '';

    return RazorpayPaymentFailedResponse(
      success: json['success'] == true,
      message: message,
      failureReason: failureReason,
      reason: reason,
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
