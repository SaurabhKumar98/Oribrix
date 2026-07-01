import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/invite_user_model.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/refer_stats_model.dart';

class ReferEarnModel extends Equatable {
  final String referralCode;
  final ReferStatsModel stats;
  final List<InviteUserModel> invites;

  const ReferEarnModel({
    required this.referralCode,
    required this.stats,
    required this.invites,
  });

  @override
  List<Object?> get props => [referralCode, stats, invites];
}
