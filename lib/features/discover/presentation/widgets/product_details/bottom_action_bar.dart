import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/animated_cart_fly.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class BottomActionBar extends StatelessWidget {
  final GlobalKey<AppCartButtonState> cartKey;

  const BottomActionBar({super.key, required this.cartKey});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final cartCount = state.product?.cartCount ?? 0;

        return Container(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1),
            context.wp(4),
            context.hp(1),
          ),
          child: Row(
            children: [
              Expanded(
                child: cartCount > 0
                    ? _buildQuantityStepper(context, state)
                    : AnimatedCartFly(
                        cartKey: cartKey,
                        flyingWidget: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            image: const DecorationImage(
                              image: AssetImage("assets/images/cement.png"),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        child: InkWell(
                          onTap: state.cartLoading
                              ? null
                              : () {
                                  context.read<ProductDetailsBloc>().add(
                                    const ProductAddToCartPressed(),
                                  );
                                },
                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                          child: Container(
                            height: context.hp(5),
                            decoration: BoxDecoration(
                              color: context.appTheme.white,
                              borderRadius: BorderRadius.circular(
                                context.radius(40),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.appTheme.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  offset: const Offset(0, 4),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Center(
                              child: state.cartLoading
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
                                        fontSize: context.sp(16),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: InkWell(
                  onTap: () {
                    context.push(AppRoutes.dashboard, extra: 2);
                  },
                  child: Container(
                    height: context.hp(5),
                    decoration: BoxDecoration(
                      color: context.appTheme.primary,
                      borderRadius: BorderRadius.circular(context.radius(40)),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.black.withValues(alpha: 0.3),
                          offset: const Offset(0, 4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'View cart',
                        style: TextStyle(
                          fontSize: context.sp(16),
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

 Widget _buildQuantityStepper(
  BuildContext context,
  ProductDetailsState state,
) {
  final cartCount = state.product?.cartCount ?? 0;

  return Container(
    height: context.hp(5),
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
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(context.radius(40)),
            onTap: state.cartLoading
                ? null
                : () {
                    if (cartCount > 1) {
                      context.read<ProductDetailsBloc>().add(
                        ProductQuantityChanged(cartCount - 1),
                      );
                    }
                  },
            child: Icon(
              Icons.remove,
              color: context.appTheme.primary,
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
                '$cartCount',
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.bold,
                ),
              ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(context.radius(40)),
            onTap: state.cartLoading
                ? null
                : () {
                    context.read<ProductDetailsBloc>().add(
                      ProductQuantityChanged(cartCount + 1),
                    );
                  },
            child: Icon(
              Icons.add,
              color: context.appTheme.primary,
            ),
          ),
        ),
      ],
    ),
  );
}
}
