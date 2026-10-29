import 'package:equatable/equatable.dart';

abstract class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

class TrackingLoaded extends TrackingEvent {
  final String orderId;
  const TrackingLoaded(this.orderId);
}

class CancelOrder extends TrackingEvent {
  final String orderId;
  final String reason;
  final String shipmentId;

  const CancelOrder({
    required this.orderId,
    required this.reason,
    required this.shipmentId,
  });

  @override
  List<Object?> get props => [orderId, reason, shipmentId];
}