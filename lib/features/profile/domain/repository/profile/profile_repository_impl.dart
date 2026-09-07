import 'dart:io';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDatasource datasource;

  ProfileRepositoryImpl(this.datasource);

  @override
  Future<ProfileModel> getProfile() {
    return datasource.getProfile();
  }

  @override
  Future<List<ProfileMenuModel>> getBusinessMenus() {
    return datasource.getBusinessMenus();
  }

  @override
  Future<List<ProfileMenuModel>> getAccountMenus() {
    return datasource.getAccountMenus();
  }

  @override
  Future<List<ProfileMenuModel>> getPolicies() {
    return datasource.getPolicies();
  }

  @override
  Future<List<ProfileMenuModel>> getSupportMenus() {
    return datasource.getSupportMenus();
  }

  @override
  Future<List<ProfileMenuModel>> getLogOutMenu() {
    return datasource.getLogoutMenu();
  }

  @override
  Future<ProfileModel> updateProfileDetails({
    required String name,
    required String email,
  }) {
    return datasource.updateProfileDetails(name: name, email: email);
  }

  @override
  Future<ProfileModel> updateProfilePicture(File image) {
    return datasource.updateProfilePicture(image);
  }
}
