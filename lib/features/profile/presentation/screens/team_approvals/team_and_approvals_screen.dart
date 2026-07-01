import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_event.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_state.dart';

class TeamAndApprovalsScreen extends StatelessWidget {
  const TeamAndApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TeamBloc>()..add(const TeamInitialLoaded()),
      child: const _TeamAndApprovalsView(),
    );
  }
}

class _TeamAndApprovalsView extends StatelessWidget {
  const _TeamAndApprovalsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeamBloc, TeamState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),

          appBar: AppAppBar(title: "Team & Approvals"),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                left: context.wp(4),
                right: context.wp(4),
                bottom: context.hp(1),
                top: context.hp(1),
              ),
              child: SizedBox(
                height: context.hp(7),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),
                  onPressed: () {},
                  icon: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: context.sp(22),
                  ),
                  label: Text(
                    'Invite member',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: context.wp(1)),
                  child: Text(
                    'PENDING APPROVALS',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                SizedBox(height: context.hp(2)),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.approvals.length,

                  separatorBuilder: (_, _) {
                    return SizedBox(height: context.hp(2));
                  },

                  itemBuilder: (context, index) {
                    final approval = state.approvals[index];

                    return Container(
                      padding: EdgeInsets.all(context.wp(4)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(context.radius(28)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: context.wp(13),
                                height: context.wp(13),

                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                ),

                                child: Icon(
                                  Icons.warning_amber_rounded,
                                  color: AppColors.primary,
                                  size: context.sp(24),
                                ),
                              ),

                              SizedBox(width: context.wp(3)),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      approval.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: context.sp(17),
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1D1D1D),
                                      ),
                                    ),

                                    SizedBox(height: context.hp(0.4)),

                                    Text(
                                      'Raised by ${approval.raisedBy} · ${approval.time}',
                                      style: TextStyle(
                                        fontSize: context.sp(13),
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF7A7A7A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(width: context.wp(2)),

                              Text(
                                approval.amount,
                                style: TextStyle(
                                  fontSize: context.sp(18),
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1D1D1D),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: context.hp(2.2)),

                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: context.hp(5.7),

                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF4F4F4),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          context.radius(40),
                                        ),
                                      ),
                                    ),

                                    onPressed: () {
                                      context.read<TeamBloc>().add(
                                        ApprovalDeclined(approval.id),
                                      );
                                    },

                                    child: Text(
                                      'Decline',
                                      style: TextStyle(
                                        fontSize: context.sp(15),
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF333333),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(width: context.wp(3)),

                              Expanded(
                                child: SizedBox(
                                  height: context.hp(5.7),

                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          context.radius(40),
                                        ),
                                      ),
                                    ),

                                    onPressed: () {
                                      context.read<TeamBloc>().add(
                                        ApprovalApproved(approval.id),
                                      );
                                    },

                                    child: Text(
                                      'Approve',
                                      style: TextStyle(
                                        fontSize: context.sp(15),
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: context.hp(4)),

                Padding(
                  padding: EdgeInsets.only(left: context.wp(1)),
                  child: Text(
                    'MEMBERS',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.radius(28)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.members.length,

                    separatorBuilder: (_, _) {
                      return Divider(height: 0.5, color: Colors.grey.shade300);
                    },

                    itemBuilder: (context, index) {
                      final member = state.members[index];

                      return Padding(
                        padding: EdgeInsets.all(context.wp(4)),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: context.wp(7),

                              // backgroundColor: member.color,
                              child: Text(
                                member.initials,
                                style: TextStyle(
                                  fontSize: context.sp(16),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            SizedBox(width: context.wp(4)),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.name,
                                    style: TextStyle(
                                      fontSize: context.sp(17),
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1D1D1D),
                                    ),
                                  ),

                                  SizedBox(height: context.hp(0.3)),

                                  Text(
                                    '${member.role} · ${member.email}',
                                    style: TextStyle(
                                      fontSize: context.sp(13),
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF7A7A7A),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(3),
                                vertical: context.hp(0.8),
                              ),

                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F4F4),
                                borderRadius: BorderRadius.circular(
                                  context.radius(40),
                                ),
                              ),

                              child: Text(
                                member.permission,
                                style: TextStyle(
                                  fontSize: context.sp(12),
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF333333),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: context.hp(12)),
              ],
            ),
          ),
        );
      },
    );
  }
}
