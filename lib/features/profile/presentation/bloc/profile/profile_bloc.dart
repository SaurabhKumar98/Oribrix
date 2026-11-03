import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc(this.repository) : super(const ProfileState()) {
    on<ProfileInitialLoaded>(_onInitialLoaded);
    on<UpdateProfileDetails>(_onUpdateProfileDetails);
    on<UpdateProfilePicture>(_onUpdateProfilePicture);
  }

  Future<void> _onInitialLoaded(
    ProfileInitialLoaded event,
    Emitter<ProfileState> emit,
  ) async {
    if (!event.isRefresh || state.profile == null) {
      emit(
        state.copyWith(isLoading: true, clearError: true, updateSuccess: false),
      );
    } else {
      emit(state.copyWith(clearError: true, updateSuccess: false));
    }

    try {
      final businessMenus = await repository.getBusinessMenus();
      final accountMenus = await repository.getAccountMenus();
      final policiesMenus = await repository.getPolicies();
      final supportMenus = await repository.getSupportMenus();
      final logoutMenu = await repository.getLogOutMenu();

      final profile = await repository.getProfile();

      emit(
        state.copyWith(
          isLoading: false,
          profile: profile,
          businessMenus: businessMenus,
          accountMenus: accountMenus,
          supportMenus: supportMenus,
          policiesMenus: policiesMenus,
          logoutMenu: logoutMenu,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdateProfileDetails(
    UpdateProfileDetails event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(isUpdating: true, updateSuccess: false, clearError: true),
    );

    final nameError = AppValidator.fullName(event.name);

    if (nameError != null) {
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: false,
          errorMessage: nameError,
        ),
      );
      return;
    }

    final emailError = AppValidator.email(event.email);

    if (emailError != null) {
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: false,
          errorMessage: emailError,
        ),
      );
      return;
    }

    try {
      final profile = await repository.updateProfileDetails(
        name: event.name,
        email: event.email,
      );

      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: true,
          profile: profile,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateProfilePicture(
    UpdateProfilePicture event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(isUpdating: true, updateSuccess: false, clearError: true),
    );

    try {
      final profile = await repository.updateProfilePicture(event.image);

      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: true,
          profile: profile,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
