import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';

class DeliveredOrderBloc
    extends Bloc<DeliveredOrderEvent, DeliveredOrderState> {
  final DeliveredOrderRepository repository;

  DeliveredOrderBloc(this.repository) : super(const DeliveredOrderState()) {
    on<DeliveredOrderLoaded>(_onLoaded);
    on<RatingChanged>(_onRatingChanged);
  }

  Future<void> _onLoaded(
    DeliveredOrderLoaded event,
    Emitter<DeliveredOrderState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    final order = await repository.getDeliveredOrder();

    emit(state.copyWith(loading: false, order: order));
  }

  void _onRatingChanged(
    RatingChanged event,
    Emitter<DeliveredOrderState> emit,
  ) {
    emit(state.copyWith(rating: event.rating));
  }
}
