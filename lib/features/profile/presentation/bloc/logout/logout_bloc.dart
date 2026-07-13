import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_event.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_state.dart';

class LogoutBloc extends Bloc<LogoutEvent, LogoutState> {
  LogoutBloc() : super(const LogoutState()) {
    on<LogoutPressed>(_onLogoutPressed);
  }

  Future<void> _onLogoutPressed(
    LogoutPressed event,
    Emitter<LogoutState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    AppPreferences.clearSession();

    await Future.delayed(const Duration(milliseconds: 500));

    emit(state.copyWith(loading: false, success: true));
  }
}
