import 'package:equatable/equatable.dart';

abstract class RmcLeadsEvent extends Equatable {
  const RmcLeadsEvent();

  @override
  List<Object?> get props => [];
}

class RmcLeadsStarted extends RmcLeadsEvent {
  const RmcLeadsStarted();
}

class RmcLeadsRefreshed extends RmcLeadsEvent {
  const RmcLeadsRefreshed();
}

class RmcLeadsLoadMore extends RmcLeadsEvent {
  const RmcLeadsLoadMore();
}
