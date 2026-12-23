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
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

enum RailIndicator { bar, dots }

const Color _priceRed = Color(0xFFD32F2F);

String _price(double v) => '₹${v.toStringAsFixed(2)}';

class HomeProductRail extends StatefulWidget {
  final String title;
  final List<HomeMiniProduct> products;
  final double cardWidthFactor;
  final double heightFactor;
  final RailIndicator indicator;
  final VoidCallback? onViewAll;

  const HomeProductRail({
    super.key,
    required this.title,
    required this.products,
    required this.cardWidthFactor,
    required this.heightFactor,
    required this.indicator,
    this.onViewAll,
  });

  @override
  State<HomeProductRail> createState() => _HomeProductRailState();
}

class _HomeProductRailState extends State<HomeProductRail> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _progress {
    if (!_controller.hasClients) return 0;

    final position = _controller.position;
    if (!position.hasContentDimensions) return 0;

    final max = position.maxScrollExtent;
    if (max <= 0) return 0;

    return (_controller.offset / max).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final products = widget.products;
    if (products.isEmpty) return const SizedBox.shrink();

    final cardWidth = context.wp(widget.cardWidthFactor);
    final gap = context.wp(2.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(20),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              if (widget.onViewAll != null)
                GestureDetector(
                  onTap: widget.onViewAll,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    'View All →',
                    style: TextStyle(
                      fontSize: context.sp(11.5),
                      fontWeight: FontWeight.w600,
                      color: theme.navy,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SizedBox(
          height: context.hp(widget.heightFactor),
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3.5),
              vertical: 4,
            ),
            itemCount: products.length,
            separatorBuilder: (_, __) => SizedBox(width: gap),
            itemBuilder: (context, index) {
              final product = products[index];
              return RepaintBoundary(
                child: SizedBox(
                  width: cardWidth,
                  child: _MiniProductCard(
                    key: ValueKey('${product.productId}_${product.itemCount}'),
                    product: product,
                    showBadge: true,
                  ),
                ),
              );
            },
          ),
        ),
        if (products.length > 1) ...[
          SizedBox(height: context.hp(1)),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => widget.indicator == RailIndicator.bar
                ? _ProgressBar(progress: _progress)
                : _Dots(progress: _progress),
          ),
        ],
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
      child: LayoutBuilder(
        builder: (context, c) {
          final thumb = c.maxWidth * 0.35;
          return SizedBox(
            height: 3,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: theme.border.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Positioned(
                  left: (c.maxWidth - thumb) * progress,
                  child: Container(
                    width: thumb,
                    height: 3,
                    decoration: BoxDecoration(
                      color: theme.navy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final double progress;
  const _Dots({required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    const count = 4;
    final active = (progress * (count - 1)).round();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == active
                ? theme.navy
                : theme.border.withValues(alpha: 0.8),
          ),
        );
      }),
    );
  }
}

class HomeProductCard extends StatelessWidget {
  final HomeMiniProduct product;
  final bool compact;

  const HomeProductCard({
    super.key,
    required this.product,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return _MiniProductCard(
      product: product,
      showBadge: true,
      compact: compact,
    );
  }
}

class _MiniProductCard extends StatefulWidget {
  final HomeMiniProduct product;
  final bool showBadge;
  final bool compact;

  const _MiniProductCard({
    super.key,
    required this.product,
    required this.showBadge,
    this.compact = false,
  });

  @override
  State<_MiniProductCard> createState() => _MiniProductCardState();
}

class _MiniProductCardState extends State<_MiniProductCard> {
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
  void didUpdateWidget(covariant _MiniProductCard oldWidget) {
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
    if (!mounted) return;

    if (result is Map) {
      final id = result['productId']?.toString();
      final raw = result['itemCount'];
      final count = raw is num ? raw.toInt() : 0;
      if (id != null && id == widget.product.productId) {
        _bloc.add(QuantityInitialized(productId: id, quantity: count));
        applyCartItemCount(context, productId: id, itemCount: count);
      }
    }
    if (!mounted) return;
    await context.read<CartSummaryCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final p = widget.product;
    final discount = p.discountPercent;
    final hasMrp = p.mrp > p.sellingPrice && p.sellingPrice > 0;
    final inner = BorderRadius.circular(context.radius(12));

    return BlocProvider<QuantitySelectorBloc>.value(
      value: _bloc,
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (a, b) => a.itemCount != b.itemCount,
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
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.white,
              borderRadius: BorderRadius.circular(context.radius(18)),
              border: Border.all(color: theme.border.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: theme.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: inner,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppCachedImage(
                          imageUrl: p.image,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        if (p.isOutOfStock) const HomeOutOfStockOverlay(),
                        if (widget.showBadge && discount > 0 && !p.isOutOfStock)
                          Positioned(
                            top: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _priceRed,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$discount% OFF',
                                style: TextStyle(
                                  fontSize: context.sp(8.5),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        if (!p.isOutOfStock)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child:
                                BlocBuilder<
                                  QuantitySelectorBloc,
                                  QuantitySelectorState
                                >(
                                  builder: (_, q) => _CartAction(
                                    count: q.itemCount,
                                    isLoading: q.isLoading,
                                    onAdd: () => _bloc.add(
                                      QuantityAddPressed(
                                        productId: p.productId,
                                      ),
                                    ),
                                    onIncrement: () => _bloc.add(
                                      QuantityIncrementPressed(
                                        productId: p.productId,
                                        currentQuantity: q.itemCount,
                                      ),
                                    ),
                                    onDecrement: () => _bloc.add(
                                      QuantityDecrementPressed(
                                        productId: p.productId,
                                        currentQuantity: q.itemCount,
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.wp(1.2),
                    context.hp(0.9),
                    context.wp(1.2),
                    context.hp(0.4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      if (p.categoryName.isNotEmpty)
                        Text(
                          p.categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(9.5),
                            color: theme.textSecondary,
                          ),
                        ),
                      SizedBox(height: context.hp(0.4)),
                      if (widget.compact) ...[
                        SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _price(p.sellingPrice),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: context.sp(12),
                                fontWeight: FontWeight.w800,
                                color: theme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (hasMrp)
                          Text(
                            _price(p.mrp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(9),
                              color: theme.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ]
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                _price(p.sellingPrice),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(14),
                                  fontWeight: FontWeight.w800,
                                  color: theme.textPrimary,
                                ),
                              ),
                            ),
                            if (hasMrp && widget.showBadge) ...[
                              SizedBox(width: context.wp(1.2)),
                              Flexible(
                                child: Text(
                                  _price(p.mrp),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: context.sp(9.5),
                                    color: theme.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                            ],
                          ],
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

class _CartAction extends StatelessWidget {
  final int count;
  final bool isLoading;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartAction({
    required this.count,
    required this.isLoading,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    const navy = AppColors.navy;
    final shadow = [
      BoxShadow(
        color: navy.withValues(alpha: 0.35),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];

    if (isLoading) {
      return Container(
        width: 32,
        height: 32,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.white,
          shape: BoxShape.circle,
          boxShadow: shadow,
        ),
        child: const CircularProgressIndicator(strokeWidth: 2, color: navy),
      );
    }

    if (count <= 0) {
      return GestureDetector(
        onTap: onAdd,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: navy,
            shape: BoxShape.circle,
            boxShadow: shadow,
          ),
          child: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
        ),
      );
    }

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(16),
        boxShadow: shadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.remove, size: 15, color: Colors.white),
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.add, size: 15, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeOutOfStockOverlay extends StatelessWidget {
  const HomeOutOfStockOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xA6FFFFFF)),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xD1111111),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Out of stock',
              style: TextStyle(
                fontSize: context.sp(9.5),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
