import 'package:equatable/equatable.dart';

abstract class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => [];
}

class OtpChanged extends OtpEvent {
  final String otp;

  const OtpChanged(this.otp);

  @override
  List<Object?> get props => [otp];
}

class OtpSubmitted extends OtpEvent {
  final String phone;

  const OtpSubmitted({required this.phone});

  @override
  List<Object?> get props => [phone];
}

class OtpTimerTicked extends OtpEvent {
  const OtpTimerTicked();
}

class OtpResendRequested extends OtpEvent {
  final String phone;

  const OtpResendRequested({required this.phone});

  @override
  List<Object?> get props => [phone];
}

class OtpMessagesCleared extends OtpEvent {
  const OtpMessagesCleared();
}
