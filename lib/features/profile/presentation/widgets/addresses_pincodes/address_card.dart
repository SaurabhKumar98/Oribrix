import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';

Widget addressCard(
  BuildContext context,
  AddressModel address, {
  required VoidCallback onDefaultTap,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: context.hp(2)),
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(22)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: context.wp(10),
                        height: context.wp(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.redAccent.withValues(alpha: 0.15),
                        ),
                        child: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.error,
                        ),
                      ),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: Text(
                          address.siteName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(20),
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),

                      SizedBox(width: context.wp(2)),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                          vertical: context.hp(.45),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withValues(alpha: .20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          address.addressType.toUpperCase(),
                          style: TextStyle(
                            fontSize: context.sp(10),
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE67E22),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(1)),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(.9),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${address.address}, ${address.landmark}, ${address.city}, ${address.state} - ${address.pinCode}",
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF555555),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(1.5)),

        Divider(color: Colors.grey.shade200, height: 1),

        SizedBox(height: context.hp(1.2)),

        Row(
          children: [
            GestureDetector(
              onTap: address.isSelect ? null : onDefaultTap,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(3),
                  vertical: context.hp(.8),
                ),
                decoration: BoxDecoration(
                  color: address.isSelect
                      ? Colors.green.withValues(alpha: .10)
                      : AppColors.primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      address.isSelect
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      size: 18,
                      color: address.isSelect
                          ? Colors.green
                          : AppColors.primary,
                    ),

                    SizedBox(width: context.wp(1.2)),

                    Text(
                      address.isSelect ? "Default" : "Set as Default",
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w700,
                        color: address.isSelect
                            ? Colors.green
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            Container(
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                onPressed: onEdit,
                splashRadius: 20,
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              ),
            ),

            SizedBox(width: context.wp(2)),

            Container(
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                onPressed: onDelete,
                splashRadius: 20,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
