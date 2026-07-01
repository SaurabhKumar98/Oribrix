class SignupResponseModel {
  final bool success;
  final String message;
  final String? userId;
  final String? accessToken;
  final String? refreshToken;

  const SignupResponseModel({
    required this.success,
    required this.message,
    this.userId,
    this.accessToken,
    this.refreshToken,
  });

  factory SignupResponseModel.fromJson(Map<String, dynamic> json) {
    return SignupResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      userId: json['data']?['user_id'],
      accessToken: json['data']?['access_token'],
      refreshToken: json['data']?['refresh_token'],
    );
  }
}
