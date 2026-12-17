import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/features/cart/domain/utils/apply_cart_item_count.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/widgets/rmc_listing_tile.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';
import 'package:housizy/features/search/presentation/bloc/search_bloc.dart';
import 'package:housizy/features/search/presentation/bloc/search_event.dart';
import 'package:housizy/features/search/presentation/bloc/search_state.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SearchBloc>(
      create: (_) =>
          SearchBloc(sl<SearchRepository>())..add(const SearchInitialLoaded()),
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

  /// Bumped after cart/details return so product cards remount with fresh qty.
  int _qtyRevision = 0;

  bool _isPopping = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Logic (unchanged behaviour)
  // ---------------------------------------------------------------------------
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
        applyCartItemCount(context, productId: productId, itemCount: itemCount);

        if (productId == product.productId && quantityContext.mounted) {
          quantityContext.read<QuantitySelectorBloc>().add(
            QuantityInitialized(productId: productId, quantity: itemCount),
          );
        }

        if (mounted) setState(() => _qtyRevision++);
      }
    }

    if (!mounted) return;
    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openCart() async {
    if (!await requireAccount(context) || !mounted) return;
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

        // Missing count = removed from cart → clear card qty.
        final itemCount = itemCountValue is num ? itemCountValue.toInt() : 0;

        if (productId == null || productId.isEmpty) {
          continue;
        }

        _updatedProductCounts[productId] = itemCount;
        applyCartItemCount(context, productId: productId, itemCount: itemCount);
      }

      if (mounted) {
        setState(() => _qtyRevision++);
      }
    }

    if (!mounted) return;
    await context.read<CartSummaryCubit>().refresh();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    final query = value.trim();
    setState(() {});

    if (query.isEmpty) {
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
    _searchController.selection = TextSelection.collapsed(
      offset: search.length,
    );

    setState(() {});

    context.read<SearchBloc>().add(SearchProductsRequested(search));
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        if (ModalRoute.of(context)?.isCurrent != true) {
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
                      final query = _searchController.text.trim();

                      if (query.isEmpty) {
                        return _buildInitialContent(context, state);
                      }

                      if (state.searching || state.activeQuery != query) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return _buildSearchingContent(context, state);
                    },
                  ),
                ),
              ],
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

  // ---------------------------------------------------------------------------
  // Header (same gradient as the home header)
  // ---------------------------------------------------------------------------
  Widget _buildSearchHeader(BuildContext context) {
    final theme = context.appTheme;
    final Color top = theme.navy;
    final Color bottom = Color.lerp(theme.navy, Colors.black, 0.38)!;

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
              context.wp(3.5),
              context.hp(1.2),
              context.wp(3.5),
              context.hp(1.6),
            ),
            child: Container(
              height: context.hp(6.2),
              decoration: BoxDecoration(
                color: theme.white,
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
                  GestureDetector(
                    onTap: _popWithResult,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: context.wp(12),
                      height: double.infinity,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: context.sp(22),
                        color: theme.black,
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
                      cursorColor: theme.navy,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        fontWeight: FontWeight.w500,
                        color: theme.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search "cement"',
                        hintStyle: TextStyle(
                          fontSize: context.sp(14.5),
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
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
                        padding: EdgeInsets.only(right: context.wp(3)),
                        child: GestureDetector(
                          onTap: _clearSearch,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: context.wp(6),
                            height: context.wp(6),
                            decoration: BoxDecoration(
                              color: theme.border.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: context.sp(15),
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared bits
  // ---------------------------------------------------------------------------
  Widget _sectionTitle(BuildContext context, String text, {Widget? trailing}) {
    final theme = context.appTheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: context.sp(16),
          decoration: BoxDecoration(
            color: theme.navy,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: context.wp(2)),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _messageState(
    BuildContext context, {
    required Widget visual,
    required String title,
    required String subtitle,
  }) {
    final theme = context.appTheme;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            visual,
            SizedBox(height: context.hp(1.2)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.6)),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12.5),
                height: 1.4,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconCircle(BuildContext context, IconData icon) {
    final theme = context.appTheme;

    return Container(
      width: context.wp(20),
      height: context.wp(20),
      decoration: BoxDecoration(
        color: theme.navy.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: context.sp(34), color: theme.navy),
    );
  }

  // ---------------------------------------------------------------------------
  // States
  // ---------------------------------------------------------------------------
  Widget _buildInitialContent(BuildContext context, SearchState state) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasRecent = state.recentSearches.isNotEmpty;
    final hasContinueBrowsing =
        state.lastSearch != null &&
        state.lastSearch!.trim().isNotEmpty &&
        state.lastSearchProducts.isNotEmpty;

    if (!hasRecent && !hasContinueBrowsing) {
      return _messageState(
        context,
        visual: _iconCircle(context, Icons.search_rounded),
        title: 'Search for products',
        subtitle: 'Try cement, bricks, paint, tiles or pipes.',
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(top: context.hp(2), bottom: context.hp(12)),
      children: [
        if (hasRecent) _buildRecentSearches(context, state),
        if (hasRecent && hasContinueBrowsing) SizedBox(height: context.hp(2.5)),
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
    final listings = state.rmcListings;
    final productsHaveMore = rmcHasMore(
      pagination: state.productPagination,
      itemCount: products.length,
    );
    final listingsHaveMore = rmcHasMore(
      pagination: state.rmcPagination,
      itemCount: listings.length,
    );

    if (products.isEmpty && listings.isEmpty) {
      return _messageState(
        context,
        visual: AppLottie(
          asset: AppLottieAssets.notFound,
          height: context.hp(20),
        ),
        title: 'No products found',
        subtitle: 'Try a different keyword or check the spelling.',
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels <
            notification.metrics.maxScrollExtent - 300) {
          return false;
        }
        if ((!productsHaveMore && !listingsHaveMore) ||
            state.isProductsLoadingMore ||
            state.isRmcLoadingMore) {
          return false;
        }
        context.read<SearchBloc>().add(const SearchResultsLoadMore());
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (products.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(3.5),
                  context.hp(1.6),
                  context.wp(3.5),
                  context.hp(1.2),
                ),
                child: _sectionTitle(
                  context,
                  'Search results',
                  trailing: Text(
                    '${products.length} item${products.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          if (products.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  const crossAxisCount = 3;
                  final crossSpacing = context.wp(3);
                  final cellWidth =
                      (constraints.crossAxisExtent -
                          crossSpacing * (crossAxisCount - 1)) /
                      crossAxisCount;
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: crossSpacing,
                      mainAxisSpacing: context.hp(1.2),
                      mainAxisExtent: discoverProductCardHeight(
                        context,
                        cellWidth,
                      ),
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildProductCard(context, products[index]);
                    }, childCount: products.length),
                  );
                },
              ),
            ),
          if (listings.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(3.5),
                  context.hp(2),
                  context.wp(3.5),
                  context.hp(1.2),
                ),
                child: _sectionTitle(context, 'Ready-mix concrete'),
              ),
            ),
          if (listings.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: context.hp(1.1)),
                    child: RmcListingTile(listing: listings[index]),
                  );
                }, childCount: listings.length),
              ),
            ),
          if (state.isProductsLoadingMore || state.isRmcLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: context.hp(12))),
        ],
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context, SearchState state) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            context,
            'Recent searches',
            trailing: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: state.clearingHistory
                  ? null
                  : () {
                      context.read<SearchBloc>().add(
                        const ClearSearchHistoryRequested(),
                      );
                    },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(0.5)),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w700,
                    color: theme.navy,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: context.hp(1.2)),
          Wrap(
            spacing: context.wp(2),
            runSpacing: context.hp(1),
            children: [
              for (final search in state.recentSearches)
                InkWell(
                  onTap: () => _selectRecentSearch(search),
                  borderRadius: BorderRadius.circular(context.radius(20)),
                  child: Container(
                    constraints: BoxConstraints(maxWidth: context.wp(44)),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3.2),
                      vertical: context.hp(0.9),
                    ),
                    decoration: BoxDecoration(
                      color: theme.white,
                      borderRadius: BorderRadius.circular(context.radius(20)),
                      border: Border.all(color: theme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: context.sp(16),
                          color: theme.textSecondary,
                        ),
                        SizedBox(width: context.wp(1.8)),
                        Flexible(
                          child: Text(
                            search,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(12.5),
                              fontWeight: FontWeight.w600,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueBrowsing(BuildContext context, SearchState state) {
    final products = state.lastSearchProducts;
    final cardWidth = context.wp(30);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: _sectionTitle(
            context,
            'Continue browsing for "${state.lastSearch}"',
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        SizedBox(
          height: discoverProductCardHeight(context, cardWidth) + context.hp(1),
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, __) => SizedBox(width: context.wp(3)),
            itemBuilder: (context, index) {
              final product = products[index];

              return SizedBox(
                width: cardWidth,
                child: _buildProductCard(context, product),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Product card (logic unchanged)
  // ---------------------------------------------------------------------------
  Widget _buildProductCard(BuildContext context, dynamic product) {
    final initialCount =
        _updatedProductCounts[product.productId] ?? product.itemCount;

    return BlocProvider<QuantitySelectorBloc>(
      key: ValueKey('${product.productId}_${initialCount}_$_qtyRevision'),
      create: (_) => sl<QuantitySelectorBloc>()
        ..add(
          QuantityInitialized(
            productId: product.productId,
            quantity: initialCount,
          ),
        ),
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) =>
            previous.isLoading &&
            !current.isLoading &&
            current.errorMessage == null,
        listener: (quantityContext, quantityState) {
          final productId = quantityState.productId;

          if (productId == null || productId.isEmpty) {
            return;
          }

          _updateProductCount(
            productId: productId,
            itemCount: quantityState.itemCount,
          );
          applyCartItemCount(
            context,
            productId: productId,
            itemCount: quantityState.itemCount,
          );
          quantityContext.read<CartSummaryCubit>().refresh();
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
