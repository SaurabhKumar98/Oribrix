import 'package:housizy/core/services/notifications/notification_models.dart';
import 'package:housizy/core/services/notifications/notification_navigation.dart';

class NotificationHandler {
  NotificationHandler._();

  static Future<void> handle(NotificationPayload payload) async {
    switch (payload.type?.toUpperCase()) {
      case "HOME":
        NotificationNavigation.openHome();

        break;

      case "PRODUCT":
        NotificationNavigation.openProduct(payload.id);

        break;

      case "CATEGORY":
        NotificationNavigation.openCategory(payload.id);

        break;

      case "OFFER":
        NotificationNavigation.openOffers();

        break;

      default:
        NotificationNavigation.openHome();
    }
  }
}
