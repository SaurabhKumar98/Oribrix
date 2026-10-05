import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/horizontal_pagination.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/best_sellers/best_seller_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class BestSellersSection extends StatefulWidget {
  const BestSellersSection({super.key});

  @override
  State<BestSellersSection> createState() => _BestSellersSectionState();
}

class _BestSellersSectionState extends State<BestSellersSection> {
  late final HorizontalPagination _pagination;

  @override
  void initState() {
    super.initState();

    _pagination = HorizontalPagination(
      onLoadMore: () {
        context.read<HomeBloc>().add(const BestSellersLoadMore());
      },
    );
  }

  @override
  void dispose() {
    _pagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) {
        return previous.bestSellers != current.bestSellers ||
            previous.isPaginationLoading != current.isPaginationLoading;
      },
      builder: (context, state) {
        final products = state.bestSellers ?? [];

        if (products.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
              child: homeSectionTitlewithSubtitle(
                context,
                "Best Sellers",
                'Most popular products',
              ),
            ),

            _buildProducts(context, state, products),
          ],
        );
      },
    );
  }

  Widget _buildProducts(BuildContext context, HomeState state, List products) {
    return SizedBox(
      height: context.hp(25),
      child: ListView.separated(
        controller: _pagination.controller,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(top: context.hp(1)),
        itemCount: products.length + (state.isPaginationLoading ? 1 : 0),
        separatorBuilder: (_, __) {
          return SizedBox(width: context.wp(3));
        },
        itemBuilder: (context, index) {
          if (index >= products.length) {
            return _buildPaginationLoader(context);
          }

          final isFirst = index == 0;
          final isLast = index == products.length - 1;

          final product = products[index];

          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? context.wp(3.5) : 0,
              right: isLast ? context.wp(3.5) : 0,
            ),
            child: AspectRatio(
              aspectRatio: 0.5,
              child: BlocProvider<QuantitySelectorBloc>(
                key: ValueKey('${product.productId}_${product.itemCount}'),
                create: (_) => sl<QuantitySelectorBloc>()
                  ..add(
                    QuantityInitialized(
                      productId: product.productId,
                      quantity: product.itemCount,
                    ),
                  ),
                child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
                  builder: (quantityContext, quantityState) {
                    return BestSellerCard(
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

  Widget _buildPaginationLoader(BuildContext context) {
    return SizedBox(
      width: context.wp(12),
      child: Center(
        child: SizedBox(
          width: context.wp(6),
          height: context.wp(6),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.appTheme.primary,
          ),
        ),
      ),
    );
  }
}
