import 'dart:io';

class SignupRequestModel {
  File? profileImage;
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String pincode;
  final String? referralCode;

  SignupRequestModel({
    this.profileImage,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
    required this.pincode,
    this.referralCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'mobile': phone,
      'email': email,
      'password': password,
      'pincode': pincode,
      if (referralCode != null && referralCode!.trim().isNotEmpty)
        'referralCode': referralCode,
    };
  }
}
