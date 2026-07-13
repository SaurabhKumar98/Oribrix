import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_state.dart';

class ReorderHistoryBloc
    extends Bloc<ReorderHistoryEvent, ReorderHistoryState> {
  final ReorderHistoryRepository repository;
  ReorderHistoryBloc(this.repository) : super(const ReorderHistoryState()) {
    on<LoadReorderHistory>(_onLoadHistory);
  }
  Future<void> _onLoadHistory(
    LoadReorderHistory event,
    Emitter<ReorderHistoryState> emit,
  ) async {
    final orders = await repository.getReorderHistory();
    emit(state.copyWith(orders: orders));
  }
}
