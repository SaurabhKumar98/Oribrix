import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/team_approvals/team_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_event.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_state.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  final TeamRepository repository;

  TeamBloc(this.repository) : super(const TeamState()) {
    on<TeamInitialLoaded>(_onInitialLoaded);
    on<ApprovalApproved>(_onApprovalApproved);
    on<ApprovalDeclined>(_onApprovalDeclined);
  }

  Future<void> _onInitialLoaded(
    TeamInitialLoaded event,
    Emitter<TeamState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final members = await repository.getMembers();
    final approvals = await repository.getApprovals();

    emit(
      state.copyWith(isLoading: false, members: members, approvals: approvals),
    );
  }

  void _onApprovalApproved(ApprovalApproved event, Emitter<TeamState> emit) {
    final updatedApprovals = state.approvals
        .where((e) => e.id != event.id)
        .toList();

    emit(state.copyWith(approvals: updatedApprovals));
  }

  void _onApprovalDeclined(ApprovalDeclined event, Emitter<TeamState> emit) {
    final updatedApprovals = state.approvals
        .where((e) => e.id != event.id)
        .toList();

    emit(state.copyWith(approvals: updatedApprovals));
  }
}
