import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
    _scaleAnimation = Tween<double>(begin: 1, end: 1.22).animate(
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
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: _isReceiving ? context.wp(11) : context.wp(10.5),
                height: _isReceiving ? context.wp(11) : context.wp(10.5),
                decoration: BoxDecoration(
                  color: _isReceiving
                      ? context.appTheme.primary
                      : context.appTheme.white,
                  borderRadius: BorderRadius.circular(context.radius(40)),
                  border: Border.all(
                    color: _isReceiving
                        ? context.appTheme.primary
                        : context.appTheme.border,
                  ),
                  boxShadow: _isReceiving
                      ? [
                          BoxShadow(
                            color: context.appTheme.primary.withValues(
                              alpha: 0.35,
                            ),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: context.appTheme.primary.withValues(
                              alpha: 0.2,
                            ),
                            offset: Offset(0, 4),
                            blurRadius: 10,
                          ),
                        ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) {
                    return RotationTransition(
                      turns: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    );
                  },
                  child: Icon(
                    _isReceiving
                        ? Icons.shopping_bag_outlined
                        : Icons.shopping_cart,
                    key: ValueKey(_isReceiving),
                    color: _isReceiving
                        ? context.appTheme.white
                        : context.appTheme.primary,
                    size: _isReceiving ? context.sp(23) : context.sp(20),
                  ),
                ),
              ),
              if (count > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.7, end: 1),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      width: context.wp(5),
                      height: context.wp(5),
                      decoration: BoxDecoration(
                        color: context.appTheme.error,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: context.sp(10),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.white,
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
