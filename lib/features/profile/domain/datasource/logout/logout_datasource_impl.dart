import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/logout/logout_datasource.dart';

class LogoutDatasourceImpl extends BaseRemoteDatasource
    implements LogoutDatasource {
  final ApiClient apiClient;

  LogoutDatasourceImpl(this.apiClient);

  @override
  Future<GeneralModel> logout({required String refreshToken}) {
    return apiClient.post(
      url: ApiConstants.logout,
      data: {'refreshToken': refreshToken},
      parser: GeneralModel.fromJson,
    );
  }
}
