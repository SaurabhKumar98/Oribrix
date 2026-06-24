import 'package:flutter/material.dart';
import 'package:housizy/core/widget/app_button.dart';

class OnboardingFooter
    extends StatelessWidget {
  final VoidCallback onGetStarted;

  const OnboardingFooter({
    super.key,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      text: 'Get Started',
      onTap: onGetStarted,
    );
  }
}