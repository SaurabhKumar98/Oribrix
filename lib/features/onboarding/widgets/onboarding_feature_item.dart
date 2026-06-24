import 'package:flutter/material.dart';

class OnboardingFeatureItem
    extends StatelessWidget {
  final String title;

  const OnboardingFeatureItem({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration:
                const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(
                0xFFC8334D,
              ),
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 14,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}