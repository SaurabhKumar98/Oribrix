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
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/best_sellers/best_sellers_section.dart';
import 'package:housizy/features/home/presentation/widgets/home/category_grid_item.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_header.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/home/presentation/widgets/home/order_delivery_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/site_starter_deal_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/trending_products_carousel.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';
import 'package:skeletonizer/skeletonizer.dart';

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

  bool _showHelpLabel = true;
  static bool _locationSheetHandled = false;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationNavigation.instance.markHomeReady();
      _checkInitialLocation();
      final token = AppPreferences.getAccessToken();
      debugPrint("Access Token: $token");
    });
  }

  Future<void> _checkInitialLocation() async {
    if (!mounted || _locationSheetHandled) {
      return;
    }

    final bool hasLocation = AppPreferences.hasSelectedLocation();

    if (hasLocation) {
      _locationSheetHandled = true;
      return;
    }

    _locationSheetHandled = true;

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
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    final shouldShowLabel = position.pixels <= 10;

    if (_showHelpLabel != shouldShowLabel) {
      setState(() {
        _showHelpLabel = shouldShowLabel;
      });
    }

    if (position.pixels >= position.maxScrollExtent - 500) {
      final homeBloc = context.read<HomeBloc>();
      final state = homeBloc.state;

      if (state.hasMoreCategories &&
          !state.isCategoriesPaginationLoading &&
          !state.isCategoryWiseLoading) {
        homeBloc.add(const HomeCategoryWiseProductsLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    NotificationNavigation.instance.markHomeNotReady();

    super.dispose();
  }

  Future<void> _openProductDetails(
    BuildContext quantityContext,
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
        context.read<HomeBloc>().add(
          HomeProductItemCountUpdated(
            productId: updatedProductId,
            itemCount: updatedItemCount ?? 0,
          ),
        );

        context.read<HomeBloc>().add(
          BestSellerItemCountUpdated(
            productId: updatedProductId,
            itemCount: updatedItemCount ?? 0,
          ),
        );

        if (updatedProductId == productId && quantityContext.mounted) {
          quantityContext.read<QuantitySelectorBloc>().add(
            QuantityInitialized(
              productId: updatedProductId,
              quantity: updatedItemCount ?? 0,
            ),
          );
        }
      }
    }

    await context.read<CartSummaryCubit>().refresh();
  }

  Widget _buildCategoryWiseProducts(BuildContext context, HomeState state) {
    final categories = state.categoryWiseData;

    if (state.isCategoryWiseLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: context.hp(4)),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (categories?.isEmpty ?? true) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final category in categories ?? []) ...[
          _buildCategorySection(context, category),
          SizedBox(height: context.hp(2.5)),
        ],
        if (state.isCategoriesPaginationLoading)
          Padding(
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
          ),
      ],
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    CategoryWiseProductModel category,
  ) {
    if (category.products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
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
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: category.products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: context.hp(1),
              crossAxisSpacing: context.wp(3),
              mainAxisExtent: context.hp(23),
            ),
            itemBuilder: (context, index) {
              final product = category.products[index];

              return BlocProvider<QuantitySelectorBloc>(
                key: ValueKey('${product.productId}_${product.itemCount}'),
                create: (_) => sl<QuantitySelectorBloc>()
                  ..add(
                    QuantityInitialized(
                      productId: product.productId,
                      quantity: product.itemCount,
                    ),
                  ),
                child:
                    BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
                      listenWhen: (previous, current) =>
                          previous.itemCount != current.itemCount,
                      listener: (quantityContext, quantityState) {
                        if (quantityState.productId == null) {
                          return;
                        }

                        context.read<HomeBloc>().add(
                          BestSellerItemCountUpdated(
                            productId: quantityState.productId!,
                            itemCount: quantityState.itemCount,
                          ),
                        );
                        context.read<HomeBloc>().add(
                          HomeProductItemCountUpdated(
                            productId: quantityState.productId!,
                            itemCount: quantityState.itemCount,
                          ),
                        );
                      },
                      child:
                          BlocBuilder<
                            QuantitySelectorBloc,
                            QuantitySelectorState
                          >(
                            builder: (quantityContext, quantityState) {
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  await _openProductDetails(
                                    quantityContext,
                                    product.productId,
                                  );
                                },
                                child: discoverProductCard(
                                  quantityContext,
                                  product,
                                  itemCount: quantityState.itemCount,
                                  isQuantityLoading: quantityState.isLoading,
                                  onTap: () {
                                    quantityContext
                                        .read<QuantitySelectorBloc>()
                                        .add(
                                          QuantityAddPressed(
                                            productId: product.productId,
                                          ),
                                        );
                                  },
                                  onIncrement: () {
                                    quantityContext
                                        .read<QuantitySelectorBloc>()
                                        .add(
                                          QuantityIncrementPressed(
                                            productId: product.productId,
                                            currentQuantity:
                                                quantityState.itemCount,
                                          ),
                                        );
                                  },
                                  onDecrement: () {
                                    quantityContext
                                        .read<QuantitySelectorBloc>()
                                        .add(
                                          QuantityDecrementPressed(
                                            productId: product.productId,
                                            currentQuantity:
                                                quantityState.itemCount,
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
          ),
        ),
        SizedBox(height: context.hp(0.25)),
        category.products.length >= 6
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                child: AppSeeAllButton(
                  onTap: () async {
                    final result = await context.push(
                      AppRoutes.discoverProducts,
                      extra: {
                        'categoryId': category.categoryId,
                        'title': category.categoryName,
                        'image': category.categoryImage,
                      },
                    );

                    if (!context.mounted) {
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

                        final itemCount = itemCountValue is num
                            ? itemCountValue.toInt()
                            : null;

                        if (productId == null || itemCount == null) {
                          continue;
                        }

                        context.read<HomeBloc>().add(
                          HomeProductItemCountUpdated(
                            productId: productId,
                            itemCount: itemCount,
                          ),
                        );
                      }
                    }

                    await context.read<CartSummaryCubit>().refresh();
                  },
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.isLoading || state.isBroadCastLoading || state.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,
          floatingActionButton: Container(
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
                child: Image.asset(
                  'assets/images/social.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  homeHeader(context, notificationCount: "0"),
                  Expanded(
                    child: RefreshIndicator(
                      color: context.appTheme.primary,
                      backgroundColor: context.appTheme.background,
                      onRefresh: () async {
                        context.read<HomeBloc>().add(const HomeRefreshed());
                      },
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: context.hp(2)),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(3),
                              ),
                              child: SiteStarterDealCard(
                                broadCastData: state.broadCastData ?? [],
                              ),
                            ),
                            SizedBox(height: context.hp(2)),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(3.5),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  homeSectionTitlewithSubtitle(
                                    context,
                                    "Categories",
                                    'Explore products by category',
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(3.5),
                                vertical: context.hp(1.25),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  itemCount: state.categories.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        mainAxisSpacing: context.hp(0),
                                        crossAxisSpacing: context.wp(2),
                                        childAspectRatio: 0.68,
                                      ),
                                  itemBuilder: (context, index) {
                                    final category = state.categories[index];

                                    return CategoryGridItem(
                                      category: category,
                                      onTap: () async {
                                        await context.push(
                                          AppRoutes.discoverProducts,
                                          extra: {
                                            'categoryId': category.categoryId,
                                            'title': category.name,
                                            'image': category.image,
                                          },
                                        );

                                        if (!context.mounted) {
                                          return;
                                        }

                                        await context
                                            .read<CartSummaryCubit>()
                                            .refresh();

                                        context.read<HomeBloc>().add(
                                          HomeRefreshed(),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(3.5),
                              ),
                              child: AppSeeAllButton(
                                onTap: () {
                                  context.read<DashboardCubit>().changeTab(1);
                                },
                              ),
                            ),
                            SizedBox(height: context.hp(2)),
                            if (state.data?.latestOrder != null &&
                                (state.data?.latestOrder.id ?? '')
                                    .isNotEmpty) ...[
                              orderDeliveryCard(
                                context,
                                state.data?.latestOrder,
                              ),
                            ],
                            SizedBox(height: context.hp(2)),
                            Skeletonizer(
                              enabled: state.isBestSellersLoading,
                              child: BestSellersSection(),
                            ),
                            SizedBox(height: context.hp(1)),
                            if (state.data?.trending.isNotEmpty == true) ...[
                              SizedBox(height: context.hp(1)),
                              TrendingProductsCarousel(
                                products: state.data?.trending ?? [],
                                onProductTap: (productId) async {
                                  await _openProductDetails(context, productId);
                                },
                              ),
                              SizedBox(height: context.hp(1)),
                            ],
                            SizedBox(height: context.hp(1)),
                            _buildCategoryWiseProducts(context, state),
                            SizedBox(height: context.hp(8)),
                          ],
                        ),
                      ),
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
                      onTap: () async {
                        final result = await context.push(
                          AppRoutes.cart,
                          extra: true,
                        );

                        if (!context.mounted) {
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

                            final itemCount = itemCountValue is num
                                ? itemCountValue.toInt()
                                : null;

                            if (productId == null) {
                              continue;
                            }

                            context.read<HomeBloc>().add(
                              HomeProductItemCountUpdated(
                                productId: productId,
                                itemCount: itemCount ?? 0,
                              ),
                            );

                            context.read<HomeBloc>().add(
                              BestSellerItemCountUpdated(
                                productId: productId,
                                itemCount: itemCount ?? 0,
                              ),
                            );
                          }
                        }

                        await context.read<CartSummaryCubit>().refresh();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
