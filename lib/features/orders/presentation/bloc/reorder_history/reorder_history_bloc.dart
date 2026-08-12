import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_state.dart';

class ReorderHistoryBloc
    extends Bloc<ReorderHistoryEvent, ReorderHistoryState> {
  final ReorderHistoryRepository repository;

  ReorderHistoryBloc(this.repository) : super(const ReorderHistoryState()) {
    on<LoadReorderHistory>(_onLoadHistory);
    on<ReOrder>(_onReOrder);
  }

  Future<void> _onLoadHistory(
    LoadReorderHistory event,
    Emitter<ReorderHistoryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));

    try {
      final response = await repository.getReorderHistory(status: 'Delivered');

      emit(
        state.copyWith(
          orders: response.data.orders,
          isLoading: false,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onReOrder(
    ReOrder event,
    Emitter<ReorderHistoryState> emit,
  ) async {
    emit(state.copyWith(isReordering: true, errorMessage: ''));

    try {
      final response = await repository.reOrder(orderId: event.orderId);

      emit(
        state.copyWith(
          isReordering: false,
          isReorderSuccess: response.success,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isReordering: false, errorMessage: e.toString()));
    }
  }
}
