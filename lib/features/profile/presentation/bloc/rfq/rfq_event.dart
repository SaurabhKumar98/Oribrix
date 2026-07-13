import 'package:equatable/equatable.dart';

abstract class RfqEvent extends Equatable {
  const RfqEvent();

  @override
  List<Object?> get props => [];
}

class ItemChanged extends RfqEvent {
  final String value;

  const ItemChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class QuantityChanged extends RfqEvent {
  final String value;

  const QuantityChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class NeedByChanged extends RfqEvent {
  final String value;

  const NeedByChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class DeliverToChanged extends RfqEvent {
  final String value;

  const DeliverToChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SubmitRfqPressed extends RfqEvent {
  const SubmitRfqPressed();
}
