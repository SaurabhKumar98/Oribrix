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

  void _onScroll() {
    if (!_scrollController.hasClients) return;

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
  }) {
    _selectedBrands = brands;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _rating = rating;
    _expressDelivery = expressDelivery;

    context.read<DiscoverProductsBloc>().add(
      DiscoverProductsLoaded(
        categoryId: widget.categoryId,
        subCategoryId: _getSelectedSubCategoryId(),
        brands: _selectedBrands.isEmpty ? null : _selectedBrands,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        expressDelivery: _expressDelivery,
      ),
    );
  }

  void _clearFilters() {
    _selectedBrands.clear();
    _minPrice = null;
    _maxPrice = null;
    _rating = null;
    _expressDelivery = null;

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

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: state.products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: context.wp(1.5),
        mainAxisSpacing: context.hp(1.5),
        mainAxisExtent: context.hp(23),
      ),
      itemBuilder: (context, index) {
        final product = state.products[index];

        return BlocProvider<QuantitySelectorBloc>(
          create: (_) => sl<QuantitySelectorBloc>()
            ..add(
              QuantityInitialized(
                productId: product.productId,
                quantity: product.itemCount,
              ),
            ),
          child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
            builder: (quantityContext, quantityState) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await context.push(
                    AppRoutes.productDetails,
                    extra: {'productId': product.productId},
                  );
                  if (!context.mounted) return;
                  await context.read<CartSummaryCubit>().refresh();
                  context.read<DiscoverProductsBloc>().add(
                    DiscoverProductsLoaded(
                      categoryId: widget.categoryId,
                      subCategoryId: _getSelectedSubCategoryId(),
                    ),
                  );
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
    return BlocConsumer<DiscoverProductsBloc, DiscoverProductsState>(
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
                        child: BlocBuilder<CartSummaryCubit, CartSummaryState>(
                          builder: (context, cartState) {
                            if (cartState.productCount <= 0) {
                              return const SizedBox.shrink();
                            }
                            return AppCartSummary(
                              images: AppPreferences.getCartProductImages(),
                              onTap: () {
                                context.push(AppRoutes.cart, extra: true);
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
    );
  }
}
