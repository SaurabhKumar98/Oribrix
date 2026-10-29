import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/core/widget/horizontal_pagination.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_filter_chip.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/filters/discover_filter_bottomsheet.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class DiscoverProductsScreen extends StatelessWidget {
  final String categoryId;
  final String category;
  final String image;

  const DiscoverProductsScreen({
    super.key,
    required this.categoryId,
    required this.category,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DiscoverProductsBloc>(
          create: (_) => DiscoverProductsBloc(sl<DiscoverProductsRepository>())
            ..add(DiscoverSubCategoriesLoaded(categoryId))
            ..add(DiscoverProductsLoaded(categoryId: categoryId)),
        ),
        BlocProvider<CartSummaryCubit>(
          create: (_) => sl<CartSummaryCubit>()..getCartSummary(),
        ),
      ],
      child: _DiscoverProductsView(
        categoryId: categoryId,
        category: category,
        image: image,
      ),
    );
  }
}

class _DiscoverProductsView extends StatefulWidget {
  final String categoryId;
  final String category;
  final String image;

  const _DiscoverProductsView({
    required this.categoryId,
    required this.category,
    required this.image,
  });

  @override
  State<_DiscoverProductsView> createState() => _DiscoverProductsViewState();
}

class _DiscoverProductsViewState extends State<_DiscoverProductsView> {
  late final ScrollController _scrollController;
  late final HorizontalPagination _subCategoryPagination;

  List<String> _selectedBrands = [];

  int? _minPrice;
  int? _maxPrice;
  int? _rating;
  bool? _expressDelivery;
  String? _sortBy;

  bool _isPopping = false;

