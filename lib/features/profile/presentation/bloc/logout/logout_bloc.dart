import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/shared/cubits/session/session_service.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/profile/domain/repository/logout/logout_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_event.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_state.dart';

class LogoutBloc extends Bloc<LogoutEvent, LogoutState> {
  final LogoutRepository repository;

  LogoutBloc(this.repository) : super(const LogoutState()) {
    on<LogoutPressed>(_onLogoutPressed);
  }

  Future<void> _onLogoutPressed(
    LogoutPressed event,
    Emitter<LogoutState> emit,
  ) async {
    emit(state.copyWith(loading: true, error: null, success: null));

    try {
      final refreshToken = await AppPreferences.getRefreshToken();

      final response = await repository.logout(
        refreshToken: refreshToken ?? '',
      );

      if (response.success) {
  await sl<SessionService>().clearUserSession();
  emit(state.copyWith(loading: false, success: response.message));
} else {
        emit(state.copyWith(loading: false, error: response.message));
      }
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}
