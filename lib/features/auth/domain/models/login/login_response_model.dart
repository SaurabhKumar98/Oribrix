class LoginResponseModel {
  final bool success;
  final String message;
  final LoginData? data;

  const LoginResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }

  String? get accessToken => data?.accessToken;

  String? get refreshToken => data?.refreshToken;

  String? get userId => data?.user?.id;

  String? get fullName => data?.user?.fullName;

  String? get role => data?.user?.role;
}

class LoginData {
  final String message;
  final LoginUser? user;
  final String? accessToken;
  final String? refreshToken;

  const LoginData({
    required this.message,
    this.user,
    this.accessToken,
    this.refreshToken,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      message: json['message']?.toString() ?? '',
      user: json['user'] != null ? LoginUser.fromJson(json['user']) : null,
      accessToken: json['accessToken']?.toString(),
      refreshToken: json['refreshToken']?.toString(),
    );
  }
}

class LoginUser {
  final String id;
  final String fullName;
  final String role;

  const LoginUser({
    required this.id,
    required this.fullName,
    required this.role,
  });

  factory LoginUser.fromJson(Map<String, dynamic> json) {
    return LoginUser(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}