  final Map<String, int> _updatedProductCounts = {};

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _subCategoryPagination = HorizontalPagination(
      onLoadMore: () {
        context.read<DiscoverProductsBloc>().add(
          DiscoverSubCategoriesLoadMore(widget.categoryId),
        );
      },
    );
  }

  void _updateProductCount({
    required String productId,
    required int itemCount,
  }) {
    _updatedProductCounts[productId] = itemCount;
  }

  void _popWithResult() {
    if (_isPopping || !mounted) {
      return;
    }

    _isPopping = true;

    final state = context.read<DiscoverProductsBloc>().state;

    final Map<String, int> productsWithCounts = {
      for (final product in state.products)
        product.productId: product.itemCount,
    };

    productsWithCounts.addAll(_updatedProductCounts);

    final products = productsWithCounts.entries
        .map((entry) => {'productId': entry.key, 'itemCount': entry.value})
        .toList();

    context.pop({'products': products});
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<DiscoverProductsBloc>();
      final state = bloc.state;

      if (state.productsHasMore && !state.productsPaginationLoading) {
        bloc.add(
          DiscoverProductsLoadMore(
            categoryId: widget.categoryId,
            subCategoryId: _getSelectedSubCategoryId(),
            brands: _selectedBrands.isEmpty ? null : _selectedBrands,
            minPrice: _minPrice,
            maxPrice: _maxPrice,
            rating: _rating,
            expressDelivery: _expressDelivery,
            sortBy: _sortBy,
          ),
        );
      }
    }
  }

  String? _getSelectedSubCategoryId() {
    final state = context.read<DiscoverProductsBloc>().state;

    if (state.selectedSubCategoryIndex == -1) {
      return null;
    }

    final index = state.selectedSubCategoryIndex;

    if (index < 0 || index >= state.subCategories.length) {
      return null;
    }

    return state.subCategories[index].id;
  }

  void _selectSubCategory({required int index, String? subCategoryId}) {
    context.read<DiscoverProductsBloc>().add(
      DiscoverSubCategorySelected(
        selectedIndex: index,
        categoryId: widget.categoryId,
        subCategoryId: subCategoryId,
        brands: _selectedBrands.isEmpty ? null : _selectedBrands,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        expressDelivery: _expressDelivery,
        sortBy: _sortBy,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    _subCategoryPagination.dispose();

    super.dispose();
  }

  void _applyFilters({
    required List<String> brands,
    required int? minPrice,
    required int? maxPrice,
    required int? rating,
    required bool expressDelivery,
    required String? sortBy,
  }) {
    _selectedBrands = brands;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _rating = rating;
    _expressDelivery = expressDelivery;
    _sortBy = sortBy;

    context.read<DiscoverProductsBloc>().add(
      DiscoverProductsLoaded(
        categoryId: widget.categoryId,
        subCategoryId: _getSelectedSubCategoryId(),
        brands: _selectedBrands.isEmpty ? null : _selectedBrands,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        expressDelivery: _expressDelivery,
        sortBy: _sortBy,
      ),
    );
  }

  void _clearFilters() {
    _selectedBrands.clear();
    _minPrice = null;
    _maxPrice = null;
    _rating = null;
    _expressDelivery = null;
    _sortBy = null;

    context.read<DiscoverProductsBloc>().add(
      DiscoverProductsLoaded(
        categoryId: widget.categoryId,
        subCategoryId: _getSelectedSubCategoryId(),
      ),
    );
  }

  void showFilterBottomSheet(
    BuildContext context,
    DiscoverProductsState state,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) {
        return DiscoverFilterBottomSheet(
          brands: state.brands,
          selectedBrands: _selectedBrands,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
          selectedRating: _rating,
          expressDelivery: _expressDelivery ?? false,
          selectedSortBy: _sortBy,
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
        );
      },
    );
  }

  Widget _buildSubCategories(
    BuildContext context,
    DiscoverProductsState state,
  ) {
    return SizedBox(
      height: context.hp(3.5),
      child: ListView.separated(
        controller: _subCategoryPagination.controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: context.wp(0.5)),
        itemCount:
            state.subCategories.length +
            1 +
            (state.subCategoriesPaginationLoading ? 1 : 0),
        separatorBuilder: (_, __) {
          return SizedBox(width: context.wp(2));
        },
        itemBuilder: (context, index) {
          if (index == 0) {
            return InkWell(
              borderRadius: BorderRadius.circular(context.radius(20)),
              onTap: () {
                _selectSubCategory(index: -1);
              },
              child: discoverFilterChip(
                context,
                title: 'All',
                selected: state.selectedSubCategoryIndex == -1,
              ),
            );
          }

          if (index > state.subCategories.length) {
            return _buildSubCategoryPaginationLoader(context);
          }

          final item = state.subCategories[index - 1];

          return InkWell(
            borderRadius: BorderRadius.circular(context.radius(20)),
            onTap: () {
              _selectSubCategory(index: index - 1, subCategoryId: item.id);
            },
            child: discoverFilterChip(
              context,
              title: item.name,
              selected: state.selectedSubCategoryIndex == index - 1,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubCategoryPaginationLoader(BuildContext context) {
    return SizedBox(
      width: context.wp(12),
      child: Center(
        child: SizedBox(
          width: context.wp(5),
          height: context.wp(5),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.appTheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildProducts(BuildContext context, DiscoverProductsState state) {
    if (state.loadingProducts) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: context.hp(8)),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (state.products.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(top: context.hp(5)),
          child: Column(
            children: [
              AppLottie(
                asset: AppLottieAssets.notFound,
                height: context.hp(20),
              ),
              SizedBox(height: context.hp(1)),
              Text(
                'No Products Found',
                style: TextStyle(
                  color: context.appTheme.textPrimary,
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const int columns = 3;
        final double spacing = context.wp(1.5);
        final double cellWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final double cellHeight = discoverProductCardHeight(context, cellWidth);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: state.products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: context.hp(1.5),
            mainAxisExtent: cellHeight,
          ),
          itemBuilder: (context, index) {
            final product = state.products[index];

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
                listenWhen: (previous, current) {
                  return previous.itemCount != current.itemCount;
                },
                listener: (quantityContext, quantityState) {
                  if (quantityState.productId == null) {
                    return;
                  }

                  _updateProductCount(
                    productId: quantityState.productId ?? '',
                    itemCount: quantityState.itemCount,
                  );

                  context.read<DiscoverProductsBloc>().add(
                    DiscoverProductItemCountUpdated(
                      productId: quantityState.productId!,
                      itemCount: quantityState.itemCount,
                    ),
                  );

                  context.read<CartSummaryCubit>().refresh();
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

                        await context.read<CartSummaryCubit>().refresh();

                        if (result is Map) {
                          final updatedProductId = result['productId']
                              ?.toString();

                          final updatedItemCountValue = result['itemCount'];

                          final updatedItemCount = updatedItemCountValue is num
                              ? updatedItemCountValue.toInt()
                              : null;

                          if (updatedProductId != null &&
                              updatedItemCount != null) {
                            _updateProductCount(
                              productId: updatedProductId,
                              itemCount: updatedItemCount,
                            );

                            context.read<DiscoverProductsBloc>().add(
                              DiscoverProductItemCountUpdated(
                                productId: updatedProductId,
                                itemCount: updatedItemCount,
                              ),
                            );
                          }
                        }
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
      },
    );
  }

  Widget _buildProductPaginationLoader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.hp(2)),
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        _popWithResult();
      },
      child: BlocConsumer<DiscoverProductsBloc, DiscoverProductsState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            AppToast.error(context, state.errorMessage!);
          }
        },
        builder: (context, state) {
          return SafeArea(
            top: false,
            child: Scaffold(
              backgroundColor: context.appTheme.background,
              appBar: AppAppBar(
                onBackTap: _popWithResult,
                title: widget.category,
                actions: [
                  if (!state.loadingProducts)
                    Padding(
                      padding: EdgeInsets.only(right: context.wp(3)),
                      child: IconButton(
                        onPressed: () {
                          showFilterBottomSheet(context, state);
                        },
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                ],
              ),
              body: state.loadingSubCategories
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Positioned.fill(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            padding: EdgeInsets.fromLTRB(
                              context.wp(2.5),
                              context.hp(1.5),
                              context.wp(2.5),
                              context.hp(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSubCategories(context, state),
                                SizedBox(height: context.hp(2)),
                                _buildProducts(context, state),
                                if (state.productsPaginationLoading)
                                  _buildProductPaginationLoader(context),
                                SizedBox(height: context.hp(2)),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: context.wp(5),
                          right: context.wp(5),
                          bottom: context.hp(1.5),
                          child:
                              BlocBuilder<CartSummaryCubit, CartSummaryState>(
                                builder: (context, cartState) {
                                  if (cartState.productCount <= 0) {
                                    return const SizedBox.shrink();
                                  }

                                  return AppCartSummary(
                                    images:
                                        AppPreferences.getCartProductImages(),
                                    onTap: () async {
                                      final result = await context.push(
                                        AppRoutes.cart,
                                        extra: true,
                                      );

                                      if (!context.mounted) {
                                        return;
                                      }

                                      if (result is Map &&
                                          result['products'] is List) {
                                        final products =
                                            result['products'] as List;

                                        for (final item in products) {
                                          if (item is! Map) {
                                            continue;
                                          }

                                          final productId = item['productId']
                                              ?.toString();

                                          final itemCountValue =
                                              item['itemCount'];

                                          final itemCount =
                                              itemCountValue is num
                                              ? itemCountValue.toInt()
                                              : null;

                                          if (productId == null ||
                                              itemCount == null) {
                                            continue;
                                          }

                                          context
                                              .read<DiscoverProductsBloc>()
                                              .add(
                                                DiscoverProductItemCountUpdated(
                                                  productId: productId,
                                                  itemCount: itemCount,
                                                ),
                                              );
                                        }
                                      }

                                      await context
                                          .read<CartSummaryCubit>()
                                          .refresh();
                                    },
                                  );
                                },
                              ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}