import 'dart:io';
import 'package:equatable/equatable.dart';
class SignupState extends Equatable {
  const SignupState({
    this.profileImage,
    this.referralCode = '',
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.pincode = '',
    this.acceptTerms = false,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.successMessage,
  });

  final File? profileImage;
  final String referralCode;
  final String fullName;
  final String phone;
  final String email;
  final String pincode;
  final bool acceptTerms;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final String? successMessage;

  bool get isFullNameValid {
    final value = fullName.trim();

    if (value.length < 4) return false;

    return RegExp(r'^[a-zA-Z]+(?:[ ][a-zA-Z]+)*$').hasMatch(value);
  }

  bool get isPhoneValid {
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone.trim());
  }

  bool get isEmailValid {
    return RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?)+$',
    ).hasMatch(email.trim());
  }

  bool get isPincodeValid {
    return RegExp(r'^[0-9]{6}$').hasMatch(pincode.trim());
  }

  bool get canSubmit {
    return isFullNameValid &&
        isPhoneValid &&
        isEmailValid &&
        isPincodeValid &&
        acceptTerms &&
        !isLoading;
  }

  String? get fullNameError {
    if (fullName.trim().isEmpty) return null;

    if (fullName.trim().length < 4) {
      return 'Name must be at least 4 characters';
    }

    if (!RegExp(r'^[a-zA-Z]+(?:[ ][a-zA-Z]+)*$').hasMatch(fullName.trim())) {
      return 'Name can contain only letters and spaces';
    }

    return null;
  }

  String? get phoneError {
    if (phone.trim().isEmpty) return null;

    if (!isPhoneValid) {
      return 'Enter a valid mobile number';
    }

    return null;
  }

  String? get emailError {
    if (email.trim().isEmpty) return null;

    if (!isEmailValid) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? get pincodeError {
    if (pincode.trim().isEmpty) return null;

    if (!isPincodeValid) {
      return 'Enter a valid 6-digit pincode';
    }

    return null;
  }

  SignupState copyWith({
    File? profileImage,
    bool removeProfileImage = false,
    String? referralCode,
    String? fullName,
    String? phone,
    String? email,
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
    pincode,
    acceptTerms,
    isLoading,
    isSuccess,
    errorMessage,
    successMessage,
  ];
}
