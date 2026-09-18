import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

class SignupFullNameChanged extends SignupEvent {
  const SignupFullNameChanged(this.fullName);

  final String fullName;

  @override
  List<Object?> get props => [fullName];
}

class SignupPhoneChanged extends SignupEvent {
  const SignupPhoneChanged(this.phone);

  final String phone;

  @override
  List<Object?> get props => [phone];
}

class SignupEmailChanged extends SignupEvent {
  const SignupEmailChanged(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

class SignupPincodeChanged extends SignupEvent {
  const SignupPincodeChanged(this.pincode);

  final String pincode;

  @override
  List<Object?> get props => [pincode];
}

class SignupTermsToggled extends SignupEvent {
  const SignupTermsToggled();
}

class SignupProfileImageChanged extends SignupEvent {
  const SignupProfileImageChanged(this.image);

  final File image;

  @override
  List<Object?> get props => [image];
}

class SignupReferralCodeChanged extends SignupEvent {
  const SignupReferralCodeChanged(this.referralCode);

  final String referralCode;

  @override
  List<Object?> get props => [referralCode];
}

class SignupSubmitted extends SignupEvent {
  const SignupSubmitted();
}

class SignupMessagesCleared extends SignupEvent {
  const SignupMessagesCleared();
}
