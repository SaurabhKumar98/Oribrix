import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';

Widget addressCard(
  BuildContext context,
  AddressModel address, {
  required VoidCallback onDefaultTap,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: context.hp(2)),
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(28)),
      border: Border.all(color: const Color(0xFFE7E7E7)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: context.wp(13),
              height: context.wp(13),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFEAF7FF),
              ),
              child: const Icon(
                Icons.location_on_outlined,
                color: Color(0xFF11A8F3),
              ),
            ),
            SizedBox(width: context.wp(3)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(2),
                      vertical: context.hp(0.4),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F1F1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      address.type,
                      style: TextStyle(
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF7C7C7C),
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(1)),
                  Text(
                    address.title,
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.hp(0.6)),
                  Text(
                    address.address,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      height: 1.5,
                      color: const Color(0xFF7A7A7A),
                    ),
                  ),
                  SizedBox(height: context.hp(1.4)),
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: context.sp(17),
                        color: const Color(0xFF444444),
                      ),
                      SizedBox(width: context.wp(1.5)),
                      Text(
                        address.tag,
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: context.hp(2)),
        Divider(color: Colors.grey.shade200, height: 1),
        SizedBox(height: context.hp(1.8)),
        Row(
          children: [
            GestureDetector(
              onTap: () {},
              child: Text(
                'Edit',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF11A8F3),
                ),
              ),
            ),
            SizedBox(width: context.wp(4)),
            GestureDetector(
              onTap: onDefaultTap,
              child: Text(
                'Set default',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w700,
                  color: address.isDefault
                      ? AppColors.primary
                      : const Color(0xFF7C7C7C),
                ),
              ),
            ),
            const Spacer(),
            Text(
              'Remove',
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w700,
                color: const Color(0xFFB0B0B0),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
