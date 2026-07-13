class SendLoginOtpRequestModel {
  final String identifier;

  const SendLoginOtpRequestModel({required this.identifier});

  Map<String, dynamic> toJson() {
    return {'identifier': identifier};
  }
}
