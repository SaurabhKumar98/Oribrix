import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final TrackingRepository repository;

  TrackingBloc(this.repository) : super(const TrackingState()) {
    on<TrackingLoaded>(_onLoaded);
  }

  Future<void> _onLoaded(
    TrackingLoaded event,
    Emitter<TrackingState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    final tracking = await repository.getTrackingDetails();

    emit(state.copyWith(loading: false, tracking: tracking));
  }
}
