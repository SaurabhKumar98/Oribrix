class VerifyOtpResponseModel {
  final bool success;
  final String message;
  final String? accessToken;
  final String? refreshToken;
  final String? userId;

  const VerifyOtpResponseModel({
    required this.success,
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.userId,
  });

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      accessToken: json['data']?['access_token'],
      refreshToken: json['data']?['refresh_token'],
      userId: json['data']?['user_id']?.toString(),
    );
  }
}
