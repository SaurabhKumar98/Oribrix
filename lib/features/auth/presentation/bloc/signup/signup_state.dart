import 'dart:io';

import 'package:equatable/equatable.dart';

class SignupState extends Equatable {
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String pincode;
  final File? profileImage;
  final String referralCode;

  final bool acceptTerms;

  final bool isLoading;
  final bool isSuccess;

  final String? errorMessage;
  final String? successMessage;

  const SignupState({
    this.profileImage,
    this.referralCode = '',
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.password = '',
    this.pincode = '',
    this.acceptTerms = false,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get isValidFullName => fullName.trim().length >= 3;

  bool get isValidPhone => phone.length >= 10;

  bool get isValidEmail =>
      RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  bool get isValidPassword => password.length >= 6;

  bool get isValidPincode => pincode.length == 6;

  bool get canSubmit =>
      profileImage != null &&
      isValidFullName &&
      isValidPhone &&
      isValidEmail &&
      isValidPassword &&
      isValidPincode &&
      acceptTerms;

  SignupState copyWith({
    File? profileImage,
    bool removeProfileImage = false,
    String? referralCode,
    String? fullName,
    String? phone,
    String? email,
    String? password,
    String? pincode,
    bool? acceptTerms,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SignupState(
      profileImage: removeProfileImage
          ? null
          : profileImage ?? this.profileImage,
      referralCode: referralCode ?? this.referralCode,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      pincode: pincode ?? this.pincode,
      acceptTerms: acceptTerms ?? this.acceptTerms,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    profileImage,
    referralCode,
    fullName,
    phone,
    email,
    password,
    pincode,
    acceptTerms,
    isLoading,
    isSuccess,
    errorMessage,
    successMessage,
  ];
}
