import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_add_button.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class SimilarProductsSection extends StatelessWidget {
  final List<SimilarProductModel> products;
  final String title;
  final VoidCallback? onSeeAll;

  const SimilarProductsSection({
    super.key,
    required this.products,
    this.title = 'People also bought',
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: theme.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: context.wp(1)),
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
          ),
          SizedBox(height: context.hp(1.4)),
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = context.wp(2.5);
              final width = (constraints.maxWidth - gap * 2) / 3;

              return Wrap(
                spacing: gap,
                runSpacing: context.hp(1.8),
                children: [
                  for (final product in products)
                    SizedBox(
                      width: width,
                      child: _QuantityScope(product: product),
                    ),
                ],
              );
            },
          ),
          if (onSeeAll != null) ...[
            SizedBox(height: context.hp(1.4)),
            InkWell(
              borderRadius: BorderRadius.circular(context.radius(12)),
              onTap: onSeeAll,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: context.hp(1.1)),
                decoration: BoxDecoration(
                  color: theme.background,
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'See all products',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        color: theme.textPrimary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: context.sp(18),
                      color: theme.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuantityScope extends StatelessWidget {
  final SimilarProductModel product;

  const _QuantityScope({required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuantitySelectorBloc>(
      create: (_) => sl<QuantitySelectorBloc>()
        ..add(
          QuantityInitialized(
            productId: product.productId,
            quantity: product.itemCount,
          ),
        ),
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) =>
            previous.isLoading &&
            !current.isLoading &&
            current.errorMessage == null,
        listener: (context, state) {
          sl<CartSummaryCubit>().refresh();
        },
        child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
          builder: (quantityContext, quantityState) {
            final bloc = quantityContext.read<QuantitySelectorBloc>();

            return SimilarProductCard(
              product: product,
              itemCount: quantityState.itemCount,
              onAdd: () => bloc.add(
                QuantityAddPressed(productId: product.productId),
              ),
              onIncrement: () => bloc.add(
                QuantityIncrementPressed(
                  productId: product.productId,
                  currentQuantity: quantityState.itemCount,
                ),
              ),
              onDecrement: () => bloc.add(
                QuantityDecrementPressed(
                  productId: product.productId,
                  currentQuantity: quantityState.itemCount,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class SimilarProductCard extends StatelessWidget {
  final SimilarProductModel product;
  final int? itemCount;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const SimilarProductCard({
    super.key,
    required this.product,
    required this.itemCount,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final rating = double.tryParse(product.rating) ?? 0;
    final mrp = product.mrp;
    final selling = product.sellingPrice;
    final hasDiscount = mrp > selling && mrp > 0;
    final discount = hasDiscount ? ((mrp - selling) / mrp * 100).round() : 0;
    final nameSize = context.sp(11.5);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(
          AppRoutes.productDetails,
          extra: {'productId': product.productId},
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: theme.background,
                      borderRadius: BorderRadius.circular(context.radius(12)),
                      border: Border.all(
                        color: theme.border.withValues(alpha: 0.6),
                      ),
                    ),
                    child: AppCachedImage(
                      imageUrl: product.thumbnail,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (product.stockQuantity > 0)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: AppAddButton(
                      itemCount: itemCount ?? 0,
                      stockQuantity: product.stockQuantity,
                      onTap: onAdd,
                      onIncrement: onIncrement,
                      onDecrement: onDecrement,
                    ),
                  )
                else
                  Positioned.fill(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(context.radius(12)),
                      ),
                      child: Text(
                        'Out of stock',
                        style: TextStyle(
                          fontSize: context.sp(10),
                          fontWeight: FontWeight.w700,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: context.hp(0.8)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${selling.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              if (hasDiscount) ...[
                SizedBox(width: context.wp(1)),
                Flexible(
                  child: Text(
                    '₹${mrp.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(10),
                      color: theme.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (hasDiscount)
            Text(
              '$discount% OFF on MRP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10),
                fontWeight: FontWeight.w700,
                color: theme.primary,
              ),
            ),
          SizedBox(height: context.hp(0.3)),
          SizedBox(
            height: nameSize * 1.25 * 2,
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: nameSize,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ),
          if (rating > 0)
            Padding(
              padding: EdgeInsets.only(top: context.hp(0.3)),
              child: Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: context.sp(13),
                    color: theme.warning,
                  ),
                  SizedBox(width: context.wp(0.6)),
                  Text(
                    rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: context.sp(10.5),
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}