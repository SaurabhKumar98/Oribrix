import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/discover_header.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/search_bar.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              DiscoverBloc(sl<DiscoverRepository>())
                ..add(const DiscoverInitialLoaded()),
        ),
        BlocProvider(create: (_) => sl<CartSummaryCubit>()..refresh()),
      ],
      child: const _DiscoverView(),
    );
  }
}

class _DiscoverView extends StatefulWidget {
  const _DiscoverView();

  @override
  State<_DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<_DiscoverView> {
  final ScrollController _leftScrollController = ScrollController();

  final ScrollController _productScrollController = ScrollController();

  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();

    _leftScrollController.addListener(_onLeftScroll);

    _productScrollController.addListener(_onProductScroll);
  }

  @override
  void dispose() {
    _leftScrollController.removeListener(_onLeftScroll);

    _productScrollController.removeListener(_onProductScroll);

    _leftScrollController.dispose();
    _productScrollController.dispose();

    super.dispose();
  }

  void _onLeftScroll() {
    if (!_leftScrollController.hasClients) {
      return;
    }

    final position = _leftScrollController.position;

    if (position.pixels >= position.maxScrollExtent - 150) {
      context.read<DiscoverBloc>().add(const DiscoverLoadMoreLeft());
    }
  }

  void _onProductScroll() {
    if (!_productScrollController.hasClients) {
      return;
    }

    final categoryId = _selectedCategoryId;

    if (categoryId == null) {
      return;
    }

    final position = _productScrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<DiscoverBloc>().add(
        DiscoverLoadMoreRight(categoryId: categoryId),
      );
    }
  }

  void _loadProducts(String categoryId) {
    _selectedCategoryId = categoryId;

    context.read<DiscoverBloc>().add(
      DiscoverRightLoaded(categoryId: categoryId),
    );

    if (_productScrollController.hasClients) {
      _productScrollController.jumpTo(0);
    }
  }

  void _onCategorySelected(DiscoverCategoryModel category, int index) {
    if (_selectedCategoryId == category.id) {
      return;
    }

    context.read<DiscoverBloc>().add(DiscoverCategorySelected(index));

    _loadProducts(category.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DiscoverBloc, DiscoverState>(
      listener: (context, state) {
        if (state.status == DiscoverStatus.failure &&
            (state.errorMessage?.isNotEmpty ?? false)) {
          AppToast.error(context, state.errorMessage!);
        }

        if (state.status == DiscoverStatus.success &&
            state.categories.isNotEmpty &&
            _selectedCategoryId == null) {
          final firstCategory = state.categories.first;

          _loadProducts(firstCategory.id);
        }
      },

      child: BlocBuilder<DiscoverBloc, DiscoverState>(
        builder: (context, discoverState) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            body: Stack(
              children: [
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: context.hp(1)),

                            DiscoverHeader(),

                            SizedBox(height: context.hp(1)),

                            InkWell(
                              onTap: () async {
                                await context.push(AppRoutes.search);

                                if (!context.mounted) return;
                                await context
                                    .read<CartSummaryCubit>()
                                    .refresh();

                                final categoryId = _selectedCategoryId;

                                if (categoryId == null || categoryId.isEmpty) {
                                  return;
                                }

                                context.read<DiscoverBloc>().add(
                                  DiscoverRightLoaded(categoryId: categoryId),
                                );
                              },
                              child: const DiscoverSearchBar(),
                            ),

                            SizedBox(height: context.hp(1.5)),
                          ],
                        ),
                      ),

                      if (discoverState.searchQuery.trim().isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(bottom: context.hp(1.5)),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: context.appTheme.border,
                          ),
                        ),

                      Expanded(child: _buildContent(context, discoverState)),
                    ],
                  ),
                ),
                Positioned(
                  left: context.wp(5),
                  right: context.wp(1),
                  bottom: context.hp(1),
                  child: BlocBuilder<CartSummaryCubit, CartSummaryState>(
                    builder: (context, cartState) {
                      print(
                        'CART UI => count: ${cartState.productCount}, '
                        'subtotal: ${cartState.subTotal}',
                      );

                      if (cartState.productCount <= 0) {
                        return const SizedBox.shrink();
                      }

                      return AppCartSummary(
                        images: AppPreferences.getCartProductImages(),
                        onTap: () async {
                          final result = await context.push(
                            AppRoutes.cart,
                            extra: true,
                          );

                          if (!context.mounted) {
                            return;
                          }

                          if (result is Map && result['products'] is List) {
                            final products = result['products'] as List;

                            for (final item in products) {
                              if (item is! Map) {
                                continue;
                              }

                              final productId = item['productId']?.toString();

                              final itemCountValue = item['itemCount'];

                              final itemCount = itemCountValue is num
                                  ? itemCountValue.toInt()
                                  : null;

                              if (productId == null || itemCount == null) {
                                continue;
                              }

                              context.read<DiscoverBloc>().add(
                                DiscoverRightItemCountUpdated(
                                  productId: productId,
                                  itemCount: itemCount,
                                ),
                              );
                            }
                          }

                          await context.read<CartSummaryCubit>().refresh();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, DiscoverState state) {
    if (state.status == DiscoverStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == DiscoverStatus.failure && state.categories.isEmpty) {
      return _buildError(context, state.errorMessage);
    }

    if (state.searchQuery.trim().isNotEmpty) {
      return _buildSearchResults(context, state);
    }

    return _buildDiscoverLayout(context, state);
  }

  Widget _buildDiscoverLayout(BuildContext context, DiscoverState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: context.wp(22),
          child: _buildLeftCategories(context, state),
        ),

        Expanded(child: _buildProductsSection(context)),
      ],
    );
  }

  Widget _buildLeftCategories(BuildContext context, DiscoverState state) {
    final categories = state.categories;

    if (categories.isEmpty) {
      return Center(
        child: Text(
          'No categories',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(11),
            color: context.appTheme.textSecondary,
          ),
        ),
      );
    }

    final primary = context.appTheme.primary;

    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          child: Container(width: 2, color: primary),
        ),

        ListView.separated(
          controller: _leftScrollController,
          padding: EdgeInsets.only(top: context.hp(0.2), bottom: context.hp(1)),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: categories.length + (state.leftPaginationLoading ? 1 : 0),
          separatorBuilder: (_, _) {
            return SizedBox(height: context.hp(0.6));
          },
          itemBuilder: (context, index) {
            if (index >= categories.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                child: Center(
                  child: SizedBox(
                    width: context.wp(5),
                    height: context.wp(5),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  ),
                ),
              );
            }

            final category = categories[index];

            final isSelected = state.selectedIndex == index;

            return _buildCategoryItem(context, category, index, isSelected);
          },
        ),
      ],
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    DiscoverCategoryModel category,
    int index,
    bool isSelected,
  ) {
    final primary = context.appTheme.primary;
    final background = context.appTheme.background;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _onCategorySelected(category, index);
      },
      child: Align(
        alignment: Alignment.centerRight,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: isSelected ? null : EdgeInsets.only(right: context.wp(1)),

          width: context.wp(20),

          decoration: BoxDecoration(
            color: background,

            borderRadius: isSelected
                ? BorderRadius.only(
                    topLeft: Radius.circular(context.radius(20)),
                    bottomLeft: Radius.circular(context.radius(20)),
                  )
                : BorderRadius.zero,

            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: context.appTheme.black.withValues(alpha: 0.12),
                      blurRadius: context.radius(12),
                      spreadRadius: context.radius(1),
                      offset: Offset(context.wp(1), 0),
                    ),
                    BoxShadow(
                      color: primary.withValues(alpha: 0.07),
                      blurRadius: context.radius(5),
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),

          child: CustomPaint(
            foregroundPainter: _CategoryBorderPainter(
              isSelected: isSelected,
              primary: primary,
              strokeWidth: 2,
              cWidth: context.wp(20),
              radius: context.radius(20),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(1),
                vertical: context.hp(1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    width: context.wp(14),
                    height: context.wp(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(context.radius(8)),
                      border: Border.all(
                        color: isSelected
                            ? primary.withValues(alpha: 0.15)
                            : context.appTheme.border,
                        width: isSelected ? 1 : 0.5,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: primary.withValues(alpha: 0.10),
                                blurRadius: context.radius(6),
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(context.radius(7)),
                      child: AppCachedImage(
                        imageUrl: category.image,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    style: TextStyle(
                      fontSize: context.sp(10),
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? primary
                          : context.appTheme.textPrimary.withValues(alpha: 0.8),
                    ),
                    child: Text(
                      category.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsSection(BuildContext context) {
    return BlocBuilder<DiscoverBloc, DiscoverState>(
      builder: (context, state) {
        if (state.rightLoading && state.rightItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return _buildProductsGrid(context, state);
      },
    );
  }

  Widget _buildProductsGrid(BuildContext context, DiscoverState state) {
    if (state.rightItems.isEmpty) {
      return Center(child: AppLottie(asset: AppLottieAssets.notFound));
    }

    final childAspectRatio = 0.68;

    return GridView.builder(
      controller: _productScrollController,
      padding: EdgeInsets.only(
        bottom: context.hp(8),
        left: context.wp(3),
        right: context.wp(3),
        top: context.hp(1),
      ),
      itemCount:
          state.rightItems.length + (state.rightPaginationLoading ? 2 : 0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: context.hp(1),
        crossAxisSpacing: context.wp(2.5),
        childAspectRatio: childAspectRatio,
      ),
      itemBuilder: (gridContext, index) {
        if (index >= state.rightItems.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final product = state.rightItems[index];

        return BlocProvider<QuantitySelectorBloc>(
          key: ValueKey('${product.productId}_${product.itemCount}'),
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
            listener: (quantityContext, quantityState) {
              quantityContext.read<CartSummaryCubit>().refresh();
            },
            child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
              builder: (quantityContext, quantityState) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final result = await context.push(
                      AppRoutes.productDetails,
                      extra: {'productId': product.productId},
                    );

                    if (!context.mounted) {
                      return;
                    }

                    if (result is Map) {
                      final productId = result['productId']?.toString();
                      final itemCountValue = result['itemCount'];

                      final itemCount = itemCountValue is num
                          ? itemCountValue.toInt()
                          : null;

                      if (productId != null && itemCount != null) {
                        if (productId == product.productId) {
                          quantityContext.read<QuantitySelectorBloc>().add(
                            QuantityInitialized(
                              productId: product.productId,
                              quantity: itemCount,
                            ),
                          );
                        }

                        context.read<DiscoverBloc>().add(
                          DiscoverRightItemCountUpdated(
                            productId: productId,
                            itemCount: itemCount,
                          ),
                        );
                      }
                    }

                    await context.read<CartSummaryCubit>().refresh();
                  },
                  child: discoverProductCard(
                    quantityContext,
                    product,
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
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(BuildContext context, DiscoverState state) {
    final categories = state.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
          child: Row(
            children: [
              Text(
                'Search Results',
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.textPrimary,
                ),
              ),

              SizedBox(width: context.wp(1.5)),

              if (categories.isNotEmpty)
                Text(
                  '(${categories.length})',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
            ],
          ),
        ),

        SizedBox(height: context.hp(1.5)),

        Expanded(
          child: categories.isEmpty
              ? Center(child: AppLottie(asset: AppLottieAssets.notFound))
              : ListView.separated(
                  padding: EdgeInsets.only(bottom: context.hp(4)),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) {
                    return SizedBox(height: context.hp(1));
                  },
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return _buildSearchCategoryItem(context, category, index);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchCategoryItem(
    BuildContext context,
    DiscoverCategoryModel category,
    int index,
  ) {
    final discoverState = context.read<DiscoverBloc>().state;

    final isSelected = discoverState.selectedIndex == index;

    return GestureDetector(
      onTap: () {
        _onCategorySelected(category, index);
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),

        padding: EdgeInsets.all(context.wp(2)),

        decoration: BoxDecoration(
          color: isSelected
              ? context.appTheme.primary.withValues(alpha: 0.06)
              : Colors.transparent,

          borderRadius: BorderRadius.circular(context.radius(14)),

          border: Border(
            left: BorderSide(
              color: isSelected ? context.appTheme.primary : Colors.transparent,
              width: isSelected ? context.wp(1) : 0,
            ),
          ),
        ),

        child: Row(
          children: [
            SizedBox(
              width: context.wp(14),
              height: context.wp(14),

              child: Container(
                decoration: BoxDecoration(
                  color: context.appTheme.background,

                  borderRadius: BorderRadius.circular(context.radius(11)),

                  border: Border.all(
                    color: isSelected
                        ? context.appTheme.primary.withValues(alpha: 0.30)
                        : context.appTheme.border,
                  ),
                ),

                clipBehavior: Clip.antiAlias,

                child: AppCachedImage(
                  imageUrl: category.image,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,

                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected
                      ? context.appTheme.primary
                      : context.appTheme.textPrimary,
                ),
              ),
            ),

            SizedBox(width: context.wp(2)),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: context.sp(13),
              color: isSelected
                  ? context.appTheme.primary
                  : context.appTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: context.sp(50),
            color: context.appTheme.error,
          ),

          SizedBox(height: context.hp(2)),

          Text(
            message ?? 'Something went wrong',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(14),
              color: context.appTheme.textPrimary,
            ),
          ),

          SizedBox(height: context.hp(2)),

          ElevatedButton(
            onPressed: () {
              context.read<DiscoverBloc>().add(const DiscoverInitialLoaded());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _CategoryBorderPainter extends CustomPainter {
  final bool isSelected;
  final Color primary;
  final double cWidth;
  final double strokeWidth;
  final double radius;

  _CategoryBorderPainter({
    required this.isSelected,
    required this.primary,
    required this.cWidth,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isSelected) {
      return;
    }

    final paint = Paint()
      ..color = primary
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final right = size.width - (strokeWidth / 2);
    final top = strokeWidth / 2;
    final bottom = size.height - (strokeWidth / 2);
    final left = right - cWidth;

    final r = radius.clamp(0.0, (bottom - top) / 2);

    final path = Path();

    path.moveTo(right, top);

    path.lineTo(left + r, top);

    path.quadraticBezierTo(left, top, left, top + r);

    path.lineTo(left, bottom - r);

    path.quadraticBezierTo(left, bottom, left + r, bottom);

    path.lineTo(right, bottom);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CategoryBorderPainter oldDelegate) {
    return oldDelegate.isSelected != isSelected ||
        oldDelegate.primary != primary ||
        oldDelegate.cWidth != cWidth ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}
