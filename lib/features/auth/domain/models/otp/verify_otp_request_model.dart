class VerifyOtpRequestModel {
  final String identifier;
  final String otp;

  const VerifyOtpRequestModel({required this.identifier, required this.otp});

  Map<String, dynamic> toJson() {
    return {"identifier": identifier, "otp": otp};
  }
}
