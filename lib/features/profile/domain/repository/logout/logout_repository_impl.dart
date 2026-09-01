import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/datasource/logout/logout_datasource.dart';
import 'package:housizy/features/profile/domain/repository/logout/logout_repository.dart';

class LogoutRepositoryImpl implements LogoutRepository {
  final LogoutDatasource datasource;

  LogoutRepositoryImpl(this.datasource);

  @override
  Future<GeneralModel> logout({required String refreshToken}) {
    return datasource.logout(refreshToken: refreshToken);
  }
}
