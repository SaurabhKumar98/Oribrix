import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

class NotificationsState {
  final bool isLoading;
  final List<NotificationModel> notifications;

  const NotificationsState({
    this.isLoading = false,
    this.notifications = const [],
  });

  NotificationsState copyWith({
    bool? isLoading,
    List<NotificationModel>? notifications,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
    );
  }
}
