import 'package:equatable/equatable.dart';

abstract class TeamEvent extends Equatable {
  const TeamEvent();

  @override
  List<Object?> get props => [];
}

class TeamInitialLoaded extends TeamEvent {
  const TeamInitialLoaded();
}

class ApprovalApproved extends TeamEvent {
  final String id;

  const ApprovalApproved(this.id);

  @override
  List<Object?> get props => [id];
}

class ApprovalDeclined extends TeamEvent {
  final String id;

  const ApprovalDeclined(this.id);

  @override
  List<Object?> get props => [id];
}
