import 'dart:io';
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
        height: context.hp(24),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(20)),

          boxShadow: [
            BoxShadow(
              color: context.appTheme.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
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
                    color: context.appTheme.primary,
                  ),
                  SizedBox(height: context.hp(1.5)),
                  Text(
                    "Upload Voucher",
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.hp(.6)),
                  Text(
                    "Tap to choose image",
                    style: TextStyle(
                      color: context.appTheme.textSecondary,
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w500,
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
