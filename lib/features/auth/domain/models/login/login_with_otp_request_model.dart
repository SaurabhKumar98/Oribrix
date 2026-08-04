class LoginWithOtpRequestModel {
  final String identifier;
  final String otp;
  final String fcmToken;

  const LoginWithOtpRequestModel({
    required this.identifier,
    required this.otp,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {'identifier': identifier, 'otp': otp, 'fcmToken': fcmToken};
  }
}
