import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_event.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository repository;

  NotificationsBloc(this.repository) : super(const NotificationsState()) {
    on<NotificationsLoaded>(_onLoaded);
    on<NotificationsLoadMore>(_onLoadMore);
  }

  Future<void> _onLoaded(
    NotificationsLoaded event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final response = await repository.getNotifications(page: 1);

      emit(
        state.copyWith(
          isLoading: false,
          notifications: response.data.notifications,
          page: 1,
          hasMore: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadMore(
    NotificationsLoadMore event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    emit(state.copyWith(isPaginationLoading: true, errorMessage: null));

    try {
      final response = await repository.getNotifications(page: nextPage);

      emit(
        state.copyWith(
          isPaginationLoading: false,
          notifications: [
            ...state.notifications,
            ...response.data.notifications,
          ],
          page: nextPage,
          hasMore: nextPage < response.data.pagination.totalPages,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isPaginationLoading: false, errorMessage: e.toString()),
      );
    }
  }
}
