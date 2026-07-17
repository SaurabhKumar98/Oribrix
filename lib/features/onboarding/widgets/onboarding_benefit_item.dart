import 'package:flutter/material.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class OnboardingBenefitItem extends StatelessWidget {
  final String text;

  const OnboardingBenefitItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.primary,
            ),
            child: Icon(Icons.check, size: 14, color: context.appTheme.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
