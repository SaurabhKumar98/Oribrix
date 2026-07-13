import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/widget/app_cart_button.dart';

class AnimatedCartFly extends StatefulWidget {
  final Widget child;

  final Widget flyingWidget;

  final GlobalKey<AppCartButtonState> cartKey;

  const AnimatedCartFly({
    super.key,
    required this.child,
    required this.flyingWidget,
    required this.cartKey,
  });

  @override
  State<AnimatedCartFly> createState() => _AnimatedCartFlyState();
}

class _AnimatedCartFlyState extends State<AnimatedCartFly>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  OverlayEntry? overlayEntry;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  Future<void> startAnimation() async {
    final overlay = Overlay.of(context);

    final renderBox = context.findRenderObject() as RenderBox;

    final start = renderBox.localToGlobal(Offset.zero);

    final cartBox =
        widget.cartKey.currentContext!.findRenderObject() as RenderBox;

    final end = cartBox.localToGlobal(Offset.zero);

    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    overlayEntry = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: animation,

          builder: (context, child) {
            final screenWidth = MediaQuery.of(context).size.width;

            double dx = start.dx + (end.dx - start.dx) * animation.value;

            // move little left while reaching cart
            dx = dx - (28 * animation.value);

            // prevent image overflow
            dx = dx.clamp(0, screenWidth - 80);

            final dy =
                start.dy +
                (end.dy - start.dy) * animation.value -
                (85 * animation.value * (1 - animation.value));

            return Positioned(
              left: dx,
              top: dy,

              child: Opacity(
                opacity: 1 - (animation.value * 0.2),

                child: Transform.scale(
                  scale: 1 - (animation.value * 0.65),

                  child: widget.flyingWidget,
                ),
              ),
            );
          },
        );
      },
    );

    overlay.insert(overlayEntry!);

    await _controller.forward(from: 0);

    overlayEntry?.remove();

    // animate cart icon
    widget.cartKey.currentState?.animateCart();

    // increase cart count
    if (mounted) {
      context.read<CartCubit>().addToCart();
    }

    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,

      onTap: startAnimation,

      child: widget.child,
    );
  }
}
