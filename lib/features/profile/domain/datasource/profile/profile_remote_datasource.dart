import 'dart:io';

import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

abstract class ProfileRemoteDatasource {
  Future<ProfileModel> getProfile();

  Future<List<ProfileMenuModel>> getBusinessMenus();

  Future<List<ProfileMenuModel>> getAccountMenus();

  Future<List<ProfileMenuModel>> getSupportMenus();

  Future<List<ProfileMenuModel>> getLogoutMenu();

  /// Update profile details
  Future<ProfileModel> updateProfileDetails({
    required String name,
    required String email,
  });

  /// Update profile picture
  Future<ProfileModel> updateProfilePicture(File image);
}
