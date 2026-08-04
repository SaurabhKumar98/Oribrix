import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class BulkQuantitySelector extends StatelessWidget {
  const BulkQuantitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final itemCount = state.itemCount;

        final bulkStep = state.product?.bulkPricing.isNotEmpty == true
            ? state.product!.bulkPricing.first.minQty
            : 25;

        // final stock = state.product?.inventory.isNotEmpty == true
        //     ? state.product!.inventory.first.stock
        //     : 999999;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(.9),
          ),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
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
                      width: context.wp(12),
                      child: Center(
                        child: Text(
                          "$itemCount",
                          style: TextStyle(
                            fontSize: context.sp(18),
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
                      // enabled: itemCount + bulkStep <= stock,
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
          horizontal: context.wp(2),
          vertical: context.hp(.5),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: context.sp(13),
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
