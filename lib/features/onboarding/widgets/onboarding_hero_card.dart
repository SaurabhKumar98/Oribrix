import 'package:flutter/material.dart';

class OnboardingHeroCard extends StatelessWidget {
  final Widget child;

  const OnboardingHeroCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          36,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 30,
            offset: const Offset(
              0,
              10,
            ),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          36,
        ),
        child: child,
      ),
    );
  }
}