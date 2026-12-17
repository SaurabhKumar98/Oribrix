import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';

String _money(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d\d)+\d$)'),
    (m) => '${m[1]},',
  );
  return '₹$whole.${parts[1]}';
}

class BottomActionBar extends StatelessWidget {
  final GlobalKey<AppCartButtonState> cartKey;
  final String productId;

  const BottomActionBar({
    super.key,
    required this.cartKey,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductDetailsBloc, ProductDetailsState>(
      listenWhen: (previous, current) =>
          previous.cartLoading &&
          !current.cartLoading &&
          current.errorMessage == null,
      listener: (context, state) {
        sl<CartSummaryCubit>().refresh();
      },
      child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          final product = state.product;
          final int itemCount = product?.itemCount ?? 0;
          final double total = (product?.itemTotalCount ?? 0).toDouble();
          final double unitPrice = (product?.sellingPrice ?? 0).toDouble();
          final bool inCart = itemCount > 0;
          final bool outOfStock =
              product != null && (product.stockQuantity ?? 0) <= 0;
          final double controlHeight = math.max(context.hp(6.2), 50);

          return Container(
            decoration: BoxDecoration(
              color: context.appTheme.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(context.radius(24)),
              ),
              border: Border(
                top: BorderSide(
                  color: context.appTheme.border.withValues(alpha: 0.6),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(1.4),
                  context.wp(4),
                  context.hp(1.4),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inCart
                              ? 'Total for $itemCount ${itemCount == 1 ? 'item' : 'items'}'
                              : 'Price per unit',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: context.hp(0.4)),
                        Text(
                          _money(inCart ? total : unitPrice),
                          style: TextStyle(
                            fontSize: context.sp(20),
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: context.wp(4)),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 140),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: inCart
                            ? _Stepper(
                                key: const ValueKey('stepper'),
                                height: controlHeight,
                                itemCount: itemCount,
                                stockQuantity: product?.stockQuantity ?? 0,
                                loading: state.cartLoading,
                              )
                            : outOfStock
                            ? _OutOfStockButton(
                                key: const ValueKey('oos'),
                                height: controlHeight,
                              )
                            : _AddButton(
                                key: const ValueKey('add'),
                                height: controlHeight,
                                loading: state.cartLoading,
                              ),
                      ),
                    ),
                    SizedBox(width: context.wp(3)),
                    PressableScale(
                      onTap: () async {
                        if (!await requireAccount(context) ||
                            !context.mounted) {
                          return;
                        }
                        await context.push(AppRoutes.cart, extra: true);

                        if (context.mounted) {
                          context.read<ProductDetailsBloc>().add(
                            ProductDetailsLoaded(productId),
                          );
                        }
                      },
                      child: Container(
                        width: controlHeight,
                        height: controlHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.appTheme.background,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.appTheme.border.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                        child: AppCartButton(key: cartKey),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final double height;
  final bool loading;

  const _AddButton({super.key, required this.height, required this.loading});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: loading
          ? null
          : () {
              HapticFeedback.lightImpact();
              context.read<ProductDetailsBloc>().add(
                const ProductAddToCartPressed(),
              );
            },
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.appTheme.primary,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.primary.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: loading
            ? SizedBox(
                width: context.sp(20),
                height: context.sp(20),
                child: const CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: context.sp(20),
                    color: Colors.white,
                  ),
                  SizedBox(width: context.wp(2)),
                  Text(
                    'Add to cart',
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final double height;
  final int itemCount;
  final int stockQuantity;
  final bool loading;

  const _Stepper({
    super.key,
    required this.height,
    required this.itemCount,
    required this.stockQuantity,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final bool canDecrement = itemCount > 0 && !loading;
    final bool canIncrement = !loading;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(
          color: context.appTheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          _StepButton(
            size: height,
            icon: Icons.remove_rounded,
            enabled: canDecrement,
            onTap: () {
              HapticFeedback.selectionClick();
              context.read<ProductDetailsBloc>().add(
                ProductQuantityChanged(quantity: itemCount - 1),
              );
            },
          ),
          Expanded(
            child: Center(
              child: Opacity(
                opacity: loading ? 0.45 : 1,
                child: Text(
                  '$itemCount',
                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          _StepButton(
            size: height,
            icon: Icons.add_rounded,
            enabled: canIncrement && itemCount < stockQuantity,
            onTap: () {
              if (loading) {
                return;
              }

              if (itemCount >= stockQuantity) {
                AppToast.info(
                  context,
                  'Only $stockQuantity units are available right now.',
                );
                return;
              }

              HapticFeedback.selectionClick();
              context.read<ProductDetailsBloc>().add(
                ProductQuantityChanged(quantity: itemCount + 1),
              );
            },
            alwaysTappable: true,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final double size;
  final IconData icon;
  final bool enabled;
  final bool alwaysTappable;
  final VoidCallback onTap;

  const _StepButton({
    required this.size,
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.alwaysTappable = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: (enabled || alwaysTappable) ? onTap : null,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: context.sp(22),
          color: enabled
              ? context.appTheme.primary
              : context.appTheme.disabledText,
        ),
      ),
    );
  }
}

class _OutOfStockButton extends StatelessWidget {
  final double height;

  const _OutOfStockButton({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.appTheme.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.remove_shopping_cart_outlined,
            size: context.sp(19),
            color: context.appTheme.textSecondary,
          ),
          SizedBox(width: context.wp(2)),
          Text(
            'Out of stock',
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}