import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

class ProfileState extends Equatable {
  final bool isLoading;

  final ProfileModel? profile;

  final List<ProfileMenuModel> businessMenus;

  final List<ProfileMenuModel> accountMenus;

  final List<ProfileMenuModel> supportMenus;

  final List<ProfileMenuModel> logoutMenu;

  const ProfileState({
    this.isLoading = false,
    this.profile,
    this.businessMenus = const [],
    this.accountMenus = const [],
    this.supportMenus = const [],
    this.logoutMenu = const [],
  });

  ProfileState copyWith({
    bool? isLoading,
    ProfileModel? profile,
    List<ProfileMenuModel>? businessMenus,
    List<ProfileMenuModel>? accountMenus,
    List<ProfileMenuModel>? supportMenus,
    List<ProfileMenuModel>? logoutMenu,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      businessMenus: businessMenus ?? this.businessMenus,
      accountMenus: accountMenus ?? this.accountMenus,
      supportMenus: supportMenus ?? this.supportMenus,
      logoutMenu: logoutMenu ?? this.logoutMenu,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    profile,
    businessMenus,
    accountMenus,
    supportMenus,
    logoutMenu,
  ];
}
