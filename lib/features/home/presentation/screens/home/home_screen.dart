import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/services/notifications/notification_navigation.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_delivery_location_bottom_sheet.dart';
import 'package:housizy/core/utils/app_see_all_button.dart';
import 'package:housizy/core/widget/app_cart_summary.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/best_sellers/best_sellers_section.dart';
import 'package:housizy/features/home/presentation/widgets/home/category_grid_item.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_header.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_tone.dart';
import 'package:housizy/features/home/presentation/widgets/home/order_delivery_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/site_starter_deal_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/trending_products_carousel.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(
          create: (_) {
            final bloc = HomeBloc(sl<HomeRepository>());

            bloc.add(const HomeInitialLoaded());
            bloc.add(const BestSellersInitialLoaded());
            bloc.add(const BroadCastInitialLoaded());
            bloc.add(const HomeCategoryWiseProductsLoaded());

            return bloc;
          },
        ),
        BlocProvider<CartSummaryCubit>(
          create: (_) => sl<CartSummaryCubit>()..getCartSummary(),
        ),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  late final ScrollController _scrollController;

  static bool _locationSheetHandled = false;

  static const Duration _loadTimeout = Duration(seconds: 10);

  bool _initialLoadDone = false;
  bool _loadTimedOut = false;
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _loadTimer = Timer(_loadTimeout, () {
      if (!mounted || _initialLoadDone) {
        return;
      }

      setState(() {
        _loadTimedOut = true;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationNavigation.instance.markHomeReady();
      _checkInitialLocation();
    });
  }

  bool _isInitialLoading(HomeState state) {
    if (_initialLoadDone || _loadTimedOut) {
      return false;
    }

    final bool loading =
        state.data == null ||
        state.isBestSellersLoading ||
        state.isCategoryWiseLoading;

    if (!loading) {
      _initialLoadDone = true;
      _loadTimer?.cancel();
      return false;
    }

    return true;
  }

  Future<void> _openWhatsApp() async {
    const phoneNumber = '919044442306';
    const name = 'Oribrix Support';

    final message = Uri.encodeComponent(
      'Hi $name, I need help regarding my order.',
    );

    final whatsappUrl = Uri.parse('https://wa.me/$phoneNumber?text=$message');

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) {
        return;
      }
      AppToast.error(context, 'WhatsApp is not installed');
    }
  }

  Future<void> _checkInitialLocation() async {
    if (!mounted || _locationSheetHandled) {
      return;
    }

    final bool hasLocation = AppPreferences.hasSelectedLocation();

    _locationSheetHandled = true;

    if (hasLocation) {
      return;
    }

    await AppDeliveryLocationBottomSheet.show(
      context,
      onAddressSelected: (_) {
        if (!mounted) {
          return;
        }

        context.push(AppRoutes.addAddress);
      },
    );
  }

  void _onScroll() {
    _maybeLoadMore();
  }

  void _maybeLoadMore() {
    if (!mounted || !_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    final homeBloc = context.read<HomeBloc>();
    final state = homeBloc.state;

    final bool nearEnd =
        position.maxScrollExtent <= 0 ||
        position.pixels >= position.maxScrollExtent - 500;

    if (nearEnd &&
        state.hasMoreCategories &&
        !state.isCategoriesPaginationLoading &&
        !state.isCategoryWiseLoading) {
      homeBloc.add(const HomeCategoryWiseProductsLoadMore());
    }
  }

  @override
  void dispose() {
    _loadTimer?.cancel();

    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    NotificationNavigation.instance.markHomeNotReady();

    super.dispose();
  }

  Future<void> _onRefresh() async {
    final homeBloc = context.read<HomeBloc>();
    homeBloc.add(const HomeRefreshed());

    try {
      await homeBloc.stream
          .firstWhere((s) => !s.isLoading)
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  void _applyReturnedProducts(dynamic result, {bool alsoBestSellers = false}) {
    if (result is! Map || result['products'] is! List) {
      return;
    }

    final products = result['products'] as List;
    final homeBloc = context.read<HomeBloc>();

    for (final item in products) {
      if (item is! Map) {
        continue;
      }

      final productId = item['productId']?.toString();
      final itemCountValue = item['itemCount'];

      final itemCount = itemCountValue is num ? itemCountValue.toInt() : null;

      if (productId == null || productId.isEmpty) {
        continue;
      }

      homeBloc.add(
        HomeProductItemCountUpdated(
          productId: productId,
          itemCount: itemCount ?? 0,
        ),
      );

      if (alsoBestSellers) {
        homeBloc.add(
          BestSellerItemCountUpdated(
            productId: productId,
            itemCount: itemCount ?? 0,
          ),
        );
      }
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

    if (!mounted) {
      return;
    }

    if (result is Map) {
      final updatedProductId = result['productId']?.toString();
      final updatedItemCountValue = result['itemCount'];

      final updatedItemCount = updatedItemCountValue is num
          ? updatedItemCountValue.toInt()
          : null;

      if (updatedProductId != null && updatedProductId.isNotEmpty) {
        final homeBloc = context.read<HomeBloc>();

        homeBloc.add(
          HomeProductItemCountUpdated(
            productId: updatedProductId,
            itemCount: updatedItemCount ?? 0,
          ),
        );

        homeBloc.add(
          BestSellerItemCountUpdated(
            productId: updatedProductId,
            itemCount: updatedItemCount ?? 0,
          ),
        );

        if (updatedProductId == productId &&
            quantityContext != null &&
            quantityContext.mounted) {
          quantityContext.read<QuantitySelectorBloc>().add(
            QuantityInitialized(
              productId: updatedProductId,
              quantity: updatedItemCount ?? 0,
            ),
          );
        }
      }
    }

    if (!mounted) {
      return;
    }

    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openCart() async {
    final result = await context.push(AppRoutes.cart, extra: true);

    if (!mounted) {
      return;
    }

    _applyReturnedProducts(result, alsoBestSellers: true);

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

    if (!mounted) {
      return;
    }

    _applyReturnedProducts(result, alsoBestSellers: true);

    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url.trim());

    if (uri == null || !uri.hasScheme) {
      return;
    }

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

        if (categoryId == null || categoryId.isEmpty) {
          return;
        }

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
        final productId =
            params['productId']?.toString() ?? banner.referenceId;

        if (productId == null || productId.isEmpty) {
          return;
        }

        await _openProductDetails(null, productId);
        break;

      default:
        await _openExternalUrl(banner.url);
    }
  }

  Widget _buildCategorySection(
    BuildContext context,
    CategoryWiseProductModel category,
  ) {
    if (category.products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: context.hp(2.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
            child: homeSectionTitlewithSubtitle(
              context,
              category.categoryName,
              '${category.totalProducts} products available',
            ),
          ),
          SizedBox(height: context.hp(1)),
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
                  itemCount: category.products.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: context.hp(1.2),
                    crossAxisSpacing: crossSpacing,
                    mainAxisExtent: discoverProductCardHeight(
                      context,
                      cellWidth,
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final product = category.products[index];

                    return RepaintBoundary(
                      child: _CategoryProductTile(
                        key: ValueKey(product.productId),
                        product: product,
                        onOpenDetails: _openProductDetails,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(height: context.hp(0.25)),
          if (category.products.length >= 6)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
              child: AppSeeAllButton(
                onTap: () => _openCategory(
                  category.categoryId,
                  category.categoryName,
                  category.categoryImage,
                ),
              ),
            ),
        ],
      ),
    );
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
                padding: EdgeInsets.only(
                  top: context.hp(0.5),
                  bottom: context.hp(0.5),
                ),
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
                        broadCastData: state.broadCastData ?? [],
                        onBannerTap: _onBannerTap,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SizedBox(height: context.hp(1.5)),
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
        final categories = state.categories;

        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: context.hp(0),
              crossAxisSpacing: context.wp(2),
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final category = categories[index];

                return RepaintBoundary(
                  child: CategoryGridItem(
                    category: category,
                    onTap: () => _openCategory(
                      category.categoryId,
                      category.name,
                      category.image,
                    ),
                  ),
                );
              },
              childCount: categories.length,
              addAutomaticKeepAlives: false,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMiddleSection(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
          p.data != c.data ||
          p.isBestSellersLoading != c.isBestSellersLoading ||
          p.trendingItems != c.trendingItems ||
          p.isTrendingPaginationLoading != c.isTrendingPaginationLoading,
      builder: (context, state) {
        final latestOrder = state.data?.latestOrder;
        final hasLatestOrder =
            latestOrder != null && (latestOrder.id ?? '').isNotEmpty;
        final trending = state.trending;

        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.hp(1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                child: AppSeeAllButton(
                  onTap: () {
                    context.read<DashboardCubit>().changeTab(1);
                  },
                ),
              ),
              SizedBox(height: context.hp(2)),
              if (hasLatestOrder) orderDeliveryCard(context, latestOrder),
              SizedBox(height: context.hp(2)),
              Skeletonizer(
                enabled: state.isBestSellersLoading,
                child: BestSellersSection(),
              ),
              SizedBox(height: context.hp(1)),
              if (trending.isNotEmpty) ...[
                SizedBox(height: context.hp(1)),
                TrendingProductsCarousel(
                  products: trending,
                  isLoadingMore: state.isTrendingPaginationLoading,
                  onLoadMore: () {
                    context.read<HomeBloc>().add(const HomeTrendingLoadMore());
                  },
                  onProductTap: (productId) async {
                    await _openProductDetails(null, productId);
                  },
                ),
                SizedBox(height: context.hp(1)),
              ],
              SizedBox(height: context.hp(1)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryWiseSlivers(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
          p.categoryWiseData != c.categoryWiseData ||
          p.isCategoryWiseLoading != c.isCategoryWiseLoading ||
          p.isCategoriesPaginationLoading != c.isCategoriesPaginationLoading,
      builder: (context, state) {
        if (state.isCategoryWiseLoading) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(4)),
              child: const Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final List<CategoryWiseProductModel> categories =
            state.categoryWiseData ?? const [];

        if (categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final extra = state.isCategoriesPaginationLoading ? 1 : 0;

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index >= categories.length) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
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

              return _buildCategorySection(context, categories[index]);
            },
            childCount: categories.length + extra,
            addAutomaticKeepAlives: false,
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return BlocListener<HomeBloc, HomeState>(
      listenWhen: (p, c) =>
          p.categoryWiseData != c.categoryWiseData ||
          p.isCategoriesPaginationLoading != c.isCategoriesPaginationLoading,
      listener: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _maybeLoadMore();
        });
      },
      child: RefreshIndicator(
        color: context.appTheme.primary,
        backgroundColor: context.appTheme.background,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 600,
          slivers: [
            _buildTopSection(context),
            
            _buildCategoriesGrid(context),
            _buildMiddleSection(context),
            _buildCategoryWiseSlivers(context),
            SliverToBoxAdapter(child: SizedBox(height: context.hp(16))),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool loading) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Column(
            children: [
              homeHeader(context, notificationCount: '0'),
              Expanded(
                child: loading
                    ? const _HomeSkeleton()
                    : _buildContent(context),
              ),
            ],
          ),
        ),
        Positioned(
          right: context.wp(2.5),
          bottom: context.wp(18) + context.hp(1.5),
          child: _FloatingActions(
            showWhatsApp: !loading,
            onWhatsApp: _openWhatsApp,
            onCart: _openCart,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
          p.data != c.data ||
          p.isBestSellersLoading != c.isBestSellersLoading ||
          p.isCategoryWiseLoading != c.isCategoryWiseLoading,
      builder: (context, state) {
        final bool loading = _isInitialLoading(state);

        return Scaffold(
          backgroundColor: context.appTheme.background,
          body: _buildBody(context, loading),
        );
      },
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
            crossAxisAlignment: CrossAxisAlignment.center,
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
        SizedBox(height: context.hp(0.8)),
        _Bone(width: cellWidth * 0.45, height: 10),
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
              SizedBox(height: context.hp(1.4)),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Bone(width: context.wp(8), height: 6, radius: 6),
                    SizedBox(width: context.wp(1.5)),
                    const _Bone(width: 6, height: 6, radius: 6),
                    SizedBox(width: context.wp(1.5)),
                    const _Bone(width: 6, height: 6, radius: 6),
                    SizedBox(width: context.wp(1.5)),
                    const _Bone(width: 6, height: 6, radius: 6),
                  ],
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
              SizedBox(height: context.hp(1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                child: _Bone(
                  width: double.infinity,
                  height: context.hp(5.5),
                  radius: 14,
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

class _CategoryProductTile extends StatefulWidget {
  const _CategoryProductTile({
    super.key,
    required this.product,
    required this.onOpenDetails,
  });

  final dynamic product;
  final Future<void> Function(BuildContext? quantityContext, String productId)
  onOpenDetails;

  @override
  State<_CategoryProductTile> createState() => _CategoryProductTileState();
}

class _CategoryProductTileState extends State<_CategoryProductTile> {
  late final QuantitySelectorBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<QuantitySelectorBloc>()
      ..add(
        QuantityInitialized(
          productId: widget.product.productId,
          quantity: widget.product.itemCount,
        ),
      );
  }

  @override
  void didUpdateWidget(covariant _CategoryProductTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newCount = widget.product.itemCount;

    if (oldWidget.product.itemCount != newCount &&
        _bloc.state.itemCount != newCount) {
      _bloc.add(
        QuantityInitialized(
          productId: widget.product.productId,
          quantity: newCount,
        ),
      );
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return BlocProvider<QuantitySelectorBloc>.value(
      value: _bloc,
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) =>
            previous.itemCount != current.itemCount,
        listener: (quantityContext, quantityState) {
          if (quantityState.productId == null) {
            return;
          }

          final homeBloc = context.read<HomeBloc>();

          homeBloc.add(
            BestSellerItemCountUpdated(
              productId: quantityState.productId!,
              itemCount: quantityState.itemCount,
            ),
          );
          homeBloc.add(
            HomeProductItemCountUpdated(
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
                await widget.onOpenDetails(quantityContext, product.productId);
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
}