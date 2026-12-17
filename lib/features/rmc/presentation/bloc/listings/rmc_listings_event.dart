import 'package:equatable/equatable.dart';

abstract class RmcListingsEvent extends Equatable {
  const RmcListingsEvent();

  @override
  List<Object?> get props => [];
}

class RmcListingsStarted extends RmcListingsEvent {
  const RmcListingsStarted();
}

class RmcListingsRefreshed extends RmcListingsEvent {
  const RmcListingsRefreshed();
}

class RmcListingsLoadMore extends RmcListingsEvent {
  const RmcListingsLoadMore();
}

class RmcCategorySelected extends RmcListingsEvent {
  final String? category;

  const RmcCategorySelected(this.category);

  @override
  List<Object?> get props => [category];
}
