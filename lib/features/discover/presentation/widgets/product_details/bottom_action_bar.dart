import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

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
          final itemCount = state.product?.itemCount ?? 0;

          return Container(
            padding: EdgeInsets.fromLTRB(
              context.wp(2),
              context.hp(1),
              context.wp(2),
              context.hp(1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: context.hp(5.5),
                    padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Price',
                          style: TextStyle(
                            fontSize: context.sp(10),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.white.withValues(
                              alpha: 0.75,
                            ),
                          ),
                        ),
                        SizedBox(height: context.hp(0.5)),
                        Text(
                          '₹ ${state.product?.itemTotalCount ?? 0}',
                          style: TextStyle(
                            fontSize: context.sp(18),
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: context.wp(2)),

                Expanded(
                  child: itemCount > 0
                      ? _buildQuantityStepper(context, state)
                      : _buildAddToCartButton(context, state),
                ),

                SizedBox(width: context.wp(3)),

                InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () async {
                    await context.push(AppRoutes.cart, extra: true);

                    if (context.mounted) {
                      context.read<ProductDetailsBloc>().add(
                        ProductDetailsLoaded(productId),
                      );
                    }
                  },
                  child: _FloatingActionButton(
                    child: AppCartButton(key: cartKey),
                  ),
                ),

                SizedBox(width: context.wp(3)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddToCartButton(
    BuildContext context,
    ProductDetailsState state,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(context.radius(40)),
      onTap: state.cartLoading
          ? null
          : () {
              context.read<ProductDetailsBloc>().add(
                const ProductAddToCartPressed(),
              );
            },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2),
          vertical: context.hp(1),
        ),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(40)),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.primary.withValues(alpha: 0.3),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              color: context.appTheme.primary,
              size: context.sp(20),
            ),
            SizedBox(width: context.wp(2)),
            state.cartLoading
                ? SizedBox(
                    width: context.wp(5),
                    height: context.wp(5),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.appTheme.primary,
                    ),
                  )
                : Text(
                    'Add to cart',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.black,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityStepper(
    BuildContext context,
    ProductDetailsState state,
  ) {
    final itemCount = state.product?.itemCount ?? 0;
    final stockQuantity = state.product?.stockQuantity ?? 0;

    final canIncrement = itemCount < stockQuantity;
    final canDecrement = itemCount > 0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(1),
        vertical: context.hp(0.75),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.30),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(context.radius(20)),
              onTap: state.cartLoading || !canDecrement
                  ? null
                  : () {
                      context.read<ProductDetailsBloc>().add(
                        ProductQuantityChanged(quantity: itemCount - 1),
                      );
                    },
              child: Icon(
                Icons.remove,
                color: state.cartLoading || !canDecrement
                    ? context.appTheme.disabledText
                    : context.appTheme.primary,
              ),
            ),
          ),

          state.cartLoading
              ? SizedBox(
                  width: context.wp(5),
                  height: context.wp(5),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.appTheme.primary,
                  ),
                )
              : Text(
                  '$itemCount',
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),

          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(context.radius(40)),
              onTap: state.cartLoading
                  ? null
                  : () {
                      if (!canIncrement) {
                        AppToast.info(
                          context,
                          'Only $stockQuantity units are available right now.',
                        );
                        return;
                      }

                      context.read<ProductDetailsBloc>().add(
                        ProductQuantityChanged(quantity: itemCount + 1),
                      );
                    },
              child: Icon(
                Icons.add,
                color: state.cartLoading || !canIncrement
                    ? context.appTheme.disabledText
                    : context.appTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingActionButton extends StatelessWidget {
  final Widget child;

  const _FloatingActionButton({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.hp(5),
      width: context.hp(5),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}
