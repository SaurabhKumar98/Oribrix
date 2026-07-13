import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_coupon_response_model.dart';

class ApprovedCouponCard extends StatelessWidget {
  final ApprovedCouponModel coupon;

  const ApprovedCouponCard({super.key, required this.coupon});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: .06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(context.wp(4)),
                child: Row(
                  children: [
                    Container(
                      width: context.wp(15),
                      height: context.wp(15),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.local_offer_rounded,
                        color: AppColors.primary,
                        size: context.sp(28),
                      ),
                    ),

                    SizedBox(width: context.wp(4)),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Voucher Code",
                            style: TextStyle(
                              fontSize: context.sp(11),
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: context.hp(.3)),
                          Text(
                            coupon.voucherCode,
                            style: TextStyle(
                              fontSize: context.sp(18),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(3),
                        vertical: context.hp(.6),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        "APPROVED",
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: context.sp(11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 2,
                child: Row(
                  children: List.generate(
                    40,
                    (index) => Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(5),
                  vertical: context.hp(1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Voucher Amount",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: context.hp(.1)),
                          Text(
                            "₹ ${coupon.amount}",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: context.sp(24),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Approved On",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: context.hp(.1)),
                        Text(
                          coupon.approvedDate,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: context.sp(13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Positioned(
          left: -20,
          top: 70,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xffF8F8F8),
              shape: BoxShape.circle,
            ),
          ),
        ),

        Positioned(
          right: -20,
          top: 70,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xffF8F8F8),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
