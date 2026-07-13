import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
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

    emit(state.copyWith(otp: otp, clearError: true));
  }

  Future<void> _onOtpSubmitted(
    OtpSubmitted event,
    Emitter<OtpState> emit,
  ) async {
    if (state.isLoading) {
      return;
    }

    if (state.otp.length != 6) {
      emit(
        state.copyWith(
          errorMessage: 'Please enter valid OTP',
          clearSuccess: true,
          isVerified: false,
        ),
      );

      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        clearSuccess: true,
        isVerified: false,
      ),
    );

    final result = await authRepository.verifyOtp(
      identifier: event.identifier,
      otp: state.otp,
    );

    if (result.isSuccess && result.data != null) {
      final response = result.data ?? null;

      await AppPreferences.saveSession(
        accessToken: response?.accessToken ?? '',
        refreshToken: response?.refreshToken ?? '',
        userId: response?.userId ?? '',
      );

      emit(
        state.copyWith(
          isLoading: false,
          isVerified: true,
          successMessage: response?.message,
          clearError: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoading: false,
          isVerified: false,
          clearSuccess: true,
          errorMessage: result.error ?? 'OTP verification failed',
        ),
      );
    }
  }

  void _onTimerTicked(OtpTimerTicked event, Emitter<OtpState> emit) {
    if (state.secondsRemaining <= 0) {
      _timer?.cancel();

      emit(state.copyWith(secondsRemaining: 0));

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
        clearError: true,
        clearSuccess: true,
      ),
    );

    _startTimer();

    emit(state.copyWith(successMessage: 'OTP sent again successfully.'));
  }

  void _onMessagesCleared(OtpMessagesCleared event, Emitter<OtpState> emit) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const OtpTimerTicked());
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();

    return super.close();
  }
}
