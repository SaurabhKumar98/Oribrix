import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_event.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_state.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/invite_tile.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/refer_banner_card.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/refer_stat_card.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReferEarnBloc(sl<ReferEarnRepository>())
            ..add(const ReferEarnInitialLoaded()),

      child: const _ReferEarnView(),
    );
  }
}

class _ReferEarnView extends StatelessWidget {
  const _ReferEarnView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReferEarnBloc, ReferEarnState>(
      builder: (context, state) {
        if (state.isLoading || state.data == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = state.data!;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          appBar: AppAppBar(title: "Refer & Earn"),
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
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    '+ Invite member',
                    style: TextStyle(
                      fontSize: context.sp(17),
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
                referBannerCard(context, data),

                SizedBox(height: context.hp(2.5)),

                Row(
                  children: [
                    Expanded(
                      child: referStatCard(
                        context,
                        title: '${data.stats.invited}',
                        subtitle: 'Invited',
                      ),
                    ),

                    SizedBox(width: context.wp(3)),

                    Expanded(
                      child: referStatCard(
                        context,
                        title: '${data.stats.joined}',
                        subtitle: 'Joined',
                      ),
                    ),

                    SizedBox(width: context.wp(3)),

                    Expanded(
                      child: referStatCard(
                        context,
                        title: '₹${data.stats.earned}',
                        subtitle: 'Earned',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(3)),

                Text(
                  'YOUR INVITES',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(1.5)),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.radius(28)),
                    border: Border.all(color: Colors.grey.shade300),
                  ),

                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data.invites.length,

                    separatorBuilder: (_, _) {
                      return Divider(height: 1, color: Colors.grey.shade200);
                    },

                    itemBuilder: (context, index) {
                      return inviteTile(context, data.invites[index]);
                    },
                  ),
                ),

                SizedBox(height: context.hp(4)),
              ],
            ),
          ),
        );
      },
    );
  }
}
