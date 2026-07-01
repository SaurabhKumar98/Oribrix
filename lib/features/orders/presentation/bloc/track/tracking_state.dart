import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/track/tracking_model.dart';

class TrackingState extends Equatable {
  final bool loading;
  final TrackingModel? tracking;

  const TrackingState({this.loading = false, this.tracking});

  TrackingState copyWith({bool? loading, TrackingModel? tracking}) {
    return TrackingState(
      loading: loading ?? this.loading,
      tracking: tracking ?? this.tracking,
    );
  }

  @override
  List<Object?> get props => [loading, tracking];
}
