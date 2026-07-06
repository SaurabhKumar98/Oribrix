import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';

Widget orderDeliveryCard(BuildContext context) {
  return InkWell(
    onTap: () {
      context.push(AppRoutes.orderTracking, extra: "HZ-88421");
    },
    child: Container(
      width: double.infinity,

      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.9),
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(context.radius(28)),

        border: Border.all(color: const Color(0xFFE9F5FF)),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: context.wp(14),
            height: context.wp(14),

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,

              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 0),
                ),
              ],
            ),

            child: Icon(
              Icons.local_shipping_outlined,
              color: AppColors.primary,
              size: context.sp(24),
            ),
          ),

          SizedBox(width: context.wp(3.8)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  "Order HZ-88421",

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                    height: 1,
                  ),
                ),

                SizedBox(height: context.hp(0.8)),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3.2),
                    vertical: context.hp(0.55),
                  ),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.radius(50)),

                    gradient: LinearGradient(
                      colors: [
                        Colors.orangeAccent.withValues(alpha: 0.18),

                        Colors.orangeAccent.withValues(alpha: 0.10),
                      ],
                    ),
                  ),

                  child: Text(
                    "Out for delivery",

                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      fontWeight: FontWeight.w700,
                      color: Colors.orange,
                    ),
                  ),
                ),

                SizedBox(height: context.hp(0.8)),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,

                      decoration: BoxDecoration(
                        color: const Color(0xFF32C759),
                        shape: BoxShape.circle,
                      ),
                    ),

                    SizedBox(width: context.wp(1.5)),

                    Expanded(
                      child: Text(
                        "Ravi K. driving",

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          fontSize: context.sp(13.2),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF7B7B7B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: context.wp(10),
            height: context.wp(10),

            decoration: BoxDecoration(
              color: Colors.white,

              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 0),
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),

            child: Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primary,
              size: context.sp(17),
            ),
          ),
        ],
      ),
    ),
  );
}
