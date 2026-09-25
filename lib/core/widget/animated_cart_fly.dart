import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';

class AnimatedCartFly extends StatefulWidget {
  final Widget child;
  final Widget flyingWidget;
  final GlobalKey<AppCartButtonState> cartKey;
  final Future<void> Function()? onCompleted;

  const AnimatedCartFly({
    super.key,
    required this.child,
    required this.flyingWidget,
    required this.cartKey,
    this.onCompleted,
  });

  @override
  State<AnimatedCartFly> createState() => _AnimatedCartFlyState();
}

class _AnimatedCartFlyState extends State<AnimatedCartFly>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  OverlayEntry? overlayEntry;

  bool _isAnimating = false;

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
    _isAnimating = false;

    overlayEntry?.remove();
    overlayEntry = null;

    _controller.stop();
    _controller.dispose();

    super.dispose();
  }

  Future<void> startAnimation() async {
    if (!mounted || _isAnimating) return;

    _isAnimating = true;

    try {
      final overlay = Overlay.maybeOf(context, rootOverlay: true);

      if (overlay == null) {
        debugPrint('AnimatedCartFly: No Overlay found');
        return;
      }

      final renderObject = context.findRenderObject();
      final cartContext = widget.cartKey.currentContext;

      if (renderObject is! RenderBox || cartContext == null) {
        debugPrint('AnimatedCartFly: RenderBox not found');
        return;
      }

      final cartRenderObject = cartContext.findRenderObject();

      if (cartRenderObject is! RenderBox) {
        debugPrint('AnimatedCartFly: Cart RenderBox not found');
        return;
      }

      final start = renderObject.localToGlobal(Offset.zero);
      final end = cartRenderObject.localToGlobal(Offset.zero);

      final screenWidth = MediaQuery.sizeOf(context).width;

      final animation = CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutCubic,
      );

      overlayEntry = OverlayEntry(
        builder: (_) {
          return AnimatedBuilder(
            animation: animation,
            builder: (_, __) {
              final progress = animation.value;

              double dx = start.dx + (end.dx - start.dx) * progress;

              dx -= 28 * progress;

              dx = dx.clamp(0.0, screenWidth - 80);

              final dy =
                  start.dy +
                  (end.dy - start.dy) * progress -
                  (85 * progress * (1 - progress));

              return Positioned(
                left: dx,
                top: dy,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 1 - progress * 0.2,
                    child: Transform.scale(
                      scale: 1 - progress * 0.65,
                      child: widget.flyingWidget,
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      overlay.insert(overlayEntry!);

      await _controller.forward(from: 0);

      if (!mounted) return;

      overlayEntry?.remove();
      overlayEntry = null;

      widget.cartKey.currentState?.animateCart();

      if (mounted) {
        context.read<CartCubit>().addToCart();
      }

      _controller.reset();

      if (mounted && widget.onCompleted != null) {
        await widget.onCompleted!();
      }
    } catch (e, stackTrace) {
      debugPrint('AnimatedCartFly error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      overlayEntry?.remove();
      overlayEntry = null;

      _isAnimating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: startAnimation,
      child: widget.child,
    );
  }
}
