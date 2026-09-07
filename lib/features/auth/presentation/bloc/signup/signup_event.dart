import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

class SignupFullNameChanged extends SignupEvent {
  final String fullName;

  const SignupFullNameChanged(this.fullName);

  @override
  List<Object?> get props => [fullName];
}

class SignupPhoneChanged extends SignupEvent {
  final String phone;

  const SignupPhoneChanged(this.phone);

  @override
  List<Object?> get props => [phone];
}

class SignupEmailChanged extends SignupEvent {
  final String email;

  const SignupEmailChanged(this.email);

  @override
  List<Object?> get props => [email];
}

class SignupPasswordChanged extends SignupEvent {
  final String password;

  const SignupPasswordChanged(this.password);

  @override
  List<Object?> get props => [password];
}

class SignupPincodeChanged extends SignupEvent {
  final String pincode;

  const SignupPincodeChanged(this.pincode);

  @override
  List<Object?> get props => [pincode];
}

class SignupTermsToggled extends SignupEvent {
  const SignupTermsToggled();
}

class SignupProfileImageChanged extends SignupEvent {
  final File image;

  const SignupProfileImageChanged(this.image);

  @override
  List<Object?> get props => [image];
}

class SignupReferralCodeChanged extends SignupEvent {
  final String referralCode;

  const SignupReferralCodeChanged(this.referralCode);

  @override
  List<Object?> get props => [referralCode];
}

class SignupSubmitted extends SignupEvent {
  const SignupSubmitted();
}

class SignupMessagesCleared extends SignupEvent {
  const SignupMessagesCleared();
}
