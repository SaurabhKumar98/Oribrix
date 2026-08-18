import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class AppCartButton extends StatefulWidget {
  const AppCartButton({super.key});

  @override
  State<AppCartButton> createState() => AppCartButtonState();
}

class AppCartButtonState extends State<AppCartButton>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _iconController;
  late Animation<double> _scaleAnimation;

  bool _isReceiving = false;

  void animateCart() async {
    setState(() {
      _isReceiving = true;
    });

    _iconController.forward(from: 0);
    _bounceController.forward(from: 0);

    await Future.delayed(const Duration(milliseconds: 650));

    if (mounted) {
      setState(() {
        _isReceiving = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(begin: 1, end: 1.18).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, int>(
      builder: (context, count) {
        return ScaleTransition(
          scale: _scaleAnimation,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(50)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: context.wp(11),
                    height: context.wp(11),
                    decoration: BoxDecoration(
                      color: _isReceiving
                          ? context.appTheme.primary.withValues(alpha: 0.95)
                          : context.appTheme.white.withValues(alpha: 0.78),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.appTheme.white.withValues(alpha: 0.9),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          _isReceiving
                              ? Icons.shopping_bag_outlined
                              : Icons.shopping_cart_outlined,
                          key: ValueKey(_isReceiving),
                          size: _isReceiving ? context.sp(23) : context.sp(22),
                          color: _isReceiving
                              ? context.appTheme.white
                              : context.appTheme.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              if (count > 0)
                Positioned(
                  right: context.wp(-1.0),
                  top: context.wp(-0.8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.65, end: 1.0),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: context.wp(5),
                        minHeight: context.wp(5),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(1.2),
                      ),
                      decoration: BoxDecoration(
                        color: context.appTheme.error,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: context.appTheme.error.withValues(
                              alpha: 0.35,
                            ),
                            blurRadius: 7,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          style: TextStyle(
                            color: context.appTheme.white,
                            fontSize: context.sp(9.5),
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class CartCubit extends Cubit<int> {
  CartCubit() : super(0);

  void setCartCount(int count) {
    emit(count);
  }

  void addToCart() {
    emit(state + 1);
  }

  void removeFromCart() {
    if (state > 0) {
      emit(state - 1);
    }
  }

  void clearCart() {
    emit(0);
  }
}
