import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_delivery_location_bottom_sheet.dart';
import 'package:housizy/core/utils/app_see_all_button.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/domain/utils/apply_cart_item_count.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/best_sellers/best_sellers_section.dart';
import 'package:housizy/features/home/presentation/widgets/home/category_bento_grid.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_header.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_product_rails.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_rmc_section.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_tone.dart';
import 'package:housizy/features/home/presentation/widgets/home/order_delivery_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/site_starter_deal_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/trending_products_carousel.dart';
import 'package:housizy/features/home/presentation/widgets/home/why_u_choose.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // HomeBloc is provided by DashboardScreen so Discover can update it too.
    return const _HomeView();
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  static bool _locationSheetHandled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialLocation();
    });
  }

  void _syncCartQuantitiesFromCart() {
    if (!mounted) return;
    context.read<HomeBloc>().add(const HomeCartQuantitiesSynced());
  }

  Future<void> _openWhatsApp() async {
    const phoneNumber = '919044442306';
    const name = 'Oribrix Support';

    final message = Uri.encodeComponent(
      'Hi $name, I need help regarding my order.',
    );
    final url = Uri.parse('https://wa.me/$phoneNumber?text=$message');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      AppToast.error(context, 'WhatsApp is not installed');
    }
  }

  Future<void> _checkInitialLocation() async {
    if (!mounted || _locationSheetHandled) return;

    _locationSheetHandled = true;
    if (!GuestAccess.isSignedIn) return;
    final bool hasLocation = AppPreferences.hasSelectedLocation();
    if (hasLocation) return;

    await AppDeliveryLocationBottomSheet.show(
      context,
      onAddAddress: () async {
        if (!mounted) return;
        await context.push(AppRoutes.addAddress);
      },
      onUseLiveLocation: (prefill) async {
        if (!mounted) return;
        await context.push(AppRoutes.addAddress, extra: prefill);
      },
    );
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<HomeBloc>();
    bloc.add(const HomeRefreshed());

    try {
      await bloc.stream
          .firstWhere((s) => !s.isLoading)
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  void _applyReturnedProducts(dynamic result) {
    if (result is! Map || result['products'] is! List) return;

    for (final item in result['products'] as List) {
      if (item is! Map) continue;

      final productId = item['productId']?.toString();
      if (productId == null || productId.isEmpty) continue;

      final count = item['itemCount'];
      final itemCount = count is num ? count.toInt() : 0;

      debugPrint(
        'HOME APPLY CART => productId=$productId itemCount=$itemCount',
      );

      applyCartItemCount(context, productId: productId, itemCount: itemCount);
    }
  }

  Future<void> _openProductDetails(
    BuildContext? quantityContext,
    String productId,
  ) async {
    final result = await context.push(
      AppRoutes.productDetails,
      extra: {'productId': productId},
    );

    if (!mounted) return;

    if (result is Map) {
      final id = result['productId']?.toString();
      final count = result['itemCount'];
      final itemCount = count is num ? count.toInt() : 0;

      if (id != null && id.isNotEmpty) {
        applyCartItemCount(context, productId: id, itemCount: itemCount);

        if (id == productId &&
            quantityContext != null &&
            quantityContext.mounted) {
          quantityContext.read<QuantitySelectorBloc>().add(
            QuantityInitialized(productId: id, quantity: itemCount),
          );
        }
      }
    }

    if (!mounted) return;
    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openCart() async {
    if (!await requireAccount(context) || !mounted) return;
    final result = await context.push(AppRoutes.cart, extra: true);
    if (!mounted) return;

    _applyReturnedProducts(result);
    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openCategory(
    String categoryId,
    String title,
    String image,
  ) async {
    final result = await context.push(
      AppRoutes.discoverProducts,
      extra: {'categoryId': categoryId, 'title': title, 'image': image},
    );
    if (!mounted) return;

    _applyReturnedProducts(result);
    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _onBannerTap(BroadCast banner) async {
    final hint = banner.screenHint;
    final params = hint?.params ?? const <String, dynamic>{};

    switch (banner.target) {
      case 'CATEGORY':
        final categoryId =
            params['categoryId']?.toString() ?? banner.referenceId;
        if (categoryId == null || categoryId.isEmpty) return;

        final title =
            params['categoryName']?.toString() ??
            banner.categoryName ??
            hint?.title ??
            '';

        await _openCategory(
          categoryId,
          title,
          banner.images.isNotEmpty ? banner.images.first : '',
        );
        break;

      case 'PRODUCT':
        final productId = params['productId']?.toString() ?? banner.referenceId;
        if (productId == null || productId.isEmpty) return;

        await _openProductDetails(null, productId);
        break;

      default:
        await _openExternalUrl(banner.url);
    }
  }

  Widget _buildTopSection(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeToneBuilder(
            builder: (context, tone) {
              final bg = context.appTheme.background;

              return Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: context.hp(0.5)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tone.tint(bg), bg],
                  ),
                ),
                child: BlocBuilder<HomeBloc, HomeState>(
                  buildWhen: (p, c) => p.broadCastData != c.broadCastData,
                  builder: (context, state) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
                      child: SiteStarterDealCard(
                        broadCastData: state.broadCastData,
                        onBannerTap: _onBannerTap,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SizedBox(height: context.hp(1.5)),
        ],
      ),
    );
  }

  Widget _buildBestSellers(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: context.hp(1)),
          BestSellersSection(
            onViewAll: () => context.read<DashboardCubit>().changeTab(1),
          ),
          SizedBox(height: context.hp(2)),
        ],
      ),
    );
  }

  Widget _buildCategoriesHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
            child: homeSectionTitlewithSubtitle(
              context,
              'Categories',
              'Explore products by category',
            ),
          ),
          SizedBox(height: context.hp(1.25)),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.categories != c.categories,
      builder: (context, state) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
            child: CategoryBentoGrid(
              categories: state.categories,
              onTap: (c) => _openCategory(c.categoryId, c.name, c.image),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoriesSeeAll(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(
          left: context.wp(3.5),
          right: context.wp(3.5),
          top: context.hp(1),
          bottom: context.hp(2),
        ),
        child: AppSeeAllButton(
          onTap: () => context.read<DashboardCubit>().changeTab(1),
        ),
      ),
    );
  }

  Widget _buildOrderAndTrending(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.homeResponse != c.homeResponse,
      builder: (context, state) {
        final latestOrder = state.data?.latestOrder;
        final hasLatestOrder = latestOrder != null && latestOrder.id.isNotEmpty;
        final trending = state.trending;

        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasLatestOrder) ...[
                orderDeliveryCard(context, latestOrder),
                SizedBox(height: context.hp(2)),
              ],
              if (trending.isNotEmpty) ...[
                TrendingProductsCarousel(
                  products: trending,
                  isLoadingMore: false,
                  onLoadMore: () {},
                  onProductTap: (productId) =>
                      _openProductDetails(null, productId),
                ),
                SizedBox(height: context.hp(2)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSmallPrices(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.homeResponse != c.homeResponse,
      builder: (context, state) {
        final items = state.data?.smallPrices ?? const [];
        if (items.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: context.hp(2.5)),
            child: HomeProductRail(
              title: 'Small prices. Big builds.',
              products: items,
              cardWidthFactor: 36,
              heightFactor: 30,
              indicator: RailIndicator.bar,
              onViewAll: () => context.read<DashboardCubit>().changeTab(1),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommended(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.homeResponse != c.homeResponse,
      builder: (context, state) {
        final items = state.data?.recommended ?? const [];
        if (items.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: context.hp(2.5)),
            child: HomeProductRail(
              title: 'Recommended for You',
              products: items,
              cardWidthFactor: 42,
              heightFactor: 28,
              indicator: RailIndicator.dots,
              onViewAll: () => context.read<DashboardCubit>().changeTab(1),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWhyChooseUs(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(bottom: context.hp(2.5)),
        child: const WhyChooseUs(),
      ),
    );
  }

  Widget _buildNewArrivals(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.homeResponse != c.homeResponse,
      builder: (context, state) {
        final items = state.data?.newArrivals ?? const [];
        if (items.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: HomeProductRail(
            title: 'New Arrivals',
            products: items,
            cardWidthFactor: 42,
            heightFactor: 28,
            indicator: RailIndicator.dots,
            onViewAll: () => context.read<DashboardCubit>().changeTab(1),
          ),
        );
      },
    );
  }

  Widget _buildProductFeed(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.data?.products != current.data?.products,
      builder: (context, state) {
        final products = state.data?.products ?? const [];
        if (products.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final side = context.wp(3.5);
        final gap = context.wp(2);
        final cellWidth =
            (MediaQuery.sizeOf(context).width - side * 2 - gap * 2) / 3;
        // Image stays square; name and price sit just under it.
        final cellHeight = cellWidth + context.hp(8.2);

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(
            side,
            context.hp(1.5),
            side,
            context.hp(1),
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: context.hp(1.2)),
                  child: Text(
                    'Others',
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w800,
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                ),
              ),
              SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: context.hp(1.2),
                  crossAxisSpacing: gap,
                  mainAxisExtent: cellHeight,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final product = products[index];
                  return HomeProductCard(
                    key: ValueKey('${product.productId}_${product.itemCount}'),
                    product: product,
                    compact: true,
                  );
                }, childCount: products.length),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedLoader(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.isPaginationLoading != current.isPaginationLoading ||
          previous.hasMore != current.hasMore ||
          previous.data?.products != current.data?.products,
      builder: (context, state) {
        final hasProducts = state.data?.products.isNotEmpty ?? false;
        if (state.isPaginationLoading) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(2)),
              child: Center(
                child: SizedBox(
                  width: context.wp(6),
                  height: context.wp(6),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: context.appTheme.primary,
                  ),
                ),
              ),
            ),
          );
        }
        if (!hasProducts || state.hasMore) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(6),
              context.hp(1.2),
              context.wp(6),
              context.hp(1),
            ),
            child: Text(
              "You've explored all products",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return RefreshIndicator(
      color: context.appTheme.primary,
      backgroundColor: context.appTheme.background,
      onRefresh: _onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis != Axis.vertical) return false;
          final metrics = notification.metrics;
          if (metrics.pixels < metrics.maxScrollExtent - 480) return false;
          context.read<HomeBloc>().add(const HomeFeedLoadMore());
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 600,
          slivers: [
            _buildTopSection(context),
            _buildBestSellers(context),
            _buildCategoriesHeader(context),
            _buildCategoriesGrid(context),
            _buildCategoriesSeeAll(context),
            _buildOrderAndTrending(context),
            _buildSmallPrices(context),
            _buildRecommended(context),
            _buildWhyChooseUs(context),
            const SliverToBoxAdapter(child: HomeRmcSection()),
            _buildNewArrivals(context),
            _buildProductFeed(context),
            _buildFeedLoader(context),
            SliverToBoxAdapter(child: SizedBox(height: context.hp(16))),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(6)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: context.hp(2)),
            ElevatedButton(
              onPressed: () =>
                  context.read<HomeBloc>().add(const HomeRefreshed()),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeState state) {
    final bool firstLoad = state.homeResponse == null && state.isLoading;
    final bool failed =
        state.homeResponse == null &&
        !state.isLoading &&
        (state.errorMessage ?? '').isNotEmpty;

    Widget content;
    if (firstLoad) {
      content = const _HomeSkeleton();
    } else if (failed) {
      content = _buildError(context, state.errorMessage!);
    } else {
      content = _buildContent(context);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Column(
            children: [
              homeHeader(context, notificationCount: '0'),
              Expanded(child: content),
            ],
          ),
        ),
        Positioned(
          right: context.wp(2.5),
          bottom: cartFabBottomOffset(context),
          child: _FloatingActions(
            showWhatsApp: !firstLoad,
            onWhatsApp: _openWhatsApp,
            onCart: _openCart,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashboardCubit, int>(
      listenWhen: (prev, curr) => prev != 0 && curr == 0,
      listener: (_, __) => _syncCartQuantitiesFromCart(),
      child: BlocBuilder<HomeBloc, HomeState>(
        buildWhen: (p, c) =>
            p.homeResponse != c.homeResponse ||
            p.isLoading != c.isLoading ||
            p.isPaginationLoading != c.isPaginationLoading ||
            p.hasMore != c.hasMore ||
            p.errorMessage != c.errorMessage,
        builder: (context, state) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            body: _buildBody(context, state),
          );
        },
      ),
    );
  }
}

class _FloatingActions extends StatelessWidget {
  const _FloatingActions({
    required this.showWhatsApp,
    required this.onWhatsApp,
    required this.onCart,
  });

  final bool showWhatsApp;
  final VoidCallback onWhatsApp;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryCubit, CartSummaryState>(
      buildWhen: (p, c) => p.productCount != c.productCount,
      builder: (context, cartState) {
        final hasCart = cartState.productCount > 0;

        return SizedBox(
          width: context.wp(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showWhatsApp) _whatsAppButton(context),
              if (showWhatsApp && hasCart) SizedBox(height: context.hp(1.5)),
              if (hasCart)
                AppCartSummary(
                  images: AppPreferences.getCartProductImages(),
                  onTap: onCart,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _whatsAppButton(BuildContext context) {
    return GestureDetector(
      onTap: onWhatsApp,
      child: Container(
        width: context.wp(11),
        height: context.wp(11),
        decoration: BoxDecoration(
          color: context.appTheme.success,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.appTheme.black.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: SizedBox(
            width: context.wp(8),
            height: context.wp(8),
            child: Image.asset('assets/images/social.png', fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  Widget _sectionHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
      child: Row(
        children: [
          _Bone(width: 4, height: context.sp(34), radius: 4),
          SizedBox(width: context.wp(2.5)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bone(width: context.wp(32), height: context.sp(16)),
              SizedBox(height: context.hp(0.8)),
              _Bone(width: context.wp(46), height: context.sp(11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _categoryBone(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth;

        return Column(
          children: [
            _Bone(width: size, height: size, radius: 18),
            SizedBox(height: context.hp(0.8)),
            _Bone(width: size * 0.7, height: 10),
          ],
        );
      },
    );
  }

  Widget _productBone(BuildContext context, double cellWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Bone(width: cellWidth, height: cellWidth * 0.9, radius: 16),
        SizedBox(height: context.hp(1)),
        _Bone(width: cellWidth * 0.55, height: 14),
        SizedBox(height: context.hp(0.8)),
        _Bone(width: cellWidth * 0.9, height: 10),
        SizedBox(height: context.hp(0.5)),
        _Bone(width: cellWidth * 0.6, height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: _Shimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.hp(2)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
                child: _Bone(
                  width: double.infinity,
                  height: context.hp(18),
                  radius: 22,
                ),
              ),
              SizedBox(height: context.hp(2.4)),
              _sectionHeader(context),
              SizedBox(height: context.hp(1.6)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: 8,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: context.hp(0.6),
                    crossAxisSpacing: context.wp(2),
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) => _categoryBone(context),
                ),
              ),
              SizedBox(height: context.hp(2.6)),
              _sectionHeader(context),
              SizedBox(height: context.hp(1.2)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const crossAxisCount = 3;
                    final crossSpacing = context.wp(3);
                    final cellWidth =
                        (constraints.maxWidth -
                            crossSpacing * (crossAxisCount - 1)) /
                        crossAxisCount;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: 6,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: context.hp(1.2),
                        crossAxisSpacing: crossSpacing,
                        mainAxisExtent: discoverProductCardHeight(
                          context,
                          cellWidth,
                        ),
                      ),
                      itemBuilder: (context, index) =>
                          _productBone(context, cellWidth),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _Bone({this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _Shimmer extends StatefulWidget {
  final Widget child;
  const _Shimmer({required this.child});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final Color base = Color.lerp(theme.background, theme.border, 0.8)!;
    final Color highlight = Color.lerp(base, theme.white, 0.85)!;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              transform: _SlideGradientTransform(_controller.value * 2 - 1),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlideGradientTransform extends GradientTransform {
  final double slide;
  const _SlideGradientTransform(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slide, 0, 0);
  }
}
