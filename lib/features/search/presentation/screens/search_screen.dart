import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';
import 'package:housizy/features/search/presentation/bloc/search_bloc.dart';
import 'package:housizy/features/search/presentation/bloc/search_event.dart';
import 'package:housizy/features/search/presentation/bloc/search_state.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SearchBloc>(
          create: (_) =>
              SearchBloc(sl<SearchRepository>())
                ..add(const SearchInitialLoaded()),
        ),
        BlocProvider<CartSummaryCubit>(
          create: (_) => sl<CartSummaryCubit>()..refresh(),
        ),
      ],
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  final Map<String, int> _updatedProductCounts = {};

  bool _isPopping = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _updateProductCount({
    required String productId,
    required int itemCount,
  }) {
    if (productId.isEmpty) {
      return;
    }

    _updatedProductCounts[productId] = itemCount;
  }

  void _popWithResult() {
    if (_isPopping || !mounted) {
      return;
    }

    _isPopping = true;

    final products = _updatedProductCounts.entries
        .map((entry) => {'productId': entry.key, 'itemCount': entry.value})
        .toList();

    context.pop({'products': products});
  }

  Future<void> _openProductDetails(
    BuildContext quantityContext,
    dynamic product,
  ) async {
    final result = await context.push(
      AppRoutes.productDetails,
      extra: {'productId': product.productId},
    );

    if (!mounted) {
      return;
    }

    if (result is Map) {
      final productId = result['productId']?.toString();
      final itemCountValue = result['itemCount'];

      final itemCount = itemCountValue is num ? itemCountValue.toInt() : null;

      if (productId != null && productId.isNotEmpty && itemCount != null) {
        _updateProductCount(productId: productId, itemCount: itemCount);

        if (productId == product.productId && quantityContext.mounted) {
          quantityContext.read<QuantitySelectorBloc>().add(
            QuantityInitialized(productId: productId, quantity: itemCount),
          );
        }
      }
    }

    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openCart() async {
    final result = await context.push(AppRoutes.cart, extra: true);

    if (!mounted) {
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

        final itemCount = itemCountValue is num ? itemCountValue.toInt() : null;

        if (productId == null || itemCount == null) {
          continue;
        }

        _updateProductCount(productId: productId, itemCount: itemCount);
      }
    }

    await context.read<CartSummaryCubit>().refresh();
  }

  void _onSearchChanged(String value) {
    setState(() {});

    _debounce?.cancel();

    final query = value.trim();

    if (query.length <= 3) {
      context.read<SearchBloc>().add(const SearchProductsRequested(''));
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) {
        return;
      }

      context.read<SearchBloc>().add(SearchProductsRequested(query));
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();

    setState(() {});

    context.read<SearchBloc>().add(const SearchProductsRequested(''));
  }

  void _selectRecentSearch(String search) {
    _debounce?.cancel();

    _searchController.text = search;

    setState(() {});

    context.read<SearchBloc>().add(SearchProductsRequested(search));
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
      child: Scaffold(
        backgroundColor: context.appTheme.background,
        body: Stack(
          children: [
            Column(
              children: [
                _buildSearchHeader(context),
                Expanded(
                  child: BlocBuilder<SearchBloc, SearchState>(
                    builder: (context, state) {
                      final hasQuery = _searchController.text.trim().isNotEmpty;

                      if (hasQuery) {
                        return _buildSearchingContent(context, state);
                      }

                      return _buildInitialContent(context, state);
                    },
                  ),
                ),
              ],
            ),
            Positioned(
              left: context.wp(5),
              right: context.wp(1),
              bottom: context.hp(1),
              child: BlocBuilder<CartSummaryCubit, CartSummaryState>(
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
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: context.hp(6),
        left: context.wp(3),
        right: context.wp(3),
        bottom: context.hp(1.5),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: 0.08),
        border: Border(bottom: BorderSide(color: context.appTheme.border)),
      ),
      child: Container(
        height: context.hp(5.8),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: _popWithResult,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: context.wp(12),
                height: double.infinity,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: context.sp(21),
                  color: context.appTheme.black,
                ),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                enableSuggestions: false,
                autocorrect: false,
                autofocus: true,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                cursorColor: context.appTheme.primary,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search products',
                  hintStyle: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: context.hp(1.7),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (_, value, __) {
                if (value.text.isEmpty) {
                  return SizedBox(width: context.wp(3));
                }

                return Padding(
                  padding: EdgeInsets.only(right: context.wp(2.5)),
                  child: GestureDetector(
                    onTap: _clearSearch,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: context.wp(5),
                      height: context.wp(5),
                      decoration: BoxDecoration(
                        color: context.appTheme.border.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: context.sp(14),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialContent(BuildContext context, SearchState state) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasContinueBrowsing =
        state.lastSearch != null &&
        state.lastSearch!.trim().isNotEmpty &&
        state.lastSearchProducts.isNotEmpty;

    return ListView(
      padding: EdgeInsets.only(top: context.hp(2), bottom: context.hp(3)),
      children: [
        if (state.recentSearches.isNotEmpty)
          _buildRecentSearches(context, state),
        if (state.recentSearches.isNotEmpty && hasContinueBrowsing)
          SizedBox(height: context.hp(2.5)),
        if (hasContinueBrowsing) _buildContinueBrowsing(context, state),
      ],
    );
  }

  Widget _buildSearchingContent(BuildContext context, SearchState state) {
    if (state.searching) {
      return const Center(child: CircularProgressIndicator());
    }

    return _buildSearchResults(context, state);
  }

  Widget _buildSearchResults(BuildContext context, SearchState state) {
    final products = state.products;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Results',
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(1.2)),
          if (products.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(top: context.hp(3)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
              ),
            )
          else
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.only(bottom: context.hp(2)),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: context.wp(1.5),
                  mainAxisSpacing: context.hp(1.5),
                  mainAxisExtent: context.hp(23),
                ),
                itemBuilder: (context, index) {
                  final product = products[index];

                  return _buildProductCard(context, product);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context, SearchState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: state.clearingHistory
                    ? null
                    : () {
                        context.read<SearchBloc>().add(
                          const ClearSearchHistoryRequested(),
                        );
                      },
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(1.2)),
          SizedBox(
            height: context.hp(5.2),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.recentSearches.length,
              separatorBuilder: (_, __) {
                return SizedBox(width: context.wp(2));
              },
              itemBuilder: (context, index) {
                final search = state.recentSearches[index];

                return GestureDetector(
                  onTap: () => _selectRecentSearch(search),
                  child: Container(
                    constraints: BoxConstraints(maxWidth: context.wp(42)),
                    padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(14)),
                      border: Border.all(color: context.appTheme.border),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.black.withValues(alpha: 0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: context.sp(17),
                          color: context.appTheme.textSecondary,
                        ),
                        SizedBox(width: context.wp(2)),
                        Flexible(
                          child: Text(
                            search,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueBrowsing(BuildContext context, SearchState state) {
    final products = state.lastSearchProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Continue Browsing for ${state.lastSearch}',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SizedBox(
          height: context.hp(24),
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, __) {
              return SizedBox(width: context.wp(2.5));
            },
            itemBuilder: (context, index) {
              final product = products[index];

              return SizedBox(
                width: context.wp(28),
                child: _buildProductCard(context, product),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, dynamic product) {
    return BlocProvider<QuantitySelectorBloc>(
      create: (_) => sl<QuantitySelectorBloc>()
        ..add(
          QuantityInitialized(
            productId: product.productId,
            quantity:
                _updatedProductCounts[product.productId] ?? product.itemCount,
          ),
        ),
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) {
          return previous.itemCount != current.itemCount;
        },
        listener: (quantityContext, quantityState) {
          final productId = quantityState.productId;

          if (productId == null || productId.isEmpty) {
            return;
          }

          _updateProductCount(
            productId: productId,
            itemCount: quantityState.itemCount,
          );
        },
        child: BlocBuilder<QuantitySelectorBloc, QuantitySelectorState>(
          builder: (quantityContext, quantityState) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openProductDetails(quantityContext, product),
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
}
