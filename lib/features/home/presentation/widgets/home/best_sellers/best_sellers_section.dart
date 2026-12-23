import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/cart/domain/utils/apply_cart_item_count.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_product_rails.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class BestSellersSection extends StatelessWidget {
  final VoidCallback? onViewAll;

  const BestSellersSection({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.bestSellers != c.bestSellers,
      builder: (context, state) {
        final List<BestSellerProduct> products = List<BestSellerProduct>.from(
          state.bestSellers ?? const [],
        );
        if (products.isEmpty) return const SizedBox.shrink();

        final theme = context.appTheme;

        return Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: context.wp(3)),
          padding: EdgeInsets.only(top: context.hp(1.4), bottom: context.hp(1.4)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.5),
                AppColors.primary.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(context.radius(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(2.4),
                              vertical: context.hp(0.35),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(
                                context.radius(20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: context.sp(12),
                                  color: AppColors.warning,
                                ),
                                SizedBox(width: context.wp(1)),
                                Text(
                                  'TRENDING NOW',
                                  style: TextStyle(
                                    fontSize: context.sp(9.5),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: context.hp(0.8)),
                          Text(
                            'Top Bestsellers',
                            style: TextStyle(
                              fontSize: context.sp(24),
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: context.hp(0.3)),
                          Text(
                            'What builders are ordering today',
                            style: TextStyle(
                              fontSize: context.sp(12),
                              height: 1.2,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onViewAll != null)
                      GestureDetector(
                        onTap: onViewAll,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(3),
                            vertical: context.hp(0.7),
                          ),
                          decoration: BoxDecoration(
                            color: theme.white,
                            borderRadius: BorderRadius.circular(
                              context.radius(20),
                            ),
                            border: Border.all(color: Colors.white),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: context.sp(11.5),
                                  fontWeight: FontWeight.w700,
                                  color: theme.navy,
                                ),
                              ),
                              SizedBox(width: context.wp(0.8)),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: context.sp(13),
                                color: theme.navy,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: context.hp(1.2)),
              _BestSellersCarousel(products: products),
            ],
          ),
        );
      },
    );
  }
}

class _BestSellersCarousel extends StatefulWidget {
  final List<BestSellerProduct> products;

  const _BestSellersCarousel({required this.products});

  @override
  State<_BestSellersCarousel> createState() => _BestSellersCarouselState();
}

class _BestSellersCarouselState extends State<_BestSellersCarousel> {
  static const Duration _interval = Duration(seconds: 3);
  static const Duration _slide = Duration(milliseconds: 500);

  late final PageController _controller;
  Timer? _timer;

