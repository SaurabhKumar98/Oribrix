import 'package:equatable/equatable.dart';

abstract class DeliveredOrderEvent extends Equatable {
  const DeliveredOrderEvent();

  @override
  List<Object?> get props => [];
}

class DeliveredOrderLoaded extends DeliveredOrderEvent {
  const DeliveredOrderLoaded();
}

class RatingChanged extends DeliveredOrderEvent {
  final int rating;

  const RatingChanged(this.rating);

  @override
  List<Object?> get props => [rating];
}
