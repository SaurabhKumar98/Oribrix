class LoginWithOtpRequestModel {
  final String identifier;
  final String otp;

  const LoginWithOtpRequestModel({required this.identifier, required this.otp});

  Map<String, dynamic> toJson() {
    return {'identifier': identifier, 'otp': otp};
  }
}
