import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/track/order_tracking_response_model.dart';

class TrackingState extends Equatable {
  final bool loading;
  final OrderTrackingModel? tracking;

  final bool isCancelling;
  final String? successMessage;
  final String? errorMessage;

  const TrackingState({
    this.loading = false,
    this.tracking,
    this.isCancelling = false,
    this.successMessage,
    this.errorMessage,
  });

  TrackingState copyWith({
    bool? loading,
    OrderTrackingModel? tracking,
    String? successMessage,
    bool? isCancelling,
    String? errorMessage,
  }) {
    return TrackingState(
      loading: loading ?? this.loading,
      tracking: tracking ?? this.tracking,
      successMessage: successMessage ?? this.successMessage,
      isCancelling: isCancelling ?? this.isCancelling,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        loading,
        tracking,
        successMessage,
        isCancelling,
        errorMessage,
      ];
}