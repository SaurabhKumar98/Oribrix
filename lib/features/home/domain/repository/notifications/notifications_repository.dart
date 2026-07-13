import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

abstract class NotificationsRepository {
  Future<List<NotificationModel>> getNotifications();
}
