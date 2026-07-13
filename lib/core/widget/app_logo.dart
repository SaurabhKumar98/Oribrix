import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class AppLogo extends StatelessWidget {
  final double? size;

  final BorderRadius? borderRadius;

  const AppLogo({super.key, this.size, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.wp(10),
      height: context.wp(10),

      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(30),

        child: Image.asset("assets/images/appsymbol.png", fit: BoxFit.contain),
      ),
    );
  }
}
