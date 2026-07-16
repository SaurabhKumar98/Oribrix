import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final cartCount = state.product?.cartCount ?? 0;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(2),
            vertical: context.hp(0.8),
          ),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(
              context.radius(30),
            ),
          ),
          child: state.cartLoading
              ? SizedBox(
                  width: context.wp(18),
                  child: Center(
                    child: SizedBox(
                      width: context.wp(4),
                      height: context.wp(4),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.appTheme.primary,
                      ),
                    ),
                  ),
                )
              : Row(
                  children: [
                    GestureDetector(
                      onTap: cartCount > 1
                          ? () {
                              context.read<ProductDetailsBloc>().add(
                                    ProductQuantityChanged(
                                      cartCount - 1,
                                    ),
                                  );
                            }
                          : null,
                      child: Icon(
                        Icons.remove,
                        size: context.sp(20),
                        color: cartCount > 1
                            ? context.appTheme.textPrimary
                            : context.appTheme.disabledText,
                      ),
                    ),
                    SizedBox(width: context.wp(5)),
                    Text(
                      '$cartCount',
                      style: TextStyle(
                        fontSize: context.sp(17),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: context.wp(5)),
                    GestureDetector(
                      onTap: () {
                        context.read<ProductDetailsBloc>().add(
                              ProductQuantityChanged(
                                cartCount + 1,
                              ),
                            );
                      },
                      child: Icon(
                        Icons.add,
                        size: context.sp(20),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}