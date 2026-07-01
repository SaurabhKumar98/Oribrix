import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

void showAddSiteBottomsheet(BuildContext context) {
  final siteController = TextEditingController();

  final locationController = TextEditingController();

  final pincodeController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,

    builder: (_) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
        
          child: Container(
            padding: EdgeInsets.all(context.wp(5)),
        
            decoration: const BoxDecoration(
              color: Colors.white,
        
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
        
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
        
                children: [
                  Center(
                    child: Container(
                      width: context.wp(14),
                      height: 5,
        
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
        
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
        
                  SizedBox(height: context.hp(3)),
        
                  Text(
                    'Add new site',
        
                    style: TextStyle(
                      fontSize: context.sp(24),
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111111),
                    ),
                  ),
        
                  SizedBox(height: context.hp(3)),
        
                  _inputField(
                    context,
                    title: 'SITE NAME',
                    hint: 'Enter site name',
                    controller: siteController,
                  ),
        
                  SizedBox(height: context.hp(2)),
        
                  _inputField(
                    context,
                    title: 'LOCATION',
                    hint: 'Enter location',
                    controller: locationController,
                  ),
        
                  SizedBox(height: context.hp(2)),
        
                  _inputField(
                    context,
                    title: 'PINCODE',
                    hint: 'Enter pincode',
                    controller: pincodeController,
                    keyboardType: TextInputType.number,
                  ),
        
                  SizedBox(height: context.hp(4)),
        
                  SizedBox(
                    width: double.infinity,
                    height: context.hp(6.8),
        
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
        
                        elevation: 0,
        
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(context.radius(40)),
                        ),
                      ),
        
                      onPressed: () {
                        Navigator.pop(context);
                      },
        
                      child: Text(
                        'Add site',
        
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
        
                  SizedBox(height: context.hp(1)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _inputField(
  BuildContext context, {
  required String title,
  required String hint,
  required TextEditingController controller,
  TextInputType? keyboardType,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,

    children: [
      Text(
        title,

        style: TextStyle(
          fontSize: context.sp(12),
          fontWeight: FontWeight.w700,
          color: const Color(0xFF7A7A7A),
          letterSpacing: 1,
        ),
      ),

      SizedBox(height: context.hp(1)),

      TextField(
        controller: controller,
        keyboardType: keyboardType,

        decoration: InputDecoration(
          hintText: hint,

          filled: true,
          fillColor: const Color(0xFFF7F7F7),

          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(2),
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),

            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),

            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),

            borderSide: BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );
}
