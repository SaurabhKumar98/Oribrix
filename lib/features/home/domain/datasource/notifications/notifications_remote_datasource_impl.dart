import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/notifications/notifications_response_model.dart';

class NotificationsRemoteDatasourceImpl
    implements NotificationsRemoteDatasource {
  final ApiClient apiClient;

  NotificationsRemoteDatasourceImpl(this.apiClient);
  @override
  Future<NotificationsResponseModel> getNotifications({
    required int page,
  }) async {
    return apiClient.get(
      url: ApiConstants.notifications,
      queryParameters: {'page': page, 'limit': 10},
      parser: NotificationsResponseModel.fromJson,
    );
  }
}
