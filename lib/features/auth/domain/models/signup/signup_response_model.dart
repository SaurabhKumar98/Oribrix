class SignupResponseModel {
  final bool success;
  final String message;
  final String? userId;

  const SignupResponseModel({
    required this.success,
    required this.message,
    this.userId,
  });

  factory SignupResponseModel.fromJson(Map<String, dynamic> json) {
    return SignupResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      userId: json['data']?['userId'],
    );
  }
}
