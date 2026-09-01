import 'package:housizy/features/home/domain/models/notifications/notifications_response_model.dart';

abstract class NotificationsRepository {
  Future<NotificationsResponseModel> getNotifications({required int page});
}
