import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductDetailsBulkQuantitySelector extends StatelessWidget {
  final int bulkCount;

  const ProductDetailsBulkQuantitySelector({
    super.key,
    required this.bulkCount,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final itemCount = state.itemCount;

        final bulkStep = state.product?.bulkPricing.isNotEmpty == true
            ? bulkCount
            : 25;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(3),
            vertical: context.hp(.5),
          ),
          decoration: BoxDecoration(
            color: itemCount == 0
                ? Colors.transparent
                : context.appTheme.border.withValues(alpha: 0.8),
            border: itemCount != 0
                ? Border.all(color: context.appTheme.border)
                : null,
            borderRadius: BorderRadius.circular(context.radius(10)),
          ),
          child: state.cartLoading
              ? SizedBox(
                  width: context.wp(34),
                  height: context.hp(4),
                  child: Center(
                    child: SizedBox(
                      width: context.wp(5),
                      height: context.wp(5),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.appTheme.primary,
                      ),
                    ),
                  ),
                )
              : itemCount == 0
              ? InkWell(
                  onTap: () {
                    context.read<ProductDetailsBloc>().add(
                      ProductQuantityChanged(quantity: bulkStep),
                    );
                  },
                  borderRadius: BorderRadius.circular(context.radius(8)),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.appTheme.primary,
                      borderRadius: BorderRadius.circular(context.radius(8)),
                    ),
                    child: Text(
                      "Add to Cart",
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionButton(
                      context,
                      text: "-$bulkStep",
                      enabled: itemCount >= bulkStep,
                      onTap: () {
                        context.read<ProductDetailsBloc>().add(
                          ProductQuantityChanged(
                            quantity: itemCount - bulkStep,
                          ),
                        );
                      },
                    ),

                    SizedBox(width: context.wp(3)),

                    SizedBox(
                      child: Center(
                        child: Text(
                          "$itemCount",
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: context.wp(3)),

                    _actionButton(
                      context,
                      text: "+$bulkStep",
                      enabled: true,
                      onTap: () {
                        context.read<ProductDetailsBloc>().add(
                          ProductQuantityChanged(
                            quantity: itemCount + bulkStep,
                          ),
                        );
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String text,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(1),
          vertical: context.hp(.5),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w700,
            color: enabled
                ? context.appTheme.primary
                : context.appTheme.disabledText,
          ),
        ),
      ),
    );
  }
}
