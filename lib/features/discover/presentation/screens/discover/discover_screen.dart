import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/domain/utils/apply_cart_item_count.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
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
    // DiscoverBloc is provided by DashboardScreen so Home can update it too.
    return const _DiscoverView();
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
  final TextEditingController _searchController = TextEditingController();

  Timer? _searchDebounce;

  String? _selectedCategoryId;

  List<String> _selectedBrands = [];
  int? _minPrice;
  int? _maxPrice;
  int? _rating;
  bool? _expressDelivery;
  String? _search;
  String? _sortBy;

  bool get _hasActiveFilters {
    return _selectedBrands.isNotEmpty ||
        _minPrice != null ||
        _maxPrice != null ||
        _rating != null ||
        _expressDelivery == true ||
        (_sortBy?.isNotEmpty ?? false);
  }

  bool get _hasSearch => (_search?.trim().isNotEmpty ?? false);

  @override
  void initState() {
    super.initState();
    _categoryScrollController.addListener(_onCategoryScroll);
    _productScrollController.addListener(_onProductScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();

    _categoryScrollController.removeListener(_onCategoryScroll);
    _productScrollController.removeListener(_onProductScroll);

    _categoryScrollController.dispose();
    _productScrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  void _onCategoryScroll() {
    if (!_categoryScrollController.hasClients) return;

    final bloc = context.read<DiscoverBloc>();
    final state = bloc.state;
    if (!state.leftHasMore || state.leftPaginationLoading) return;

    final position = _categoryScrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      bloc.add(const DiscoverLoadMoreLeft());
    }
  }

  /// If categories fit on screen (no scroll), keep loading until they overflow
  /// or there are no more pages.
  void _maybeLoadMoreCategories(DiscoverState state) {
    if (!state.leftHasMore || state.leftPaginationLoading) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_categoryScrollController.hasClients) {
        context.read<DiscoverBloc>().add(const DiscoverLoadMoreLeft());
        return;
      }

      final maxExtent = _categoryScrollController.position.maxScrollExtent;
      if (maxExtent <= 8) {
        context.read<DiscoverBloc>().add(const DiscoverLoadMoreLeft());
      }
    });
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
          search: _search,
          sortBy: _sortBy,
        ),
      );
    }
  }

  void _loadProducts(String categoryId, {bool isRefresh = false}) {
    _selectedCategoryId = categoryId;

    context.read<DiscoverBloc>().add(
      DiscoverRightLoaded(
        categoryId: categoryId,
        brands: _selectedBrands.isEmpty ? null : _selectedBrands,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        expressDelivery: _expressDelivery,
        search: _search,
        sortBy: _sortBy,
        isRefresh: isRefresh,
      ),
    );

    if (!isRefresh && _productScrollController.hasClients) {
      _productScrollController.jumpTo(0);
    }
  }

  void _resetFilters() {
    _selectedBrands = [];
    _minPrice = null;
    _maxPrice = null;
    _rating = null;
    _expressDelivery = null;
    _sortBy = null;
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    setState(() {});

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final text = value.trim();
      _search = text.isEmpty ? null : text;

      final categoryId = _selectedCategoryId;
      if (categoryId == null) return;

      _loadProducts(categoryId);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();

    setState(() {
      _search = null;
    });

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    _loadProducts(categoryId);
  }

  void _onCategorySelected(DiscoverCategoryModel category, int index) {
    if (_selectedCategoryId == category.id) return;

    setState(_resetFilters);

    context.read<DiscoverBloc>().add(DiscoverCategorySelected(index));
    _loadProducts(category.id);
    _scrollToCategory(index);
  }

  double _categoryItemWidth(BuildContext context) => context.wp(20);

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

  void _applyFilters({
    required List<String> brands,
    required int? minPrice,
    required int? maxPrice,
    required int? rating,
    required bool expressDelivery,
    required String? sortBy,
  }) {
    setState(() {
      _selectedBrands = brands;
      _minPrice = (minPrice != null && minPrice > 0) ? minPrice : null;
      _maxPrice = (maxPrice != null && maxPrice < 1000) ? maxPrice : null;
      _rating = rating;
      _expressDelivery = expressDelivery ? true : null;
      _sortBy = sortBy;
    });

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    _loadProducts(categoryId);
  }

  void _onFilterCategoryChanged(String categoryId) {
    final categories = context.read<DiscoverBloc>().state.categories;
    final index = categories.indexWhere((c) => c.id == categoryId);
    if (index < 0) return;

    _selectedCategoryId = categoryId;
    context.read<DiscoverBloc>().add(DiscoverCategorySelected(index));
    _scrollToCategory(index);
  }

  Future<void> _showFilterBottomSheet() async {
    final latest = context.read<DiscoverBloc>().state;
    var expressAvailable = true;
    try {
      final options = await sl<DiscoverRepository>().getFilterOptions();
      expressAvailable = options.expressAvailable;
    } catch (_) {}
    if (!mounted) return;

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
            categories: latest.categories,
            selectedCategoryId: _selectedCategoryId,
            onCategoryChanged: _onFilterCategoryChanged,
            selectedSortBy: _sortBy,
            brands: latest.brands,
            selectedBrands: _selectedBrands,
            minPrice: _minPrice,
            maxPrice: _maxPrice,
            selectedRating: _rating,
            expressDelivery: _expressDelivery ?? false,
            expressAvailable: expressAvailable,
            onApply:
                ({
                  required List<String> brands,
                  required int? minPrice,
                  required int? maxPrice,
                  required int? rating,
                  required bool expressDelivery,
                  required String? sortBy,
                }) {
                  _applyFilters(
                    brands: brands,
                    minPrice: minPrice,
                    maxPrice: maxPrice,
                    rating: rating,
                    expressDelivery: expressDelivery,
                    sortBy: sortBy,
                  );
                },
            onClear: _clearFilters,
          ),
        );
      },
    );
  }

  void _clearFilters() {
    setState(_resetFilters);

    final categoryId = _selectedCategoryId;
    if (categoryId == null) return;

    _loadProducts(categoryId);
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<DiscoverBloc>();
    final startRevision = bloc.state.revision;

    bloc.add(const DiscoverInitialLoaded(isRefresh: true));

    // Wait for categories reload (revision bump). Timeout so indicator
    // never sticks if state is unchanged for any reason.
    try {
      await bloc.stream
          .firstWhere(
            (s) =>
                s.revision > startRevision &&
                (s.status == DiscoverStatus.success ||
                    s.status == DiscoverStatus.failure),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {}

    final categoryId = _selectedCategoryId ??
        (bloc.state.categories.isNotEmpty
            ? bloc.state.categories.first.id
            : null);

    if (categoryId != null && mounted) {
      final beforeProducts = bloc.state.revision;
      _loadProducts(categoryId, isRefresh: true);

      try {
        await bloc.stream
            .firstWhere(
              (s) => s.revision > beforeProducts && !s.rightLoading,
            )
            .timeout(const Duration(seconds: 20));
      } catch (_) {}
    }

    if (mounted) {
      await context.read<CartSummaryCubit>().refresh();
    }
  }

  Future<void> _openCart() async {
    if (!await requireAccount(context) || !mounted) return;
    final result = await context.push(AppRoutes.cart, extra: true);

    if (!mounted) return;

    if (result is Map && result['products'] is List) {
      final products = result['products'] as List;

      for (final item in products) {
        if (item is! Map) continue;

        final productId = item['productId']?.toString();
        final itemCountValue = item['itemCount'];

        // Treat missing count as 0 so removals clear the card qty.
        final itemCount =
            itemCountValue is num ? itemCountValue.toInt() : 0;

        if (productId == null || productId.isEmpty) {
          continue;
        }

        debugPrint(
          'DISCOVER APPLY CART => productId=$productId itemCount=$itemCount',
        );

        applyCartItemCount(
          context,
          productId: productId,
          itemCount: itemCount,
        );
      }
    }

    await context.read<CartSummaryCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DashboardCubit, int>(
          listenWhen: (prev, curr) => prev != 1 && curr == 1,
          listener: (context, _) {
            context.read<DiscoverBloc>().add(
              const DiscoverCartQuantitiesSynced(),
            );
          },
        ),
        BlocListener<DiscoverBloc, DiscoverState>(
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
        ),
        BlocListener<DiscoverBloc, DiscoverState>(
          listenWhen: (p, c) =>
              p.categories.length != c.categories.length ||
              (p.leftPaginationLoading && !c.leftPaginationLoading),
          listener: (context, state) {
            if (state.status == DiscoverStatus.success) {
              _maybeLoadMoreCategories(state);
            }
          },
        ),
      ],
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
              bottom: cartFabBottomOffset(context),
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
    final double barHeight = context.hp(5.6);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Container(
        width: double.infinity,
        color: theme.white,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(4),
              context.hp(1),
              context.wp(4),
              context.hp(0.8),
            ),
            child: Row(
              children: [
                Expanded(child: _buildSearchBar(context, barHeight)),
                SizedBox(width: context.wp(2.5)),
                _buildHeaderFilterButton(context, barHeight),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, double height) {
    final theme = context.appTheme;

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: context.sp(22),
            color: theme.textSecondary,
          ),
          SizedBox(width: context.wp(2.5)),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w500,
                color: theme.textPrimary,
              ),
              decoration: InputDecoration(
                filled: false,
                fillColor: Colors.transparent,
                hoverColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                hintText: 'Search products',
                hintStyle: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: _clearSearch,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                Icons.close_rounded,
                size: context.sp(19),
                color: theme.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderFilterButton(BuildContext context, double size) {
    final theme = context.appTheme;
    final active = _hasActiveFilters;

    return GestureDetector(
      onTap: _showFilterBottomSheet,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active
              ? theme.navy.withValues(alpha: 0.1)
              : theme.background,
          borderRadius: BorderRadius.circular(context.radius(12)),
          border: Border.all(
            color: active ? theme.navy : theme.border,
            width: active ? 1.2 : 0.8,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: context.sp(22),
              color: active ? theme.navy : theme.textPrimary,
            ),
            if (active)
              Positioned(
                right: size * 0.2,
                top: size * 0.2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.navy,
                    border: Border.all(color: theme.white, width: 1.2),
                  ),
                ),
              ),
          ],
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
      return Container(
        height: context.hp(6),
        color: theme.white,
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
      height: context.hp(14.5),
      decoration: BoxDecoration(
        color: theme.white,
        border: Border(bottom: BorderSide(color: theme.border, width: 0.8)),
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
                    color: theme.navy,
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
    final primary = theme.navy;
    final imageSize = context.wp(14);

    const fontHeight = 1.2;
    final nameFontSize = context.sp(10.5);
    final nameBoxHeight = nameFontSize * fontHeight * 2 + 1;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onCategorySelected(category, index),
      child: SizedBox(
        width: _categoryItemWidth(context),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: imageSize,
                height: imageSize,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.white,
                  border: Border.all(
                    color: isSelected ? primary : theme.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ClipOval(
                  child: AppCachedImage(
                    imageUrl: category.image,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: context.hp(0.6)),
              SizedBox(
                height: nameBoxHeight,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      height: fontHeight,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected ? primary : theme.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.hp(0.4)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: isSelected ? context.wp(8) : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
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
                context.hp(1.4),
                context.wp(4),
                0,
              ),
              child: Row(
                children: [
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
                  if (_hasActiveFilters)
                    GestureDetector(
                      onTap: _clearFilters,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2.8),
                          vertical: context.hp(0.5),
                        ),
                        decoration: BoxDecoration(
                          color: theme.navy.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Clear filters',
                              style: TextStyle(
                                fontSize: context.sp(11.5),
                                fontWeight: FontWeight.w700,
                                color: theme.navy,
                              ),
                            ),
                            SizedBox(width: context.wp(1)),
                            Icon(
                              Icons.close_rounded,
                              size: context.sp(14),
                              color: theme.navy,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: state.rightLoading && state.rightItems.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      color: theme.primary,
                      backgroundColor: theme.background,
                      onRefresh: _onRefresh,
                      child: _buildProductsGrid(context, state),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsGrid(BuildContext context, DiscoverState state) {
    if (state.rightItems.isEmpty) {
      final filtered = _hasActiveFilters || _hasSearch;

      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(height: context.hp(8)),
          AppLottie(asset: AppLottieAssets.notFound, height: context.hp(20)),
          SizedBox(height: context.hp(1)),
          Center(
            child: Text(
              filtered
                  ? 'No products match your search'
                  : 'No products in this category',
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),
          ),
          SizedBox(height: context.hp(0.5)),
          Center(
            child: Text(
              filtered
                  ? 'Try changing or clearing filters.'
                  : 'Try another category.',
              style: TextStyle(
                fontSize: context.sp(12.5),
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
        ],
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

          applyCartItemCount(
            context,
            productId: product.productId,
            itemCount: quantityState.itemCount,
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

                    applyCartItemCount(
                      context,
                      productId: productId,
                      itemCount: itemCount,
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
                backgroundColor: theme.navy,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(7),
                  vertical: context.hp(1.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
              ),
              onPressed: () {
                context.read<DiscoverBloc>().add(const DiscoverInitialLoaded());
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