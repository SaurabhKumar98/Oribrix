import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';

class BrandWiseProductsScreen extends StatefulWidget {
  final String brandId;
  final String brandName;

  const BrandWiseProductsScreen({
    super.key,
    required this.brandId,
    required this.brandName,
  });

  @override
  State<BrandWiseProductsScreen> createState() =>
      _BrandWiseProductsScreenState();
}

class _BrandWiseProductsScreenState extends State<BrandWiseProductsScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _scrollController = ScrollController();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ProductDetailsBloc>().add(
        BrandWiseProductsInitialLoaded(brandId: widget.brandId),
      );
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();

    _searchController.dispose();

    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<ProductDetailsBloc>().add(
        BrandWiseProductsLoadMore(brandId: widget.brandId),
      );
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;

      context.read<ProductDetailsBloc>().add(
        ProductBrandWiseSearchChanged(brandId: widget.brandId, query: value),
      );
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();

    _searchController.clear();

    context.read<ProductDetailsBloc>().add(
      ProductBrandWiseSearchChanged(brandId: widget.brandId, query: ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: context.appTheme.background,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: context.sp(20),
            color: context.appTheme.textPrimary,
          ),
        ),

        title: Text(
          widget.brandName,
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
      ),

      body: Column(
        children: [
          _buildSearchBar(context),

          SizedBox(height: context.hp(1)),

          Expanded(
            child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
              builder: (context, state) {
                return _buildContent(context, state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      child: Container(
        height: context.hp(6),

        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(
            color: context.appTheme.textSecondary.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.shadow.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,

          style: TextStyle(
            fontSize: context.sp(14),
            color: context.appTheme.textPrimary,
          ),

          decoration: InputDecoration(
            hintText: 'Search products...',

            hintStyle: TextStyle(
              fontSize: context.sp(14),
              color: context.appTheme.textSecondary,
            ),

            prefixIcon: Icon(
              Icons.search_rounded,
              size: context.sp(22),
              color: context.appTheme.textSecondary,
            ),

            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,

              builder: (context, value, child) {
                if (value.text.isEmpty) {
                  return const SizedBox.shrink();
                }

                return IconButton(
                  onPressed: _clearSearch,
                  icon: Icon(
                    Icons.close_rounded,
                    size: context.sp(20),
                    color: context.appTheme.textSecondary,
                  ),
                );
              },
            ),

            border: InputBorder.none,

            contentPadding: EdgeInsets.symmetric(
              vertical: context.hp(1.8),
              horizontal: context.wp(3),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProductDetailsState state) {
    if (state.brandWiseProductsLoading) {
      return _buildLoadingGrid(context);
    }

    if (state.errorMessage != null && state.brandWiseProductsData.isEmpty) {
      return _buildError(context, state.errorMessage!);
    }

    final products = state.brandWiseProductsData;

    if (products.isEmpty) {
      return _buildEmpty(context);
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProductDetailsBloc>().add(
          BrandWiseProductsInitialLoaded(brandId: widget.brandId),
        );
      },

      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),

        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.wp(4),
              context.hp(1),
              context.wp(4),
              context.hp(2),
            ),

            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                // return discoverProductCard(context, products[index]);
              }, childCount: products.length),

              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: context.wp(3),
                mainAxisSpacing: context.hp(1.5),
                childAspectRatio: 0.62,
              ),
            ),
          ),

          if (state.isBrandWiseProductsPaginationLoading)
            SliverPadding(
              padding: EdgeInsets.only(bottom: context.hp(3)),

              sliver: const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
            ),

          if (!state.hasbrandWiseProductsMore && products.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.only(bottom: context.hp(3)),

              sliver: SliverToBoxAdapter(
                child: Center(
                  child: Text(
                    'No more products',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingGrid(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(1),
        context.wp(4),
        context.hp(2),
      ),

      physics: const NeverScrollableScrollPhysics(),

      itemCount: 6,

      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: context.wp(3),
        mainAxisSpacing: context.hp(1.5),
        childAspectRatio: 0.62,
      ),

      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(18)),
          ),

          child: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final hasSearch = _searchController.text.trim().isNotEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasSearch ? Icons.search_off_rounded : Icons.inventory_2_outlined,

              size: context.sp(55),

              color: context.appTheme.textSecondary,
            ),

            SizedBox(height: context.hp(2)),

            Text(
              hasSearch ? 'No products found' : 'No products available',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.8)),

            Text(
              hasSearch
                  ? 'Try searching with a different product name.'
                  : 'There are no products available for this brand.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(55),
              color: context.appTheme.primary,
            ),

            SizedBox(height: context.hp(2)),

            Text(
              'Something went wrong',

              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.8)),

            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            ElevatedButton(
              onPressed: () {
                context.read<ProductDetailsBloc>().add(
                  BrandWiseProductsInitialLoaded(brandId: widget.brandId),
                );
              },

              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
