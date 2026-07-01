import 'package:equatable/equatable.dart';

abstract class ReferEarnEvent extends Equatable {
  const ReferEarnEvent();

  @override
  List<Object?> get props => [];
}

class ReferEarnInitialLoaded extends ReferEarnEvent {
  const ReferEarnInitialLoaded();
}

class CopyCodePressed extends ReferEarnEvent {
  const CopyCodePressed();
}
