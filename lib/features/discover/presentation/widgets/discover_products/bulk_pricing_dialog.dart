import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

void showBulkPricingDialog(
  BuildContext context,
  DiscoverProductModel product, {
  required QuantitySelectorBloc quantitySelectorBloc,
}) {
  final dialogBloc = sl<QuantitySelectorBloc>()
    ..add(
      QuantityInitialized(
        productId: product.productId,
        quantity: quantitySelectorBloc.state.itemCount,
      ),
    );

  showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) {
      return BlocProvider.value(
        value: dialogBloc,
        child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
          listenWhen: (previous, current) =>
              previous.isLoading &&
              !current.isLoading &&
              current.errorMessage == null,
          listener: (dialogContext, state) {
            if (context.mounted) {
              context.read<CartSummaryCubit>().refresh();
            }
          },
          child: _BulkPricingDialog(product: product),
        ),
      );
    },
  ).then((_) {
    final finalCount = dialogBloc.state.itemCount;

    if (!quantitySelectorBloc.isClosed &&
        finalCount != quantitySelectorBloc.state.itemCount) {
      quantitySelectorBloc.add(
        QuantityInitialized(productId: product.productId, quantity: finalCount),
      );
    }

    dialogBloc.close();
  });
}

class _BulkPricingDialog extends StatelessWidget {
  final DiscoverProductModel product;

  const _BulkPricingDialog({required this.product});

