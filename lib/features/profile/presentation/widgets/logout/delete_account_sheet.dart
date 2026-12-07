import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Future<bool> showDeleteAccountSheet(BuildContext context) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Container(
        padding: EdgeInsets.all(sheetContext.wp(5)),
        decoration: BoxDecoration(
          color: sheetContext.appTheme.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              SizedBox(height: sheetContext.hp(3)),
              Container(
                width: sheetContext.wp(18),
                height: sheetContext.wp(18),
                decoration: BoxDecoration(
                  color: sheetContext.appTheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: sheetContext.appTheme.error,
                  size: 32,
                ),
              ),
              SizedBox(height: sheetContext.hp(2.5)),
              Text(
                'Delete account?',
                style: TextStyle(
                  fontSize: sheetContext.sp(24),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: sheetContext.hp(1)),
              Text(
                'Are you sure you want to delete your account?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: sheetContext.sp(14),
                  color: sheetContext.appTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              SizedBox(height: sheetContext.hp(4)),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: sheetContext.hp(6.5),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40),
                          ),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: sheetContext.sp(16),
                            fontWeight: FontWeight.w700,
                            color: sheetContext.appTheme.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: sheetContext.wp(4)),
                  Expanded(
                    child: SizedBox(
                      height: sheetContext.hp(6.5),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: sheetContext.appTheme.error,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40),
                          ),
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: sheetContext.sp(16),
                            fontWeight: FontWeight.w700,
                            color: sheetContext.appTheme.white,
                          ),
                        ),
                      ),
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

  return confirmed == true;
}
