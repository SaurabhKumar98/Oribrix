import 'package:equatable/equatable.dart';

abstract class GstEvent extends Equatable {
  const GstEvent();

  @override
  List<Object?> get props => [];
}

class GstInitialLoaded extends GstEvent {
  const GstInitialLoaded();
}
