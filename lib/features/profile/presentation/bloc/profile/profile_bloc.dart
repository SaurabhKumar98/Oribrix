import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';

import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc(this.repository) : super(const ProfileState()) {
    on<ProfileInitialLoaded>(_onInitialLoaded);
  }
  Future<void> _onInitialLoaded(
    ProfileInitialLoaded event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final businessMenus = await repository.getBusinessMenus();
    final accountMenus = await repository.getAccountMenus();
    final supportMenus = await repository.getSupportMenus();
    final logoutMenu = await repository.getLogOutMenu();

    try {
      final profile = await repository.getProfile();

      emit(
        state.copyWith(
          isLoading: false,
          profile: profile,
          businessMenus: businessMenus,
          accountMenus: accountMenus,
          supportMenus: supportMenus,
          logoutMenu: logoutMenu,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          businessMenus: businessMenus,
          accountMenus: accountMenus,
          supportMenus: supportMenus,
          logoutMenu: logoutMenu,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
