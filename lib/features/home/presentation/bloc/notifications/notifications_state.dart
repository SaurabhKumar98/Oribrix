import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/notifications/notifications_response_model.dart';

class NotificationsState extends Equatable {
  final bool isLoading;
  final List<NotificationItem> notifications;

  final String errorMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const NotificationsState({
    this.isLoading = false,
    this.notifications = const [],
    this.errorMessage = '',
    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  NotificationsState copyWith({
    bool? isLoading,
    List<NotificationItem>? notifications,
    String? errorMessage,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    notifications,
    errorMessage,
    page,
    hasMore,
    isPaginationLoading,
  ];
}
