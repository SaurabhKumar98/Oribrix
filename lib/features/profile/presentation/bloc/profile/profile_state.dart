import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

class ProfileState extends Equatable {
  final bool isLoading;

  final bool isUpdating;

  final bool updateSuccess;

  final ProfileModel? profile;

  final List<ProfileMenuModel> businessMenus;

  final List<ProfileMenuModel> accountMenus;

  final List<ProfileMenuModel> supportMenus;

  final List<ProfileMenuModel> policiesMenus;

  final List<ProfileMenuModel> logoutMenu;

  final String? errorMessage;

  const ProfileState({
    this.isLoading = false,
    this.isUpdating = false,
    this.updateSuccess = false,
    this.profile,
    this.businessMenus = const [],
    this.accountMenus = const [],
    this.supportMenus = const [],
    this.policiesMenus = const [],
    this.logoutMenu = const [],
    this.errorMessage,
  });

  ProfileState copyWith({
    bool? isLoading,
    bool? isUpdating,
    bool? updateSuccess,
    ProfileModel? profile,
    List<ProfileMenuModel>? businessMenus,
    List<ProfileMenuModel>? accountMenus,
    List<ProfileMenuModel>? policiesMenus,
    List<ProfileMenuModel>? supportMenus,
    List<ProfileMenuModel>? logoutMenu,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      updateSuccess: updateSuccess ?? this.updateSuccess,
      profile: profile ?? this.profile,
      businessMenus: businessMenus ?? this.businessMenus,
      accountMenus: accountMenus ?? this.accountMenus,
      supportMenus: supportMenus ?? this.supportMenus,
      policiesMenus: policiesMenus ?? this.policiesMenus,
      logoutMenu: logoutMenu ?? this.logoutMenu,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isUpdating,
    updateSuccess,
    profile,
    businessMenus,
    accountMenus,
    supportMenus,
    policiesMenus,
    logoutMenu,
    errorMessage,
  ];
}
