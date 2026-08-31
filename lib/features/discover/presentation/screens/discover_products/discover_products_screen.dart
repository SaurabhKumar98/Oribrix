import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/core/widget/horizontal_pagination.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_filter_chip.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/filters/discover_filter_bottomsheet.dart';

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
    return BlocProvider(
      create: (_) => DiscoverProductsBloc(sl<DiscoverProductsRepository>())
        ..add(DiscoverSubCategoriesLoaded(categoryId))
        ..add(DiscoverProductsLoaded(categoryId: categoryId)),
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
      height: context.hp(4),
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (
                int index = 0;
                index < state.products.length;
                index += 2
              ) ...[
                discoverProductCard(context, state.products[index]),
                if (index + 2 < state.products.length)
                  SizedBox(height: context.hp(1.5)),
              ],
            ],
          ),
        ),
        SizedBox(width: context.wp(3.5)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: context.hp(3.5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (
                  int index = 1;
                  index < state.products.length;
                  index += 2
                ) ...[
                  discoverProductCard(context, state.products[index]),
                  if (index + 2 < state.products.length)
                    SizedBox(height: context.hp(2.2)),
                ],
              ],
            ),
          ),
        ),
      ],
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
                : SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(1.5),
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
        );
      },
    );
  }
}
