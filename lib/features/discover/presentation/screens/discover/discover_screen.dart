import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/filters/discover_filter_bottomsheet.dart';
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
  final ScrollController _categoryScrollController = ScrollController();
  final ScrollController _productScrollController = ScrollController();

  String? _selectedCategoryId;

  List<String> _selectedBrands = [];
  int? _minPrice;
  int? _maxPrice;
  int? _rating;
  bool? _expressDelivery;

  bool get _hasActiveFilters {
    return _selectedBrands.isNotEmpty ||
        (_minPrice != null && _minPrice! > 0) ||
        (_maxPrice != null && _maxPrice! < 1000) ||
        _rating != null ||
        _expressDelivery == true;
  }

  @override
  void initState() {
    super.initState();
    _categoryScrollController.addListener(_onCategoryScroll);
    _productScrollController.addListener(_onProductScroll);
  }

  @override
  void dispose() {
    _categoryScrollController.removeListener(_onCategoryScroll);
    _productScrollController.removeListener(_onProductScroll);

    _categoryScrollController.dispose();
    _productScrollController.dispose();

    super.dispose();
  }

  void _onCategoryScroll() {
    if (!_categoryScrollController.hasClients) return;

    final position = _categoryScrollController.position;

    if (position.pixels >= position.maxScrollExtent - 150) {
      context.read<DiscoverBloc>().add(const DiscoverLoadMoreLeft());
    }
  }

  void _onProductScroll() {
    if (!_productScrollController.hasClients) return;

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    final position = _productScrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<DiscoverBloc>().add(
        DiscoverLoadMoreRight(
          categoryId: categoryId,
          brands: _selectedBrands.isEmpty ? null : _selectedBrands,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
          rating: _rating,
          expressDelivery: _expressDelivery,
        ),
      );
    }
  }

  void _loadProducts(String categoryId) {
    _selectedCategoryId = categoryId;

    context.read<DiscoverBloc>().add(
      DiscoverRightLoaded(
        categoryId: categoryId,
        brands: _selectedBrands.isEmpty ? null : _selectedBrands,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        expressDelivery: _expressDelivery,
      ),
    );

    if (_productScrollController.hasClients) {
      _productScrollController.jumpTo(0);
    }
  }

  void _resetFilters() {
    _selectedBrands = [];
    _minPrice = null;
    _maxPrice = null;
    _rating = null;
    _expressDelivery = null;
  }

  void _onCategorySelected(DiscoverCategoryModel category, int index) {
    if (_selectedCategoryId == category.id) return;

    setState(_resetFilters);

    context.read<DiscoverBloc>().add(DiscoverCategorySelected(index));
    _loadProducts(category.id);
    _scrollToCategory(index);
  }

  void _scrollToCategory(int index) {
    if (!_categoryScrollController.hasClients) return;

    final itemWidth = _categoryItemWidth(context);
    final position = _categoryScrollController.position;

    final target =
        (index * itemWidth) -
        (position.viewportDimension - itemWidth) / 2 +
        context.wp(2);

    _categoryScrollController.animateTo(
      target.clamp(0.0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  double _categoryItemWidth(BuildContext context) => context.wp(21);

  void _applyFilters({
    required List<String> brands,
    required int? minPrice,
    required int? maxPrice,
    required int? rating,
    required bool expressDelivery,
  }) {
    setState(() {
      _selectedBrands = brands;
      _minPrice = minPrice;
      _maxPrice = maxPrice;
      _rating = rating;
      _expressDelivery = expressDelivery;
    });

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    _loadProducts(categoryId);
  }

  void _clearFilters() {
    setState(_resetFilters);

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    _loadProducts(categoryId);
  }

  void _showFilterBottomSheet() {
    final latest = context.read<DiscoverBloc>().state;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) {
        return Material(
          color: Colors.transparent,
          child: DiscoverFilterBottomSheet(
            brands: latest.brands,
            selectedBrands: _selectedBrands,
            minPrice: _minPrice,
            maxPrice: _maxPrice,
            selectedRating: _rating,
            expressDelivery: _expressDelivery ?? false,
            onApply:
                ({
                  required List<String> brands,
                  required int? minPrice,
                  required int? maxPrice,
                  required int? rating,
                  required bool expressDelivery,
                }) {
                  _applyFilters(
                    brands: brands,
                    minPrice: minPrice,
                    maxPrice: maxPrice,
                    rating: rating,
                    expressDelivery: expressDelivery,
                  );
                },
            onClear: _clearFilters,
          ),
        );
      },
    );
  }

  Future<void> _openSearch() async {
    await context.push(AppRoutes.search);

    if (!mounted) return;
    await context.read<CartSummaryCubit>().refresh();

    final categoryId = _selectedCategoryId;

    if (categoryId == null || categoryId.isEmpty) {
      return;
    }

    if (!mounted) return;
    _loadProducts(categoryId);
  }

  Future<void> _openCart() async {
    final result = await context.push(AppRoutes.cart, extra: true);

    if (!mounted) return;

    if (result is Map && result['products'] is List) {
      final products = result['products'] as List;

      for (final item in products) {
        if (item is! Map) continue;

        final productId = item['productId']?.toString();
        final itemCountValue = item['itemCount'];

        final itemCount = itemCountValue is num ? itemCountValue.toInt() : null;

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
          _loadProducts(state.categories.first.id);
        }
      },
      child: Scaffold(
        backgroundColor: context.appTheme.background,
        body: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: BlocBuilder<DiscoverBloc, DiscoverState>(
                    builder: (context, discoverState) {
                      return _buildContent(context, discoverState);
                    },
                  ),
                ),
              ],
            ),
            Positioned(
              right: context.wp(2.5),
              bottom: context.wp(18) + context.hp(1.5),
              child: SizedBox(
                width: context.wp(18),
                child: BlocBuilder<CartSummaryCubit, CartSummaryState>(
                  buildWhen: (p, c) => p.productCount != c.productCount,
                  builder: (context, cartState) {
                    if (cartState.productCount <= 0) {
                      return const SizedBox.shrink();
                    }

                    return AppCartSummary(
                      images: AppPreferences.getCartProductImages(),
                      onTap: _openCart,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildHeader(BuildContext context) {
    final theme = context.appTheme;
    final Color top = theme.primary;
    final Color bottom = Color.lerp(theme.primary, Colors.black, 0.38)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bottom, top],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(4),
              context.hp(1.2),
              context.wp(4),
              context.hp(1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: context.sp(22),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: context.hp(0.2)),
                Text(
                  'Browse everything by category',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                SizedBox(height: context.hp(1.6)),
                Material(
                  color: theme.white,
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  child: InkWell(
                    onTap: _openSearch,
                    borderRadius: BorderRadius.circular(context.radius(14)),
                    child: Container(
                      height: context.hp(6.2),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(3.5),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.radius(14)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: context.sp(24),
                            color: theme.textPrimary,
                          ),
                          SizedBox(width: context.wp(3)),
                          Expanded(
                            child: Text(
                              'Search products',
                              style: TextStyle(
                                fontSize: context.sp(14.5),
                                fontWeight: FontWeight.w500,
                                color: theme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCategoryStrip(context, state),
        Expanded(child: _buildProductsSection(context)),
      ],
    );
  }

  Widget _buildCategoryStrip(BuildContext context, DiscoverState state) {
    final categories = state.categories;
    final theme = context.appTheme;

    if (categories.isEmpty) {
      return SizedBox(
        height: context.hp(6),
        child: Center(
          child: Text(
            'No categories',
            style: TextStyle(
              fontSize: context.sp(12),
              color: theme.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      height: context.hp(12.5),
      decoration: BoxDecoration(
        color: theme.white,
        border: Border(bottom: BorderSide(color: theme.border, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
        itemCount: categories.length + (state.leftPaginationLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= categories.length) {
            return SizedBox(
              width: context.wp(12),
              child: Center(
                child: SizedBox(
                  width: context.wp(5),
                  height: context.wp(5),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.primary,
                  ),
                ),
              ),
            );
          }

          return _buildCategoryItem(
            context,
            categories[index],
            index,
            state.selectedIndex == index,
          );
        },
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    DiscoverCategoryModel category,
    int index,
    bool isSelected,
  ) {
    final theme = context.appTheme;
    final primary = theme.primary;
    final imageSize = context.wp(14.5);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onCategorySelected(category, index),
      child: SizedBox(
        width: _categoryItemWidth(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: imageSize,
              height: imageSize,
              decoration: BoxDecoration(
                color: isSelected
                    ? primary.withValues(alpha: 0.1)
                    : theme.background,
                borderRadius: BorderRadius.circular(context.radius(16)),
                border: Border.all(
                  color: isSelected ? primary : theme.border,
                  width: isSelected ? 1.6 : 0.8,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: AppCachedImage(
                imageUrl: category.image,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: context.hp(0.7)),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                fontSize: context.sp(11),
                height: 1.15,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? primary : theme.textSecondary,
              ),
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: context.hp(0.5)),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: isSelected ? context.wp(9) : 0,
              height: 3,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context) {
    final theme = context.appTheme;

    return InkWell(
      onTap: _showFilterBottomSheet,
      borderRadius: BorderRadius.circular(context.radius(12)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(3),
          vertical: context.hp(0.7),
        ),
        decoration: BoxDecoration(
          color: _hasActiveFilters
              ? theme.primary.withValues(alpha: 0.1)
              : theme.white,
          borderRadius: BorderRadius.circular(context.radius(12)),
          border: Border.all(
            color: _hasActiveFilters ? theme.primary : theme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: context.sp(18),
                  color: _hasActiveFilters ? theme.primary : theme.textPrimary,
                ),
                if (_hasActiveFilters)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.primary,
                        border: Border.all(color: theme.white, width: 1.2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: context.wp(1.5)),
            Text(
              'Filter',
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w700,
                color: _hasActiveFilters ? theme.primary : theme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsSection(BuildContext context) {
    return BlocBuilder<DiscoverBloc, DiscoverState>(
      builder: (context, state) {
        final theme = context.appTheme;
        final hasSelected =
            state.selectedIndex >= 0 &&
            state.selectedIndex < state.categories.length;
        final title = hasSelected
            ? state.categories[state.selectedIndex].name
            : 'Products';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(1.2),
                context.wp(4),
                0,
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: context.sp(16),
                    decoration: BoxDecoration(
                      color: theme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(width: context.wp(2)),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: context.wp(2)),
                  _buildFilterButton(context),
                ],
              ),
            ),
            Expanded(
              child: state.rightLoading && state.rightItems.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _buildProductsGrid(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsGrid(BuildContext context, DiscoverState state) {
    if (state.rightItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLottie(
              asset: AppLottieAssets.notFound,
              height: context.hp(20),
            ),
            SizedBox(height: context.hp(1)),
            Text(
              _hasActiveFilters
                  ? 'No products match your filters'
                  : 'No products in this category',
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.5)),
            Text(
              _hasActiveFilters
                  ? 'Try changing or clearing filters.'
                  : 'Try another category.',
              style: TextStyle(
                fontSize: context.sp(12.5),
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisCount = 2;
        final sidePadding = context.wp(4);
        final crossSpacing = context.wp(3);
        final cellWidth =
            (constraints.maxWidth -
                sidePadding * 2 -
                crossSpacing * (crossAxisCount - 1)) /
            crossAxisCount;

        return GridView.builder(
          controller: _productScrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            sidePadding,
            context.hp(1.4),
            sidePadding,
            context.hp(20),
          ),
          itemCount:
              state.rightItems.length +
              (state.rightPaginationLoading ? crossAxisCount : 0),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: context.hp(1.4),
            crossAxisSpacing: crossSpacing,
            mainAxisExtent: discoverProductCardHeight(context, cellWidth),
          ),
          itemBuilder: (gridContext, index) {
            if (index >= state.rightItems.length) {
              return Center(
                child: SizedBox(
                  width: context.wp(6),
                  height: context.wp(6),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: context.appTheme.primary,
                  ),
                ),
              );
            }

            return _buildProductTile(gridContext, state.rightItems[index]);
          },
        );
      },
    );
  }

  Widget _buildProductTile(BuildContext context, dynamic product) {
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

          context.read<DiscoverBloc>().add(
            DiscoverRightItemCountUpdated(
              productId: product.productId,
              itemCount: quantityState.itemCount,
            ),
          );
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

                if (!context.mounted) return;

                if (result is Map) {
                  final productId = result['productId']?.toString();
                  final itemCountValue = result['itemCount'];

                  final itemCount = itemCountValue is num
                      ? itemCountValue.toInt()
                      : null;

                  if (productId != null && itemCount != null) {
                    if (productId == product.productId &&
                        quantityContext.mounted) {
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
  }

  Widget _buildSearchResults(BuildContext context, DiscoverState state) {
    final categories = state.categories;
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.6),
            context.wp(4),
            context.hp(1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: context.sp(16),
                decoration: BoxDecoration(
                  color: theme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: context.wp(2)),
              Text(
                'Search results',
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              if (categories.isNotEmpty) ...[
                SizedBox(width: context.wp(2)),
                Text(
                  '(${categories.length})',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: categories.isEmpty
              ? Center(child: AppLottie(asset: AppLottieAssets.notFound))
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    context.wp(4),
                    0,
                    context.wp(4),
                    context.hp(20),
                  ),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(height: context.hp(1.2)),
                  itemBuilder: (context, index) {
                    return _buildSearchCategoryItem(
                      context,
                      categories[index],
                      state.selectedIndex == index,
                      index,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchCategoryItem(
    BuildContext context,
    DiscoverCategoryModel category,
    bool isSelected,
    int index,
  ) {
    final theme = context.appTheme;

    return Material(
      color: isSelected ? theme.primary.withValues(alpha: 0.06) : theme.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius(16)),
        side: BorderSide(
          color: isSelected ? theme.primary : theme.border,
          width: isSelected ? 1.4 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: () => _onCategorySelected(category, index),
        child: Padding(
          padding: EdgeInsets.all(context.wp(2.5)),
          child: Row(
            children: [
              Container(
                width: context.wp(14),
                height: context.wp(14),
                decoration: BoxDecoration(
                  color: theme.background,
                  borderRadius: BorderRadius.circular(context.radius(12)),
                  border: Border.all(color: theme.border, width: 0.8),
                ),
                clipBehavior: Clip.antiAlias,
                child: AppCachedImage(
                  imageUrl: category.image,
                  fit: BoxFit.cover,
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
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? theme.primary : theme.textPrimary,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: context.sp(22),
                color: isSelected ? theme.primary : theme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    final theme = context.appTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.wp(20),
              height: context.wp(20),
              decoration: BoxDecoration(
                color: theme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: context.sp(32),
                color: theme.error,
              ),
            ),
            SizedBox(height: context.hp(1.6)),
            Text(
              message ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(14),
                height: 1.4,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(2)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: theme.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(7),
                  vertical: context.hp(1.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                ),
              ),
              onPressed: () {
                context.read<DiscoverBloc>().add(
                  const DiscoverInitialLoaded(),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}