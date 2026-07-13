import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

abstract class NotificationsRemoteDatasource {
  Future<List<NotificationModel>> getNotifications();
}
