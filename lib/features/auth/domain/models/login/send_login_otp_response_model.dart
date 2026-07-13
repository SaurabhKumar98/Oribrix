class SendLoginOtpResponseModel {
  final bool success;
  final String message;

  const SendLoginOtpResponseModel({
    required this.success,
    required this.message,
  });

  factory SendLoginOtpResponseModel.fromJson(Map<String, dynamic> json) {
    return SendLoginOtpResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
