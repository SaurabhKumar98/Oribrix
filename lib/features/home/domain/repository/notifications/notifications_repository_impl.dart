import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/notifications/notifications_response_model.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDatasource datasource;

  NotificationsRepositoryImpl(this.datasource);

  @override
  Future<NotificationsResponseModel> getNotifications({required int page}) {
    return datasource.getNotifications(page: page);
  }
}
