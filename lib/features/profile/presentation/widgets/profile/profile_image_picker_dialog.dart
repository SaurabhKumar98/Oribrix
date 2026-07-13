import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

void showProfileImageDialog(BuildContext context, String image) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radius(28)),
        ),
        child: Padding(
          padding: EdgeInsets.all(context.wp(5)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Update Photo",
                      style: TextStyle(
                        fontSize: context.sp(19),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: EdgeInsets.all(context.radius(3)),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: AppColors.white),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(2)),

              CircleAvatar(
                radius: context.wp(16),
                backgroundColor: Colors.grey.shade200,
                backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
                child: image.isEmpty
                    ? Icon(
                        Icons.person,
                        size: context.sp(48),
                        color: Colors.grey,
                      )
                    : null,
              ),

              SizedBox(height: context.hp(3)),

              Row(
                children: [
                  Expanded(
                    child: _pickerButton(
                      context,
                      icon: Icons.camera_alt_rounded,
                      title: "Camera",
                      onTap: () {},
                    ),
                  ),

                  SizedBox(width: context.wp(3)),

                  Expanded(
                    child: _pickerButton(
                      context,
                      icon: Icons.photo_library_rounded,
                      title: "Gallery",
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(3)),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: Text(
                    "Update Photo",
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: Size(double.infinity, context.hp(6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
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

Widget _pickerButton(
  BuildContext context, {
  required IconData icon,
  required String title,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: EdgeInsets.symmetric(vertical: context.hp(2)),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: context.sp(28)),
          SizedBox(height: context.hp(.8)),
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
