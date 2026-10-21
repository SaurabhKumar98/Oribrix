import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/services/notifications/firebase_messaging_service.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_event.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_state.dart';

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
    if (state.isLoading) return;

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

    try {
     var fcmToken = AppPreferences.getFCMToken();

if (fcmToken == null || fcmToken.isEmpty) {
  fcmToken = await FirebaseMessagingService.instance
      .getToken()
      .timeout(const Duration(seconds: 8), onTimeout: () => null);
}

final result = await authRepository.verifyOtp(
  identifier: event.identifier,
  otp: state.otp,
  fcmToken: fcmToken ?? '',
);
      if (result.success) {
        await AppPreferences.saveSession(
          accessToken: result.accessToken ?? '',
          refreshToken: result.refreshToken ?? '',
          userId: result.userId ?? '',
        );

        if (!event.identifier.contains("@")) {
          await AppPreferences.saveUserMobile(event.identifier);
        }

        emit(
          state.copyWith(
            isLoading: false,
            isVerified: true,
            successMessage: result.message,
            clearError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            isVerified: false,
            clearSuccess: true,
            errorMessage: result.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isVerified: false,
          clearSuccess: true,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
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
        secondsRemaining: 30,
        clearError: true,
        clearSuccess: true,
      ),
    );

    _startTimer();

    try {
      final response = await authRepository.resendOTP(
        identifier: event.identifier,
      );

      if (response.success) {
        emit(
          state.copyWith(
            clearError: true,
            successMessage: response.message,
            clearSuccess: false,
          ),
        );

        Future.delayed(const Duration(seconds: 1), () {
          if (!isClosed) {
            add(const OtpMessagesCleared());
          }
        });
      } else {
        emit(
          state.copyWith(clearSuccess: true, errorMessage: response.message),
        );
      }
    } catch (e) {
      emit(state.copyWith(clearSuccess: true, errorMessage: e.toString()));
    }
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