  @override
  Widget build(BuildContext context) {
    final double selling = (double.tryParse(product.sellingPrice.toString()) ?? 0.0);

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(6),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(5),
              context.hp(2),
              context.wp(4),
              context.hp(1.6),
            ),
            child: Row(
              children: [
                Container(
                  width: context.wp(15),
                  height: context.wp(15),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: context.appTheme.background,
                    borderRadius: BorderRadius.circular(context.radius(14)),
                    border: Border.all(
                      color: context.appTheme.border.withValues(alpha: 0.7),
                    ),
                  ),
                  child: AppCachedImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(14),
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.4)),
                      Text(
                        'Regular price ₹${selling.toStringAsFixed(selling % 1 == 0 ? 0 : 2)}',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.wp(2)),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: context.wp(9),
                    height: context.wp(9),
                    decoration: BoxDecoration(
                      color: context.appTheme.background,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.appTheme.border.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: context.sp(18),
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: context.appTheme.border.withValues(alpha: 0.6),
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(2),
                context.wp(5),
                context.hp(3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProductSectionTitle(
                    title: 'Bulk pricing',
                    subtitle: 'Buy more, pay less per unit',
                  ),
                  SizedBox(height: context.hp(1.6)),
                  for (int i = 0; i < product.bulkPricing.length; i++) ...[
                    if (i != 0) SizedBox(height: context.hp(1.2)),
                    _TierRow(product: product, bulk: product.bulkPricing[i]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  final DiscoverProductModel product;
  final dynamic bulk;

  const _TierRow({required this.product, required this.bulk});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
      builder: (context, state) {
        final int itemCount = state.itemCount;
        final int minQty = bulk.minQty as int;
        final double price = (double.tryParse(bulk.price.toString()) ?? 0.0);
        final double selling = (double.tryParse(product.sellingPrice.toString()) ?? 0.0);
        final double saving = selling - price;

        int? appliedMinQty;
        for (final b in product.bulkPricing) {
          if (itemCount >= b.minQty &&
              (appliedMinQty == null || b.minQty > appliedMinQty)) {
            appliedMinQty = b.minQty;
          }
        }

        final bool unlocked = minQty == appliedMinQty;
        final bool superseded = !unlocked && itemCount >= minQty;
        final bool isActive = unlocked && itemCount % minQty == 0;
        final int remaining = minQty - itemCount;

        final String status = unlocked
            ? 'Bulk price applied'
            : superseded
            ? 'Better tier applied'
            : 'Add $remaining more to unlock';

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.all(context.wp(3.5)),
          decoration: BoxDecoration(
            color: unlocked
                ? kProductSuccess.withValues(alpha: 0.06)
                : context.appTheme.background,
            borderRadius: BorderRadius.circular(context.radius(18)),
            border: Border.all(
              color: unlocked
                  ? kProductSuccess.withValues(alpha: 0.55)
                  : context.appTheme.border.withValues(alpha: 0.8),
              width: unlocked ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.4),
                        vertical: context.hp(0.4),
                      ),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? kProductSuccess
                            : context.appTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          context.radius(30),
                        ),
                      ),
                      child: Text(
                        'Buy $minQty or more',
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? Colors.white
                              : context.appTheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: context.hp(1)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '₹${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}',
                          style: TextStyle(
                            fontSize: context.sp(22),
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                        SizedBox(width: context.wp(1)),
                        Text(
                          'per unit',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (saving > 0)
                      Padding(
                        padding: EdgeInsets.only(top: context.hp(0.3)),
                        child: Text(
                          'Save ₹${saving.toStringAsFixed(saving % 1 == 0 ? 0 : 2)} per unit',
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            fontWeight: FontWeight.w700,
                            color: kProductSuccess,
                          ),
                        ),
                      ),
                    SizedBox(height: context.hp(0.4)),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w500,
                        color: unlocked
                            ? kProductSuccess
                            : context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(3)),
              SizedBox(
                width: context.wp(32),
                child: BulkQuantitySelector(
                  productId: product.productId,
                  bulkCount: minQty,
                  stockQuantity: product.stockQuantity,
                  isActive: isActive,
                  bulkPricing: product.bulkPricing,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class BulkQuantitySelector extends StatefulWidget {
  final String productId;
  final int bulkCount;
  final int stockQuantity;
  final bool isActive;
  final List<dynamic> bulkPricing;

  const BulkQuantitySelector({
    super.key,
    required this.productId,
    required this.bulkCount,
    required this.stockQuantity,
    required this.isActive,
    required this.bulkPricing,
  });

  @override
  State<BulkQuantitySelector> createState() => _BulkQuantitySelectorState();
}

class _BulkQuantitySelectorState extends State<BulkQuantitySelector> {
  bool _isTapped = false;

  void _changeQuantity(BuildContext context, int quantity) {
    final bloc = context.read<QuantitySelectorBloc>();

    if (bloc.state.isLoading) {
      return;
    }

    setState(() {
      _isTapped = true;
    });

    bloc.add(QuantityChanged(productId: widget.productId, quantity: quantity));
  }

  @override
  Widget build(BuildContext context) {
    final bulkCount = widget.bulkCount;
    final stockQuantity = widget.stockQuantity;
    final double height = math.max(context.hp(5), 42);

    return BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
      listenWhen: (previous, current) =>
          previous.isLoading && !current.isLoading,
      listener: (context, state) {
        if (_isTapped) {
          setState(() {
            _isTapped = false;
          });
        }
      },
      child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
        builder: (context, state) {
          final itemCount = state.itemCount;
          final isLoading = state.isLoading && _isTapped;
          final bulkStep = bulkCount;

          final bool showStepper = widget.isActive && itemCount > 0;

          int? nextTier;
          for (final b in widget.bulkPricing) {
            final int minQty = b.minQty as int;
            if (minQty > bulkStep && (nextTier == null || minQty < nextTier)) {
              nextTier = minQty;
            }
          }

          final bool reachesNextTier =
              nextTier != null && itemCount + bulkStep >= nextTier;

          final canAddInitial = stockQuantity >= bulkStep;
          final canIncrement =
              itemCount + bulkStep <= stockQuantity && !reachesNextTier;
          final canDecrement = itemCount >= bulkStep;

          if (isLoading) {
            return Container(
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: SizedBox(
                width: context.sp(18),
                height: context.sp(18),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.appTheme.primary,
                ),
              ),
            );
          }

          if (!showStepper) {
            return PressableScale(
              onTap: canAddInitial
                  ? () {
                      _changeQuantity(context, bulkStep);
                    }
                  : () {
                      AppToast.info(
                        context,
                        'Only $stockQuantity units are available right now.',
                      );
                    },
              child: Container(
                height: height,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: canAddInitial
                      ? context.appTheme.primary
                      : context.appTheme.disabledText,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                child: Text(
                  'Add $bulkStep',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          }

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
                _actionButton(
                  context,
                  text: '-$bulkStep',
                  enabled: canDecrement,
                  onTap: () {
                    _changeQuantity(
                      context,
                      (itemCount - bulkStep).clamp(0, itemCount),
                    );
                  },
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$itemCount',
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w800,
                        color: context.appTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                _actionButton(
                  context,
                  text: '+$bulkStep',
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
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: context.wp(2.6)),
        height: double.infinity,
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: context.sp(12),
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