  int get _count => widget.products.length;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 1 / 4);
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(covariant _BestSellersCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.products.length != widget.products.length) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    if (_count <= 1) return;
    _timer = Timer.periodic(_interval, (_) => _tick());
  }

  void _tick() {
    if (!mounted || !_controller.hasClients || !TickerMode.of(context)) return;

    final pos = _controller.position;

    if (pos.pixels >= pos.maxScrollExtent - 1) {
      _timer?.cancel();
      return;
    }

    final step = pos.viewportDimension * _controller.viewportFraction;
    _controller.animateTo(
      (pos.pixels + step).clamp(0.0, pos.maxScrollExtent),
      duration: _slide,
      curve: Curves.easeInOutCubic,
    );
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _timer?.cancel();
    } else if (n is ScrollEndNotification && _timer?.isActive != true) {
      _startAutoPlay();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.products;

    return Padding(
      padding: EdgeInsets.only(left: context.wp(2)),
      child: SizedBox(
        height: context.hp(20),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return RepaintBoundary(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
                  child: _BestSellerTile(
                    key: ValueKey('${product.productId}_${product.itemCount}'),
                    product: product,
                    rank: index + 1,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BestSellerTile extends StatefulWidget {
  final BestSellerProduct product;
  final int rank;

  const _BestSellerTile({super.key, required this.product, required this.rank});

  @override
  State<_BestSellerTile> createState() => _BestSellerTileState();
}

class _BestSellerTileState extends State<_BestSellerTile> {
  late final QuantitySelectorBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<QuantitySelectorBloc>()
      ..add(
        QuantityInitialized(
          productId: widget.product.productId,
          quantity: widget.product.itemCount,
        ),
      );
  }

  @override
  void didUpdateWidget(covariant _BestSellerTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newCount = widget.product.itemCount;
    if (oldWidget.product.itemCount != newCount &&
        _bloc.state.itemCount != newCount) {
      _bloc.add(
        QuantityInitialized(
          productId: widget.product.productId,
          quantity: newCount,
        ),
      );
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _openDetails() async {
    final result = await context.push(
      AppRoutes.productDetails,
      extra: {'productId': widget.product.productId},
    );
    if (!mounted || result is! Map) return;

    final id = result['productId']?.toString();
    final raw = result['itemCount'];
    final count = raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0;
    if (id == null || id.isEmpty) return;

    applyCartItemCount(context, productId: id, itemCount: count);

    if (id == widget.product.productId) {
      _bloc.add(QuantityInitialized(productId: id, quantity: count));
    }
    await context.read<CartSummaryCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final product = widget.product;
    final rating = double.tryParse(product.rating.toString()) ?? 0;

    return BlocProvider<QuantitySelectorBloc>.value(
      value: _bloc,
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (p, c) => p.itemCount != c.itemCount,
        listener: (_, state) {
          if (state.productId == null) return;
          applyCartItemCount(
            context,
            productId: state.productId!,
            itemCount: state.itemCount,
          );
          context.read<CartSummaryCubit>().refresh();
        },
        child: GestureDetector(
          onTap: _openDetails,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.white,
              borderRadius: BorderRadius.circular(context.radius(18)),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppCachedImage(
                        imageUrl: product.thumbnail,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      if (product.isOutOfStock) const HomeOutOfStockOverlay(),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _RankBadge(rank: widget.rank),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.wp(1.6),
                    context.hp(0.8),
                    context.wp(1.6),
                    context.wp(1.6),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.brandName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.1)),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.sp(9),
                          color: theme.textSecondary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.6)),
                      SizedBox(
                        height: context.hp(2.1),
                        child: rating > 0
                            ? Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(1.6),
                                ),
                                decoration: BoxDecoration(
                                  color: theme.warning.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    context.radius(20),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: context.sp(10),
                                      color: theme.warning,
                                    ),
                                    SizedBox(width: context.wp(0.8)),
                                    Text(
                                      rating.toStringAsFixed(1),
                                      style: TextStyle(
                                        fontSize: context.sp(9),
                                        fontWeight: FontWeight.w700,
                                        color: theme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      SizedBox(height: context.hp(0.8)),
                      if (product.isOutOfStock)
                        Container(
                          height: context.hp(3.7),
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: theme.textSecondary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              context.radius(12),
                            ),
                          ),
                          child: Text(
                            'Out of stock',
                            style: TextStyle(
                              fontSize: context.sp(10),
                              fontWeight: FontWeight.w700,
                              color: theme.textSecondary,
                            ),
                          ),
                        )
                      else
                        BlocBuilder<
                          QuantitySelectorBloc,
                          QuantitySelectorState
                        >(
                          builder: (qContext, qState) => _CartButton(
                            count: qState.itemCount,
                            isLoading: qState.isLoading,
                            onAdd: () => _bloc.add(
                              QuantityAddPressed(productId: product.productId),
                            ),
                            onIncrement: () => _bloc.add(
                              QuantityIncrementPressed(
                                productId: product.productId,
                                currentQuantity: qState.itemCount,
                              ),
                            ),
                            onDecrement: () => _bloc.add(
                              QuantityDecrementPressed(
                                productId: product.productId,
                                currentQuantity: qState.itemCount,
                              ),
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
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;

  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final Color color;
    switch (rank) {
      default:
        color = theme.navy;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2),
        vertical: context.hp(0.4),
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(context.radius(18)),
          bottomRight: Radius.circular(context.radius(14)),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '#',
            style: TextStyle(
              fontSize: context.sp(8.5),
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          Text(
            '$rank',
            style: TextStyle(
              fontSize: context.sp(12),
              fontWeight: FontWeight.w900,
              height: 1,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  final int count;
  final bool isLoading;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartButton({
    required this.count,
    required this.isLoading,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    const navy = AppColors.navy;
    final height = context.hp(3.7);
    final radius = BorderRadius.circular(context.radius(12));

    if (isLoading) {
      return Container(
        height: height,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: navy.withValues(alpha: 0.1),
          borderRadius: radius,
        ),
        child: const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: navy),
        ),
      );
    }

    if (count <= 0) {
      return GestureDetector(
        onTap: onAdd,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: height,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: navy,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.add_shopping_cart_rounded,
            size: context.sp(16),
            color: Colors.white,
          ),
        ),
      );
    }

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(color: navy, borderRadius: radius),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onDecrement,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                Icons.remove_rounded,
                size: context.sp(15),
                color: Colors.white,
              ),
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              fontSize: context.sp(11.5),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onIncrement,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                Icons.add_rounded,
                size: context.sp(15),
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
