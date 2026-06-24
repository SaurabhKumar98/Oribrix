import 'package:flutter/material.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_section_tile.dart';

class OnboardingBottomSection extends StatelessWidget {
  final VoidCallback onGetStarted;

  const OnboardingBottomSection({
    super.key,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppSectionTitle(
          title:
              'Everything For\nModern Construction',
          subtitle:
              'Order premium construction materials and manage your projects from one platform.',
        ),

        const SizedBox(
          height: 28,
        ),

        AppButton(
          text: 'Get Started',
          onTap: onGetStarted,
        ),
      ],
    );
  }
}