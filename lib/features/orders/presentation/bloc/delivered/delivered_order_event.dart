import 'package:equatable/equatable.dart';

abstract class DeliveredOrderEvent extends Equatable {
  const DeliveredOrderEvent();

  @override
  List<Object?> get props => [];
}

class DeliveredOrderLoaded extends DeliveredOrderEvent {
  final String orderId;

  const DeliveredOrderLoaded(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class DeliveredRatingChanged extends DeliveredOrderEvent {
  final String vendorProductId;
  final int rating;

  const DeliveredRatingChanged({
    required this.vendorProductId,
    required this.rating,
  });

  @override
  List<Object?> get props => [vendorProductId, rating];
}

class DeliveredCommentChanged extends DeliveredOrderEvent {
  final String vendorProductId;
  final String comment;

  const DeliveredCommentChanged({
    required this.vendorProductId,
    required this.comment,
  });

  @override
  List<Object?> get props => [vendorProductId, comment];
}

class SubmitProductRatings extends DeliveredOrderEvent {
  final orderId;
  const SubmitProductRatings(this.orderId);
}
