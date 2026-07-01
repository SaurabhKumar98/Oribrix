import 'package:housizy/features/profile/domain/datasource/team_approvals/team_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/approval_model.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/member_model.dart';
import 'package:housizy/features/profile/domain/repository/team_approvals/team_repository.dart';

class TeamRepositoryImpl implements TeamRepository {
  final TeamRemoteDatasource datasource;

  TeamRepositoryImpl(this.datasource);

  @override
  Future<List<ApprovalModel>> getApprovals() {
    return datasource.getApprovals();
  }

  @override
  Future<List<MemberModel>> getMembers() {
    return datasource.getMembers();
  }
}
