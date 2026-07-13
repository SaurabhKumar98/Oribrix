class VerifyOtpResponseModel {
  final bool success;
  final String message;

  final String? userId;
  final String? fullName;
  final String? role;

  final String? accessToken;
  final String? refreshToken;

  const VerifyOtpResponseModel({
    required this.success,
    required this.message,
    this.userId,
    this.fullName,
    this.role,
    this.accessToken,
    this.refreshToken,
  });

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponseModel(
      success: json['success'] ?? false,

      message: json['message'] ?? '',

      userId: json['data']?['user']?['id'],

      fullName: json['data']?['user']?['fullName'],

      role: json['data']?['user']?['role'],

      accessToken: json['data']?['accessToken'],

      refreshToken: json['data']?['refreshToken'],
    );
  }
}
