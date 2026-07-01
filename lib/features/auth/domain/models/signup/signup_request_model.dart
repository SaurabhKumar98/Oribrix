class SignupRequestModel {
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String pincode;

  const SignupRequestModel({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
    required this.pincode,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'password': password,
      'pincode': pincode,
    };
  }
}
