import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class BulkPricingSection extends StatelessWidget {
  const BulkPricingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final bulkPricing = state.product?.bulkPricing ?? [];
        final itemCount = state.product?.itemCount ?? 0;

        if (bulkPricing.isEmpty) {
          return SizedBox();
          // return Container(

          //   padding: EdgeInsets.all(context.wp(4)),
          //   decoration: BoxDecoration(
          //     color: context.appTheme.white,
          //     borderRadius: BorderRadius.circular(context.radius(22)),
          //     boxShadow: [
          //       BoxShadow(
          //         color: context.appTheme.black.withValues(alpha: .06),
          //         blurRadius: 10,
          //         offset: const Offset(0, 4),
          //       ),
          //     ],
          //   ),
          //   child: Row(
          //     children: [
          //       Container(
          //         padding: const EdgeInsets.all(10),
          //         decoration: BoxDecoration(
          //           color: context.appTheme.primary.withValues(alpha: .1),
          //           shape: BoxShape.circle,
          //         ),
          //         child: Icon(
          //           Icons.inventory_2_outlined,
          //           color: context.appTheme.primary,
          //         ),
          //       ),

          //       SizedBox(width: context.wp(3)),

          //       // Expanded(
          //       //   child: Column(
          //       //     crossAxisAlignment: CrossAxisAlignment.start,
          //       //     children: [
          //       //       Text(
          //       //         "Standard Quantity",
          //       //         style: TextStyle(
          //       //           fontSize: context.sp(16),
          //       //           fontWeight: FontWeight.bold,
          //       //         ),
          //       //       ),

          //       //       SizedBox(height: context.hp(.5)),

          //       //       Text(
          //       //         "This product doesn't have bulk pricing.",
          //       //         style: TextStyle(
          //       //           fontSize: context.sp(12),
          //       //           fontWeight: FontWeight.w500,
          //       //           color: context.appTheme.textSecondary,
          //       //         ),
          //       //       ),
          //       //     ],
          //       //   ),
          //       // ),
          //     ],
          //   ),
          // );
          //
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Bulk Pricing",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: context.hp(1)),

            SizedBox(
              height: context.hp(17),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: bulkPricing.length,
                separatorBuilder: (_, __) => SizedBox(width: context.wp(3)),
                itemBuilder: (_, index) {
                  final bulk = bulkPricing[index];

                  final bool unlocked = itemCount >= bulk.minQty;
                  final int remaining = bulk.minQty - itemCount;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: context.wp(46),
                    padding: EdgeInsets.all(context.wp(3)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(22)),
                      border: Border.all(
                        color: context.appTheme.border,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: unlocked
                              ? Colors.green.withValues(alpha: .10)
                              : context.appTheme.primary.withValues(alpha: .08),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(2),
                            vertical: context.hp(.3),
                          ),
                          decoration: BoxDecoration(
                            color: unlocked ? Colors.green : Colors.orange,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                unlocked
                                    ? Icons.lock_open_rounded
                                    : Icons.lock_outline_rounded,
                                size: context.sp(12),
                                color: Colors.white,
                              ),
                              unlocked
                                  ? SizedBox(width: context.wp(1))
                                  : SizedBox(),
                              Text(
                                unlocked ? "BULK UNLOCKED" : "",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: context.sp(10),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        Text(
                          "Add ${bulk.minQty}+ Units",
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: context.hp(.2)),

                        Text(
                          "₹${bulk.price.toStringAsFixed(0)} / Unit",
                          style: TextStyle(
                            fontSize: context.sp(20),
                            fontWeight: FontWeight.bold,
                            color: unlocked ? Colors.green : Colors.grey,
                          ),
                        ),

                        SizedBox(height: context.hp(.7)),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: unlocked
                              ? Row(
                                  key: const ValueKey("unlocked"),
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: context.sp(18),
                                    ),
                                    SizedBox(width: context.wp(1.5)),
                                    Expanded(
                                      child: Text(
                                        "Bulk pricing unlocked!",
                                        style: TextStyle(
                                          fontSize: context.sp(11),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  key: ValueKey(remaining),
                                  children: [
                                    Icon(
                                      Icons.shopping_cart_outlined,
                                      color: context.appTheme.primary,
                                      size: context.sp(18),
                                    ),
                                    SizedBox(width: context.wp(1.5)),
                                    Expanded(
                                      child: Text(
                                        remaining > 0
                                            ? "Add $remaining more item${remaining > 1 ? "s" : ""} to unlock"
                                            : "Add to cart",
                                        style: TextStyle(
                                          fontSize: context.sp(11),
                                          fontWeight: FontWeight.w600,
                                          color: context.appTheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
