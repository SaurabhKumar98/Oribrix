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

  const SimilarProductsSection({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: _buildHeader(context),
        ),
        SizedBox(height: context.hp(1.5)),
        _buildProducts(context),
      ],
    );
  }

  Widget _buildProducts(BuildContext context) {
    return SizedBox(
      height: context.hp(25),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
        itemCount: products.length,
        separatorBuilder: (_, __) {
          return SizedBox(width: context.wp(3));
        },
        itemBuilder: (context, index) {
          final product = products[index];

          return AspectRatio(
            aspectRatio: 0.5,
            child: BlocProvider<QuantitySelectorBloc>(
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
                    return SimilarProductCard(
                      product: product,
                      itemCount: quantityState.itemCount,
                      isQuantityLoading: quantityState.isLoading,
                      onTap: () {
                        quantityContext.read<QuantitySelectorBloc>().add(
                          QuantityAddPressed(productId: product.productId),
                        );
                      },
                      onIncrement: () {
                        quantityContext.read<QuantitySelectorBloc>().add(
                          QuantityIncrementPressed(
                            productId: product.productId,
                            currentQuantity: quantityState.itemCount,
                          ),
                        );
                      },
                      onDecrement: () {
                        quantityContext.read<QuantitySelectorBloc>().add(
                          QuantityDecrementPressed(
                            productId: product.productId,
                            currentQuantity: quantityState.itemCount,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Similar Products',
          style: TextStyle(
            fontSize: context.sp(15),
            color: context.appTheme.textPrimary.withValues(alpha: .85),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: context.hp(0.3)),
        Text(
          'You may also like these products',
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class SimilarProductCard extends StatelessWidget {
  final SimilarProductModel product;
  final int? itemCount;
  final bool isQuantityLoading;
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const SimilarProductCard({
    super.key,
    required this.product,
    required this.itemCount,
    required this.isQuantityLoading,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final rating = double.tryParse(product.rating) ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(context.radius(18)),
      onTap: () async {
        await context.push(
          AppRoutes.productDetails,
          extra: {'productId': product.productId},
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                height: context.hp(13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(context.radius(10)),
                  boxShadow: [
                    BoxShadow(
                      color: context.appTheme.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: AppCachedImage(
                  imageUrl: product.thumbnail,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                right: context.wp(1),
                bottom: context.hp(0.5),
                child: AppAddButton(
                  itemCount: itemCount ?? 0,
                  stockQuantity: product.stockQuantity,
                  onTap: onTap,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(1)),
          Row(
            children: [
              if (rating > 0) ...[
                Icon(
                  Icons.star_rounded,
                  size: context.sp(14),
                  color: context.appTheme.warning,
                ),
                SizedBox(width: context.wp(0.8)),
                Text(
                  rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: context.sp(10.5),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                SizedBox(width: context.wp(2)),
              ],
              Icon(
                Icons.verified_rounded,
                size: context.sp(14),
                color: context.appTheme.primary,
              ),
              SizedBox(width: context.wp(0.8)),
              Expanded(
                child: Text(
                  product.brandName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(10),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(0.7)),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(10),
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: context.appTheme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.4)),
          '₹${product.sellingPrice.toStringAsFixed(0)}'.length > 4
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${product.sellingPrice.toStringAsFixed(0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15.5),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.primary,
                      ),
                    ),
                    if (product.mrp != product.sellingPrice)
                      Text(
                        '₹${product.mrp.toStringAsFixed(0)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: context.appTheme.textSecondary,
                        ),
                      ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        '₹${product.sellingPrice.toStringAsFixed(0)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(15.5),
                          fontWeight: FontWeight.bold,
                          color: context.appTheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(width: context.wp(2)),
                    Flexible(
                      child: Text(
                        '₹${product.mrp.toStringAsFixed(0)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: context.appTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
