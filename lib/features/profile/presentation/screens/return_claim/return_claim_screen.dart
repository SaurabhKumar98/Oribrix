import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/claim_type_chip.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/evidence_upload_box.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/selected_order_card.dart';

class ReturnClaimScreen extends StatelessWidget {
  const ReturnClaimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReturnClaimBloc(sl<ReturnClaimRepository>())
            ..add(const ReturnClaimInitialLoaded()),

      child: const _ReturnClaimView(),
    );
  }
}

class _ReturnClaimView extends StatelessWidget {
  const _ReturnClaimView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReturnClaimBloc, ReturnClaimState>(
      builder: (context, state) {
        final order = state.orders.isNotEmpty ? state.orders.first : null;

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(title: "Return / issue / damage claim"),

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
                height: 58,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.primary,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),

                  onPressed: () {
                    context.read<ReturnClaimBloc>().add(
                      const SubmitClaimPressed(),
                    );
                  },

                  child: Text(
                    'Submit claim',
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.sp(20)),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'ORDER',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(1)),

                if (order != null) selectedOrderCard(order),

                SizedBox(height: context.hp(2)),

                Text(
                  'ISSUE TYPE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: ['Shortage', 'Damaged', 'Wrong item', 'Return']
                      .map(
                        (e) => claimTypeChip(
                          title: e,

                          selected: state.selectedClaimType == e,

                          onTap: () {
                            context.read<ReturnClaimBloc>().add(
                              ClaimTypeChanged(e),
                            );
                          },
                        ),
                      )
                      .toList(),
                ),

                SizedBox(height: context.hp(2)),

                Text(
                  'PHOTO EVIDENCE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    evidenceUploadBox(),
                    evidenceUploadBox(),
                    evidenceUploadBox(),
                  ],
                ),

                SizedBox(height: context.hp(2)),

                Text(
                  'DESCRIBE THE ISSUE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(1)),

                TextField(
                  maxLines: 5,

                  onChanged: (value) {
                    context.read<ReturnClaimBloc>().add(
                      DescriptionChanged(value),
                    );
                  },

                  decoration: InputDecoration(
                    hintText:
                        'Describe shortage, damage, wrong item or return reason...',

                    filled: true,
                    fillColor: context.appTheme.white,

                    contentPadding: EdgeInsets.all(
                      context.radius(context.radius(20)),
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(28)),

                      borderSide: BorderSide(color: context.appTheme.border),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(28)),

                      borderSide: BorderSide(color: context.appTheme.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
