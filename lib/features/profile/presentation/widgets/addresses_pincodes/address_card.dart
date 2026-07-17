import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';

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
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.shadow,
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              address.addressType.toLowerCase() == "home"
                  ? Icons.home_outlined
                  : address.addressType.toLowerCase() == "work"
                  ? Icons.work_outline
                  : Icons.location_on_outlined,
              color:
                  address.addressType.toLowerCase() == "home" ||
                      address.addressType.toLowerCase() == "work"
                  ? context.appTheme.textSecondary
                  : context.appTheme.error,
              size: context.sp(24),
            ),

            SizedBox(width: context.wp(2.5)),

            Expanded(
              child: Text(
                "${address.siteName} • ${address.addressType}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.black.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: context.hp(0.5)),
        Padding(
          padding: EdgeInsets.only(left: context.wp(8)),
          child: Text(
            "${address.address}, ${address.landmark}, "
            "${address.city}, ${address.state} - ${address.pinCode}",
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w500,
              color: context.appTheme.black.withValues(alpha: 0.7),
            ),
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Padding(
          padding: EdgeInsets.only(left: context.wp(8)),
          child: Row(
            children: [
              Text(
                "Alternate Number :",
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.black.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(width: context.wp(1)),
              Text(
                address.mobileNo,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.black.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: context.hp(1)),
        Padding(
          padding: EdgeInsets.only(left: context.wp(8)),
          child: Row(
            children: [
              GestureDetector(
                onTap: address.isSelect ? null : onDefaultTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(.8),
                  ),
                  decoration: BoxDecoration(
                    color: context.appTheme.white,
                    border: Border.all(color: context.appTheme.border),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    address.isSelect ? "Default" : "Set Default",
                    style: TextStyle(
                      color: address.isSelect
                          ? Colors.green
                          : context.appTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.wp(1)),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(.8),
                  ),
                  decoration: BoxDecoration(
                    color: context.appTheme.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.appTheme.border),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    color: context.appTheme.primary,
                    size: context.sp(18),
                  ),
                ),
              ),

              if (!address.isSelect) ...[
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(.8),
                    ),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.appTheme.border),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: context.sp(18),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
