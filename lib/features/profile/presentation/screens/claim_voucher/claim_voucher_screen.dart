import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_event.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_state.dart';
import 'package:housizy/features/profile/presentation/widgets/claim_voucher/approved_coupon_card.dart';
import 'package:housizy/features/profile/presentation/widgets/claim_voucher/upload_coupon_card.dart';

class ClaimVoucherScreen extends StatelessWidget {
  const ClaimVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClaimVoucherBloc()..add(const LoadApprovedCoupons()),
      child: const _ClaimVoucherView(),
    );
  }
}

class _ClaimVoucherView extends StatelessWidget {
  const _ClaimVoucherView();

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      appBar: AppAppBar(title: "Claim Voucher"),

      child: BlocBuilder<ClaimVoucherBloc, ClaimVoucherState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UploadCouponCard(
                  image: state.selectedImage,
                  onTap: () {
                    // context.read<ClaimVoucherBloc>().add(
                    //   const PickVoucherImage(),
                    // );
                  },
                ),

                SizedBox(height: context.hp(2.5)),

                AppButton(
                  text: "Request for Claim",
                  isLoading: state.isLoading,
                  onTap: () {
                    // context.read<ClaimVoucherBloc>().add(
                    //   const SubmitVoucherClaim(),
                    // );
                  },
                ),

                SizedBox(height: context.hp(4)),

                Text(
                  "Approved Coupons",
                  style: TextStyle(
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),

                SizedBox(height: context.hp(2)),

                if (state.approvedCoupons.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.wp(5)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(context.radius(18)),
                    ),
                    child: const Center(child: Text("No approved vouchers")),
                  )
                else
                  ListView.separated(
                    itemCount: state.approvedCoupons.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, __) =>
                        SizedBox(height: context.hp(1.5)),
                    itemBuilder: (_, index) {
                      return ApprovedCouponCard(
                        coupon: state.approvedCoupons[index],
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
