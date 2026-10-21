import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_event.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_state.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/empty_referral_widget.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/invite_tile.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/refer_banner_card.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/refer_stat_card.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/vouchers_section.dart';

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
        if (state.isLoading && state.data == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = state.referral;

        if (data == null) {
          return Scaffold(
            appBar: AppAppBar(title: "Refer & Earn"),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? 'Something went wrong'),
                  TextButton(
                    onPressed: () => context
                        .read<ReferEarnBloc>()
                        .add(const ReferEarnInitialLoaded()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(title: "Refer & Earn"),
          body: SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<ReferEarnBloc>().add(const ReferEarnInitialLoaded());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(context.wp(4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    referBannerCard(context, data),
                    SizedBox(height: context.hp(1.5)),

                    // rules strip (from admin config)
                    _RulesStrip(data: data),
                    SizedBox(height: context.hp(2.5)),

                    Row(
                      children: [
                        Expanded(
                          child: referStatCard(context,
                              title: '${data.totalInvited}', subtitle: 'Invited'),
                        ),
                        SizedBox(width: context.wp(3)),
                        Expanded(
                          child: referStatCard(context,
                              title: '${data.successfulInvites}',
                              subtitle: 'Joined'),
                        ),
                        SizedBox(width: context.wp(3)),
                        Expanded(
                          child: referStatCard(context,
                              title: '₹${data.moneyEarned}',
                              subtitle: 'Earned'),
                        ),
                      ],
                    ),
                    SizedBox(height: context.hp(3)),

                    // VOUCHERS
                    VouchersSection(vouchers: data.vouchers),
                    SizedBox(height: context.hp(3)),

                    // INVITES
                    Text(
                      'YOUR INVITES',
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.black,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: context.hp(1.5)),

                    data.relatedInvitedPeople.isEmpty
                        ? const EmptyReferralWidget()
                        : Container(
                            decoration: BoxDecoration(
                              color: context.appTheme.white,
                              borderRadius:
                                  BorderRadius.circular(context.radius(28)),
                              border:
                                  Border.all(color: context.appTheme.border),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: data.relatedInvitedPeople.length,
                              separatorBuilder: (_, __) => Divider(
                                  height: 1, color: context.appTheme.border),
                              itemBuilder: (context, i) => inviteTile(
                                  context, data.relatedInvitedPeople[i]),
                            ),
                          ),
                    SizedBox(height: context.hp(4)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RulesStrip extends StatelessWidget {
  final ReferralData data;
  const _RulesStrip({required this.data});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String text) => Expanded(
          child: Column(
            children: [
              Icon(icon, size: context.sp(20), color: Colors.grey.shade700),
              SizedBox(height: context.hp(0.5)),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          item(Icons.card_giftcard, '₹${data.rewardAmount} per friend'),
          item(Icons.shopping_bag_outlined, 'Min order ₹${data.minOrderValue}'),
          item(Icons.schedule, 'Valid ${data.voucherValidityDays} days'),
        ],
      ),
    );
  }
}