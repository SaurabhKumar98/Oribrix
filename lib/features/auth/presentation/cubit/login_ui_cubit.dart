import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

class LoginUiState {
  const LoginUiState({this.isPhoneSelected = true, this.resendSeconds = 0});

  final bool isPhoneSelected;
  final int resendSeconds;

  bool get canResend => resendSeconds == 0;

  LoginUiState copyWith({bool? isPhoneSelected, int? resendSeconds}) {
    return LoginUiState(
      isPhoneSelected: isPhoneSelected ?? this.isPhoneSelected,
      resendSeconds: resendSeconds ?? this.resendSeconds,
    );
  }
}

class LoginUiCubit extends Cubit<LoginUiState> {
  LoginUiCubit() : super(const LoginUiState());

  Timer? _timer;

  void toggleAuthMode(bool isPhoneSelected) {
    _stopTimer();

    emit(LoginUiState(isPhoneSelected: isPhoneSelected, resendSeconds: 0));
  }

  void startResendTimer() {
    _timer?.cancel();

    emit(state.copyWith(resendSeconds: 30));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendSeconds <= 1) {
        timer.cancel();

        emit(state.copyWith(resendSeconds: 0));

        return;
      }

      emit(state.copyWith(resendSeconds: state.resendSeconds - 1));
    });
  }

  void resetResendTimer() {
    _stopTimer();

    emit(state.copyWith(resendSeconds: 0));
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
