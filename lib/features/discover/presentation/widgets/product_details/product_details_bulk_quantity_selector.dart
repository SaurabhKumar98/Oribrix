import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductDetailsBulkQuantitySelector extends StatefulWidget {
  final int bulkCount;
  final bool isActive;
  final VoidCallback onActivate;

  const ProductDetailsBulkQuantitySelector({
    super.key,
    required this.bulkCount,
    required this.isActive,
    required this.onActivate,
  });

  @override
  State<ProductDetailsBulkQuantitySelector> createState() =>
      _ProductDetailsBulkQuantitySelectorState();
}

class _ProductDetailsBulkQuantitySelectorState
    extends State<ProductDetailsBulkQuantitySelector> {
  bool _isTapped = false;

  int get bulkCount => widget.bulkCount;

  void _changeQuantity(BuildContext context, int quantity) {
    final bloc = context.read<ProductDetailsBloc>();

    if (bloc.state.cartLoading) {
      return;
    }

    widget.onActivate();

    setState(() {
      _isTapped = true;
    });

    bloc.add(ProductQuantityChanged(quantity: quantity));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductDetailsBloc, ProductDetailsState>(
      listenWhen: (previous, current) =>
          previous.cartLoading && !current.cartLoading,
      listener: (context, state) {
        if (_isTapped) {
          setState(() {
            _isTapped = false;
          });
        }
      },
      child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          final itemCount = state.itemCount;
          final stockQuantity = state.product?.stockQuantity ?? 0;

          final bulkStep = state.product?.bulkPricing.isNotEmpty == true
              ? bulkCount
              : 25;

          final bool showStepper = widget.isActive && itemCount > 0;

          int? nextTier;
          for (final b in state.product?.bulkPricing ?? []) {
            if (b.minQty > bulkStep &&
                (nextTier == null || b.minQty < nextTier)) {
              nextTier = b.minQty;
            }
          }

          final bool reachesNextTier =
              nextTier != null && itemCount + bulkStep >= nextTier;

          final canIncrement =
              itemCount + bulkStep <= stockQuantity && !reachesNextTier;

          final canDecrement = itemCount >= bulkStep;

          return Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(.5),
            ),
            decoration: BoxDecoration(
              color: !showStepper
                  ? Colors.transparent
                  : context.appTheme.border.withValues(alpha: 0.8),
              border: showStepper
                  ? Border.all(color: context.appTheme.border)
                  : null,
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            child: state.cartLoading && _isTapped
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
                : !showStepper
                ? InkWell(
                    onTap: stockQuantity >= bulkStep
                        ? () {
                            _changeQuantity(context, bulkStep);
                          }
                        : () {
                            AppToast.info(
                              context,
                              'Only $stockQuantity units are available right now.',
                            );
                          },
                    borderRadius: BorderRadius.circular(context.radius(8)),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: stockQuantity >= bulkStep
                            ? context.appTheme.primary
                            : context.appTheme.disabledText,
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
                        enabled: canDecrement,
                        onTap: () {
                          _changeQuantity(context, itemCount - bulkStep);
                        },
                      ),

                      SizedBox(width: context.wp(1)),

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

                      SizedBox(width: context.wp(1)),

                      _actionButton(
                        context,
                        text: "+$bulkStep",
                        enabled: canIncrement,
                        onTap: () {
                          if (reachesNextTier) {
                            AppToast.info(
                              context,
                              'Use the $nextTier+ card to unlock the next bulk price.',
                            );
                            return;
                          }

                          if (itemCount + bulkStep > stockQuantity) {
                            AppToast.info(
                              context,
                              'Only $stockQuantity units are available right now.',
                            );
                            return;
                          }

                          _changeQuantity(context, itemCount + bulkStep);
                        },
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String text,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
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
