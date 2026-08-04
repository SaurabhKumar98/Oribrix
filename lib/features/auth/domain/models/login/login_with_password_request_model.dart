class LoginWithPasswordRequestModel {
  final String identifier;
  final String password;
  final String fcmToken;

  const LoginWithPasswordRequestModel({
    required this.identifier,
    required this.password,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'password': password,
      'fcmToken': fcmToken,
    };
  }
}
