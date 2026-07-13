import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDatasource datasource;

  NotificationsRepositoryImpl(this.datasource);

  @override
  Future<List<NotificationModel>> getNotifications() {
    return datasource.getNotifications();
  }
}
