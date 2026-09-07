class ForgotPasswordOTPResponseModel {
  final bool success;
  final String message;
  final ForgotPasswordOTPDataModel? data;

  ForgotPasswordOTPResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ForgotPasswordOTPResponseModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordOTPResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? ForgotPasswordOTPDataModel.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class ForgotPasswordOTPDataModel {
  final String message;
  final String resetToken;

  ForgotPasswordOTPDataModel({required this.message, required this.resetToken});

  factory ForgotPasswordOTPDataModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordOTPDataModel(
      message: json['message'] ?? '',
      resetToken: json['resetToken'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'message': message, 'resetToken': resetToken};
  }
}
