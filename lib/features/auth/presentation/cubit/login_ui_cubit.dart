import 'package:flutter_bloc/flutter_bloc.dart';

class LoginUiState {
  final bool isPhoneSelected;

  final bool isOtpMode;

  final bool obscurePassword;

  const LoginUiState({
    this.isPhoneSelected = true,
    this.isOtpMode = false,
    this.obscurePassword = true,
  });

  LoginUiState copyWith({
    bool? isPhoneSelected,
    bool? isOtpMode,
    bool? obscurePassword,
  }) {
    return LoginUiState(
      isPhoneSelected: isPhoneSelected ?? this.isPhoneSelected,

      isOtpMode: isOtpMode ?? this.isOtpMode,

      obscurePassword: obscurePassword ?? this.obscurePassword,
    );
  }
}

class LoginUiCubit extends Cubit<LoginUiState> {
  LoginUiCubit() : super(const LoginUiState());

  void toggleAuthMode(bool value) {
    emit(state.copyWith(isPhoneSelected: value));
  }

  void toggleOtpMode() {
    emit(state.copyWith(isOtpMode: !state.isOtpMode));
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }
}
