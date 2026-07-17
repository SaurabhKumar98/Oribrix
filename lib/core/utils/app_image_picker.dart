import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:image_picker/image_picker.dart';

Future<ImageSource?> showPicker(BuildContext context) async {
  return await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return Container(
        padding: EdgeInsets.all(context.wp(5)),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(context.radius(28)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: context.wp(14),
                height: 5,
                decoration: BoxDecoration(
                  color: context.appTheme.border,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              SizedBox(height: context.hp(2)),

              Row(
                children: [
                  Expanded(
                    child: _pickerCard(
                      context,
                      title: "Gallery",
                      icon: Icons.photo_library_rounded,
                      onTap: () => Navigator.pop(context, ImageSource.gallery),
                    ),
                  ),

                  SizedBox(width: context.wp(4)),

                  Expanded(
                    child: _pickerCard(
                      context,
                      title: "Camera",
                      icon: Icons.camera_alt_rounded,
                      onTap: () => Navigator.pop(context, ImageSource.camera),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(2)),
            ],
          ),
        ),
      );
    },
  );
}

Widget _pickerCard(
  BuildContext context, {
  required String title,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(context.radius(20)),
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(vertical: context.hp(2.5)),
      decoration: BoxDecoration(
        color: context.appTheme.primaryContainer,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(
          color: context.appTheme.primary.withValues(alpha: .18),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: context.wp(14),
            height: context.wp(14),
            decoration: BoxDecoration(
              color: context.appTheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: context.appTheme.white,
              size: context.sp(28),
            ),
          ),

          SizedBox(height: context.hp(1.5)),

          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}
