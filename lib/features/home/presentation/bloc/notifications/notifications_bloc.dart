import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_event.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository repository;

  NotificationsBloc(this.repository) : super(const NotificationsState()) {
    on<NotificationsLoaded>(_onLoaded);
  }

  Future<void> _onLoaded(
    NotificationsLoaded event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final data = await repository.getNotifications();

    emit(state.copyWith(isLoading: false, notifications: data));
  }
}
