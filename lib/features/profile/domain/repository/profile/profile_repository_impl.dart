import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';
import 'profile_repository.dart';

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
  Future<List<ProfileMenuModel>> getSupportMenus() {
    return datasource.getSupportMenus();
  }

  @override
  Future<List<ProfileMenuModel>> getLogOutMenu() {
    return datasource.getLogoutMenu();
  }
}
