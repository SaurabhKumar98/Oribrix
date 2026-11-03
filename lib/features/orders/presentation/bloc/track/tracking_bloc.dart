import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final TrackingRepository repository;

  TrackingBloc(this.repository) : super(const TrackingState()) {
    on<TrackingLoaded>(_onLoaded);
    on<CancelOrder>(_onCancelOrder);
  }

  Future<void> _onLoaded(
    TrackingLoaded event,
    Emitter<TrackingState> emit,
  ) async {
    debugPrint(
      '🗺️ [BLOC] TrackingLoaded orderId=${event.orderId} '
      'isRefresh=${event.isRefresh}',
    );

    // Pull-to-refresh keeps current UI; first load shows skeleton.
    if (!event.isRefresh) {
      emit(state.copyWith(loading: true, errorMessage: ''));
    } else {
      emit(state.copyWith(errorMessage: ''));
    }

    try {
      final response = await repository.getOrderTrackingDetails(
        orderId: event.orderId,
      );

      if (response.success) {
        debugPrint(
          '🗺️ [BLOC] tracking refresh ok, '
          'destination=${response.data?.destination?.displayAddress}',
        );
        emit(state.copyWith(loading: false, tracking: response.data));
      } else {
        emit(state.copyWith(loading: false, errorMessage: response.message));
      }
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<TrackingState> emit,
  ) async {
    emit(
      state.copyWith(isCancelling: true, errorMessage: '', successMessage: ''),
    );

    try {
      final response = await repository.cancelOrder(
        orderId: event.orderId,
        reason: event.reason,
        shipmentId: event.shipmentId,
      );

      if (response.success) {
        emit(
          state.copyWith(
            isCancelling: false,
            successMessage: response.message,
            errorMessage: '',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isCancelling: false,
            errorMessage: response.message,
            successMessage: '',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isCancelling: false,
          errorMessage: e.toString(),
          successMessage: '',
        ),
      );
    }
  }
}
