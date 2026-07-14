import 'dart:io';

import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

abstract class ProfileRepository {
  Future<ProfileModel> getProfile();

  Future<List<ProfileMenuModel>> getBusinessMenus();

  Future<List<ProfileMenuModel>> getAccountMenus();

  Future<List<ProfileMenuModel>> getSupportMenus();

  Future<List<ProfileMenuModel>> getLogOutMenu();

  /// Update Name & Email
  Future<ProfileModel> updateProfileDetails({
    required String name,
    required String email,
  });

  /// Update Profile Picture
  Future<ProfileModel> updateProfilePicture(File image);
}
