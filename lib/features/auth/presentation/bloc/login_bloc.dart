import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repository/auth_repository.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc
    extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc(
    this.authRepository,
  ) : super(
          const LoginState(),
        ) {
    on<LoginPhoneChanged>(
      _onPhoneChanged,
    );

    on<LoginPasswordChanged>(
      _onPasswordChanged,
    );

    on<LoginSubmitted>(
      _onLoginSubmitted,
    );

    on<LoginMessagesCleared>(
      _onMessagesCleared,
    );
  }

  void _onPhoneChanged(
    LoginPhoneChanged event,
    Emitter<LoginState> emit,
  ) {
    final phone =
        event.phone.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    emit(
      state.copyWith(
        phone: phone,
        isValidPhone:
            phone.length >= 10,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        password: event.password,
        isValidPassword:
            event.password.length >= 6,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.isLoading) {
      return;
    }

    if (!state.isValidPhone) {
      emit(
        state.copyWith(
          errorMessage:
              'Please enter a valid phone number.',
        ),
      );
      return;
    }

    if (!state.isValidPassword) {
      emit(
        state.copyWith(
          errorMessage:
              'Please enter a valid password.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result =
        await authRepository.login(
      phone: state.phone,
      password: state.password,
    );

    if (result.isSuccess &&
        result.data != null) {
      emit(
        state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          successMessage:
              'Login successful.',
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage:
              result.error ??
              'Login failed.',
        ),
      );
    }
  }

  void _onMessagesCleared(
    LoginMessagesCleared event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        clearError: true,
        clearSuccess: true,
      ),
    );
  }
}