import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';

import 'otp_event.dart';
import 'otp_state.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  final AuthRepository authRepository;

  Timer? _timer;

  OtpBloc(this.authRepository) : super(const OtpState()) {
    on<OtpChanged>(_onOtpChanged);

    on<OtpSubmitted>(_onOtpSubmitted);

    on<OtpTimerTicked>(_onTimerTicked);

    on<OtpResendRequested>(_onResendRequested);

    on<OtpMessagesCleared>(_onMessagesCleared);

    _startTimer();
  }

  void _onOtpChanged(OtpChanged event, Emitter<OtpState> emit) {
    final otp = event.otp.replaceAll(RegExp(r'[^0-9]'), '');

    emit(state.copyWith(otp: otp, clearError: true, clearSuccess: true));
  }

  Future<void> _onOtpSubmitted(
    OtpSubmitted event,
    Emitter<OtpState> emit,
  ) async {
    if (state.isLoading) {
      return;
    }

    // if (!state.isValidOtp) {
    //   emit(state.copyWith(errorMessage: 'Please enter valid OTP.'));
    //   return;
    // }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    // final result = await authRepository.verifyOtp(
    //   phone: event.phone,
    //   otp: state.otp,
    // );

    // if (result.isSuccess && result.data != null) {
    emit(
      state.copyWith(
        isLoading: false,
        isVerified: true,
        successMessage: "result.data!.message",
      ),
    );
    // } else {
    //   emit(
    //     state.copyWith(
    //       isLoading: false,
    //       errorMessage: result.error ?? 'OTP verification failed.',
    //     ),
    //   );
    // }
  }

  void _onTimerTicked(OtpTimerTicked event, Emitter<OtpState> emit) {
    if (state.secondsRemaining <= 0) {
      _timer?.cancel();
      return;
    }

    emit(state.copyWith(secondsRemaining: state.secondsRemaining - 1));
  }

  Future<void> _onResendRequested(
    OtpResendRequested event,
    Emitter<OtpState> emit,
  ) async {
    emit(
      state.copyWith(
        secondsRemaining: 24,
        successMessage: 'OTP sent again successfully.',
        clearError: true,
      ),
    );

    _startTimer();
  }

  void _onMessagesCleared(OtpMessagesCleared event, Emitter<OtpState> emit) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(OtpTimerTicked());
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();

    return super.close();
  }
}
