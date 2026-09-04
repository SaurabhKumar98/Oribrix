import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';

class ApprovedVoucherCard extends StatelessWidget {
  final ApprovedVoucherModel voucher;

  const ApprovedVoucherCard({super.key, required this.voucher});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(20)),
            boxShadow: [
              BoxShadow(
                color: context.appTheme.primary.withValues(alpha: .06),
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
                        color: context.appTheme.primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(context.radius(16)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(context.radius(16)),
                        child: AppCachedImage(imageUrl: voucher.img),
                      ),
                    ),

                    SizedBox(width: context.wp(4)),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voucher.uniqueId.trim().isEmpty
                                ? "Voucher Name"
                                : "Voucher Code",
                            style: TextStyle(
                              fontSize: context.sp(12),
                              color: context.appTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: context.hp(.3)),
                          Text(
                            voucher.uniqueId.trim().isEmpty
                                ? voucher.name
                                : voucher.uniqueId,
                            style: TextStyle(
                              fontSize: context.sp(15),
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
                        color: context.appTheme.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "APPROVED",
                        style: TextStyle(
                          color: context.appTheme.success,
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
                        margin: EdgeInsets.symmetric(
                          horizontal: context.wp(0.25),
                        ),
                        height: 2,
                        decoration: BoxDecoration(
                          color: context.appTheme.border,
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
                            voucher.discountType == 'percentage'
                                ? "Discount"
                                : "Voucher Amount",
                            style: TextStyle(
                              color: context.appTheme.textSecondary,
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: context.hp(.1)),
                          Text(
                            voucher.discountType == 'percentage'
                                ? "${voucher.percentage}% OFF"
                                : "₹ ${voucher.amount}",
                            style: TextStyle(
                              color: context.appTheme.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: context.sp(18),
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
                          DateFormatter.formatDate(voucher.createdAt),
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
