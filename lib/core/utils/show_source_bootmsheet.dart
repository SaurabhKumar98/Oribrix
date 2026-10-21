import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:image_picker/image_picker.dart';

Future<ImageSource?> showImageSourceBottomSheet(BuildContext context) {
  final theme = context.appTheme;

  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: theme.white,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(28)),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(5),
            context.hp(1.5),
            context.wp(5),
            context.hp(2.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: context.wp(12),
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: context.hp(2)),
              Text(
                'Change profile photo',
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(2)),
              Row(
                children: [
                  Expanded(
                    child: _SourceOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () =>
                          Navigator.of(sheetContext).pop(ImageSource.camera),
                    ),
                  ),
                  SizedBox(width: context.wp(4)),
                  Expanded(
                    child: _SourceOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () =>
                          Navigator.of(sheetContext).pop(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(20)),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: context.hp(2.2)),
        decoration: BoxDecoration(
          color: theme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(context.radius(20)),
          border: Border.all(color: theme.primary.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, size: context.sp(30), color: theme.primary),
            SizedBox(height: context.hp(0.8)),
            Text(
              label,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w700,
                color: theme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}