import 'dart:io';

import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class UploadCouponCard extends StatelessWidget {
  final File? image;
  final VoidCallback onTap;

  const UploadCouponCard({super.key, required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: context.hp(26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.radius(20)),
          border: Border.all(color: AppColors.primary.withValues(alpha: .25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_rounded,
                    size: context.sp(55),
                    color: AppColors.primary,
                  ),
                  SizedBox(height: context.hp(1.5)),
                  Text(
                    "Upload Coupon",
                    style: TextStyle(
                      fontSize: context.sp(17),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.hp(.6)),
                  Text(
                    "Tap to choose image",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: context.sp(13),
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(20)),
                child: Image.file(
                  image!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }
}
