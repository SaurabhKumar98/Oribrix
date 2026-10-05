import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

void showBulkPricingDialog(
  BuildContext context,
  DiscoverProductModel product, {
  required QuantitySelectorBloc quantitySelectorBloc,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) {
      return BlocProvider.value(
        value: quantitySelectorBloc,

        child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
          listenWhen: (previous, current) =>
              previous.isLoading &&
              !current.isLoading &&
              current.errorMessage == null,
          listener: (dialogContext, state) {
            context.read<CartSummaryCubit>().refresh();
          },
          child: _BulkPricingDialog(product: product),
        ),
      );
    },
  );
}

class _BulkPricingDialog extends StatelessWidget {
  final DiscoverProductModel product;

  const _BulkPricingDialog({required this.product});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(6),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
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
                context.hp(1.8),
                context.wp(4),
                context.hp(1.2),
              ),
              child: Column(
                children: [
                  Container(
                    width: context.wp(12),
                    height: context.hp(0.5),
                    decoration: BoxDecoration(
                      color: context.appTheme.border,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  SizedBox(height: context.hp(1.5)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: context.wp(10),
                        height: context.wp(10),
                        decoration: BoxDecoration(
                          color: context.appTheme.primary,
                          borderRadius: BorderRadius.circular(
                            context.radius(13),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appTheme.primary.withValues(
                                alpha: 0.20,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.local_offer_rounded,
                          color: context.appTheme.white,
                          size: context.sp(18),
                        ),
                      ),
                      SizedBox(width: context.wp(3)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bulk Pricing',
                              style: TextStyle(
                                fontSize: context.sp(16),
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.3,
                                color: context.appTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: context.hp(0.15)),
                            Text(
                              'Save more when you buy more',
                              style: TextStyle(
                                fontSize: context.sp(11),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: context.appTheme.black,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.pop(),
                          child: Padding(
                            padding: EdgeInsets.all(context.wp(2.2)),
                            child: Icon(
                              Icons.close_rounded,
                              size: context.sp(19),
                              color: context.appTheme.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: context.appTheme.border.withValues(alpha: 0.45),
            ),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  context.wp(5),
                  context.hp(1.5),
                  context.wp(5),
                  context.hp(2.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available Offers',
                                style: TextStyle(
                                  fontSize: context.sp(14),
                                  fontWeight: FontWeight.bold,
                                  color: context.appTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: context.hp(0.15)),
                              Text(
                                'Choose a quantity and unlock better pricing',
                                style: TextStyle(
                                  fontSize: context.sp(10),
                                  fontWeight: FontWeight.w500,
                                  color: context.appTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(2.3),
                            vertical: context.hp(0.5),
                          ),
                          decoration: BoxDecoration(
                            color: context.appTheme.primary.withValues(
                              alpha: 0.07,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${product.bulkPricing.length} Offers',
                            style: TextStyle(
                              fontSize: context.sp(10),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.hp(1.3)),
                    SizedBox(
                      height: context.hp(27),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: product.bulkPricing.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(width: context.wp(3)),
                        itemBuilder: (_, index) {
                          final bulk = product.bulkPricing[index];

                          return _BulkPriceCard(
                            product: product,
                            bulk: bulk,
                            index: index,
                          );
                        },
                      ),
                    ),
                    SizedBox(height: context.hp(1.8)),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(3),
                        vertical: context.hp(0.5),
                      ),
                      decoration: BoxDecoration(
                        color: context.appTheme.primary.withValues(
                          alpha: 0.045,
                        ),
                        borderRadius: BorderRadius.circular(context.radius(15)),
                        border: Border.all(
                          color: context.appTheme.primary.withValues(
                            alpha: 0.10,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: context.wp(7),
                            height: context.wp(7),
                            decoration: BoxDecoration(
                              color: context.appTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.savings_rounded,
                              color: context.appTheme.white,
                              size: context.sp(15),
                            ),
                          ),
                          SizedBox(width: context.wp(2.5)),
                          Expanded(
                            child: Text(
                              'The more you buy, the more you save.',
                              style: TextStyle(
                                fontSize: context.sp(11.5),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _BulkPriceCard extends StatelessWidget {
  final DiscoverProductModel product;
  final dynamic bulk;
  final int index;

  const _BulkPriceCard({
    required this.product,
    required this.bulk,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
      builder: (context, state) {
        final itemCount = state.itemCount;
        final isBulkUnlocked = itemCount >= bulk.minQty;

        return Container(
          width: context.wp(36),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(15)),
            border: Border.all(
              color: context.appTheme.border.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: context.appTheme.primary.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                height: context.hp(12.5),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppCachedImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                    ),

                    Positioned(
                      top: context.hp(0.8),
                      right: context.wp(1.8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.45),
                        ),
                        decoration: BoxDecoration(
                          color: isBulkUnlocked
                              ? context.appTheme.success
                              : context.appTheme.warning,
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isBulkUnlocked
                                  ? Icons.lock_open_rounded
                                  : Icons.lock_outline_rounded,
                              size: context.sp(11),
                              color: context.appTheme.white,
                            ),
                            SizedBox(width: context.wp(0.8)),
                            Text(
                              isBulkUnlocked ? 'Bulk Unlocked' : 'Bulk Locked',
                              style: TextStyle(
                                fontSize: context.sp(8.5),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(3.2),
                  context.hp(1.2),
                  context.wp(3.2),
                  context.hp(1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: context.appTheme.textPrimary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.5)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            '₹${bulk.price}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(15.5),
                              height: 1,
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.primary,
                            ),
                          ),
                        ),
                        SizedBox(width: context.wp(2)),
                        if (product.mrp != product.sellingPrice)
                          Text(
                            '₹${product.mrp}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w400,
                              color: context.appTheme.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),

                    SizedBox(height: context.hp(0.25)),

                    Text(
                      product.priceType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(9.5),
                        fontWeight: FontWeight.w400,
                        color: context.appTheme.textSecondary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.7)),

                    BulkQuantitySelector(
                      productId: product.productId,
                      bulkCount: bulk.minQty,
                      stockQuantity: product.stockQuantity,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class BulkQuantitySelector extends StatelessWidget {
  final String productId;
  final int bulkCount;
  final int stockQuantity;

  const BulkQuantitySelector({
    super.key,
    required this.productId,
    required this.bulkCount,
    required this.stockQuantity,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
      builder: (context, state) {
        final itemCount = state.itemCount;
        final isLoading = state.isLoading;
        final bulkStep = bulkCount;

        final canAddInitial = stockQuantity >= bulkStep;
        final canIncrement = itemCount + bulkStep <= stockQuantity;
        final canDecrement = itemCount >= bulkStep;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(2),
            vertical: context.hp(0.4),
          ),
          decoration: BoxDecoration(
            color: itemCount == 0
                ? Colors.transparent
                : context.appTheme.border.withValues(alpha: 0.8),
            border: itemCount != 0
                ? Border.all(color: context.appTheme.border)
                : null,
            borderRadius: BorderRadius.circular(context.radius(9)),
          ),
          child: isLoading
              ? SizedBox(
                  width: double.infinity,
                  height: context.hp(3.6),
                  child: Center(
                    child: SizedBox(
                      width: context.wp(4.5),
                      height: context.wp(4.5),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.appTheme.primary,
                      ),
                    ),
                  ),
                )
              : itemCount == 0
              ? InkWell(
                  onTap: canAddInitial
                      ? () {
                          context.read<QuantitySelectorBloc>().add(
                            QuantityChanged(
                              productId: productId,
                              quantity: bulkStep,
                            ),
                          );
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
                    padding: EdgeInsets.symmetric(vertical: context.hp(0.8)),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: canAddInitial
                          ? context.appTheme.primary
                          : context.appTheme.disabledText,
                      borderRadius: BorderRadius.circular(context.radius(8)),
                    ),
                    child: Text(
                      'Add to Cart',
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _actionButton(
                      context,
                      text: '-$bulkStep',
                      enabled: canDecrement,
                      onTap: () {
                        context.read<QuantitySelectorBloc>().add(
                          QuantityChanged(
                            productId: productId,
                            quantity: (itemCount - bulkStep).clamp(
                              0,
                              itemCount,
                            ),
                          ),
                        );
                      },
                    ),

                    Expanded(
                      child: Center(
                        child: Text(
                          '$itemCount',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.bold,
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
                        if (itemCount + bulkStep > stockQuantity) {
                          AppToast.info(
                            context,
                            'Only $stockQuantity units are available right now.',
                          );
                          return;
                        }

                        context.read<QuantitySelectorBloc>().add(
                          QuantityChanged(
                            productId: productId,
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
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(0.8),
          vertical: context.hp(0.4),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: context.sp(10),
            fontWeight: FontWeight.w500,
            color: enabled
                ? context.appTheme.primary
                : context.appTheme.disabledText,
          ),
        ),
      ),
    );
  }
}
