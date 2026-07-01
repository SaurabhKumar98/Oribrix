class LoginResponseModel {
  final String accessToken;

  final String refreshToken;

  final String userId;

  final String fullName;

  const LoginResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.fullName,
  });

  factory LoginResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return LoginResponseModel(
      accessToken:
          json['accessToken']
              ?.toString() ??
          '',
      refreshToken:
          json['refreshToken']
              ?.toString() ??
          '',
      userId:
          json['userId']
              ?.toString() ??
          '',
      fullName:
          json['fullName']
              ?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken':
          accessToken,
      'refreshToken':
          refreshToken,
      'userId':
          userId,
      'fullName':
          fullName,
    };
  }
}