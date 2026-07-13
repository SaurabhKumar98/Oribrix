import 'dart:ui';

import 'package:housizy/features/profile/domain/datasource/refer_earn/refer_earn_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/invite_user_model.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/refer_earn_model.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/refer_stats_model.dart';

class ReferEarnRemoteDatasourceImpl implements ReferEarnRemoteDatasource {
  @override
  Future<ReferEarnModel> getReferEarnData() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return ReferEarnModel(
      referralCode: 'RAMESH500',

      stats: const ReferStatsModel(invited: 7, joined: 3, earned: 1500),

      invites: [
        InviteUserModel(
          name: 'Mahesh · Sun Builders',
          subtitle: 'Joined · 1 order',
          reward: '+₹500',
          initials: 'M',
          avatarColor: Color(0xFF21A64A),
        ),

        InviteUserModel(
          name: 'Vikram Constructions',
          subtitle: 'Joined · pending order',
          reward: '₹0',
          initials: 'V',
          avatarColor: Color(0xFFA8A8A8),
        ),

        InviteUserModel(
          name: 'Karthik Infra',
          subtitle: 'Invite sent · 3 days ago',
          reward: '—',
          initials: 'K',
          avatarColor: Color(0xFFA8A8A8),
        ),
      ],
    );
  }
}
