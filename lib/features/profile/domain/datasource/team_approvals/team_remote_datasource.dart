import 'package:housizy/features/profile/domain/models/team_approvals/approval_model.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/member_model.dart';

abstract class TeamRemoteDatasource {
  Future<List<MemberModel>> getMembers();

  Future<List<ApprovalModel>> getApprovals();
}
