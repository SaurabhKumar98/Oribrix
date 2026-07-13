import 'package:housizy/features/profile/domain/datasource/team_approvals/team_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/approval_model.dart';
import 'package:housizy/features/profile/domain/models/team_approvals/member_model.dart';

class TeamRemoteDatasourceImpl implements TeamRemoteDatasource {
  @override
  Future<List<ApprovalModel>> getApprovals() async {
    return const [
      ApprovalModel(
        id: '1',
        title: 'ORD-2841 · Steel TMT 12mm',
        raisedBy: 'Suresh P.',
        time: '2 hrs ago',
        amount: '₹2,84,500',
      ),

      ApprovalModel(
        id: '2',
        title: 'ORD-2840 · UltraTech PPC',
        raisedBy: 'Suresh P.',
        time: '5 hrs ago',
        amount: '₹71,200',
      ),
    ];
  }

  @override
  Future<List<MemberModel>> getMembers() async {
    return const [
      MemberModel(
        name: 'Ramesh Kumar',
        role: 'Owner',
        email: 'ramesh@acme.in',
        permission: 'Unlimited',
        initials: 'RK',
      ),

      MemberModel(
        name: 'Suresh P.',
        role: 'Site Engineer',
        email: 'suresh@acme.in',
        permission: '₹2L / order',
        initials: 'SP',
      ),

      MemberModel(
        name: 'Anita Rao',
        role: 'Accounts',
        email: 'anita@acme.in',
        permission: 'View only',
        initials: 'AR',
      ),
    ];
  }
}
