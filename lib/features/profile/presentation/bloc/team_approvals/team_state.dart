import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/approval_model.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/member_model.dart';

class TeamState extends Equatable {
  final bool isLoading;
  final List<MemberModel> members;
  final List<ApprovalModel> approvals;

  const TeamState({
    this.isLoading = false,
    this.members = const [],
    this.approvals = const [],
  });

  TeamState copyWith({
    bool? isLoading,
    List<MemberModel>? members,
    List<ApprovalModel>? approvals,
  }) {
    return TeamState(
      isLoading: isLoading ?? this.isLoading,
      members: members ?? this.members,
      approvals: approvals ?? this.approvals,
    );
  }

  @override
  List<Object?> get props => [isLoading, members, approvals];
}
