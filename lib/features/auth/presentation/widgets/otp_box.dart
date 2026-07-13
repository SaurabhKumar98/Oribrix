import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Function(String) onChanged;

  const OtpBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.wp(12.5),
      height: context.wp(14),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        cursorColor: AppColors.primary,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: TextStyle(
          fontSize: context.sp(21),
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1D1D1D),
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: Colors.white,

          contentPadding: EdgeInsets.zero,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: const BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: const BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: const BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
