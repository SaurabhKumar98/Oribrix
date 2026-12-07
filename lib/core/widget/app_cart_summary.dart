import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

/// Space the cart button needs so it sits fully above the floating tab bar.
double cartFabBottomOffset(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).bottom;
  final barHeight =
      context.hp(0.8) * 4 +
      context.wp(6) +
      context.hp(0.4) +
      context.sp(14) +
      context.hp(1);
  return safe + barHeight + context.hp(1.6);
}

class AppCartSummary extends StatelessWidget {
  const AppCartSummary({super.key, required this.images, required this.onTap});

  final List<String> images;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryCubit, CartSummaryState>(
      buildWhen: (previous, current) =>
          previous.productCount != current.productCount,
      builder: (context, state) {
        return _AnimatedCartButton(itemCount: state.productCount, onTap: onTap);
      },
    );
  }
}

class _AnimatedCartButton extends StatefulWidget {
  const _AnimatedCartButton({required this.itemCount, required this.onTap});

  final int itemCount;
  final VoidCallback onTap;

  @override
  State<_AnimatedCartButton> createState() => _AnimatedCartButtonState();
}

class _AnimatedCartButtonState extends State<_AnimatedCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _isVisible = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      reverseDuration: const Duration(milliseconds: 300),
    );

    if (widget.itemCount > 0) {
      _isVisible = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.forward(from: 0);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedCartButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemCount == 0 && widget.itemCount > 0) {
      _showCart();
    } else if (oldWidget.itemCount > 0 && widget.itemCount == 0) {
      _hideCart();
    }
  }

  Future<void> _showCart() async {
    if (!mounted) return;

    setState(() {
      _isVisible = true;
    });

    await Future.delayed(const Duration(milliseconds: 30));

    if (!mounted) return;

    await _controller.forward(from: 0);
  }

  Future<void> _hideCart() async {
    if (!mounted) return;

    await _controller.reverse(from: _controller.value);

    if (!mounted) return;

    setState(() {
      _isVisible = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _countLabel {
    if (widget.itemCount > 99) {
      return '99+';
    }

    return widget.itemCount.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) {
      return const SizedBox.shrink();
    }

    final theme = context.appTheme;
    final buttonSize = context.wp(15);
    final dark = Color.lerp(theme.navy, Colors.black, 0.3)!;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(_controller.value);

        final scale = Tween<double>(
          begin: 0.4,
          end: 1.0,
        ).transform(Curves.easeOutBack.transform(_controller.value));

        final translateY = Tween<double>(
          begin: 24,
          end: 0,
        ).transform(progress);

        return Center(
          child: Opacity(
            opacity: progress.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, translateY),
              child: Transform.scale(
                scale: scale,
                child: IgnorePointer(
                  ignoring: _controller.value < 0.9,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: SizedBox(
        width: buttonSize + context.wp(3),
        height: buttonSize + context.wp(3),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.navy, dark],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.navy.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.onTap,
                  customBorder: const CircleBorder(),
                  child: Center(
                    child: Icon(
                      Icons.shopping_cart_rounded,
                      size: context.sp(27),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Container(
                    key: ValueKey<int>(widget.itemCount),
                    constraints: BoxConstraints(
                      minWidth: context.wp(6),
                      minHeight: context.wp(6),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: context.wp(1.4)),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(context.wp(3)),
                      border: Border.all(color: theme.navy, width: 1.6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _countLabel,
                      maxLines: 1,
                      style: TextStyle(
                        color: theme.navy,
                        fontSize: context.sp(11),
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}