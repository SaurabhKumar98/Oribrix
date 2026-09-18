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
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/best_sellers/best_sellers_section.dart';
import 'package:housizy/features/home/presentation/widgets/home/category_grid_item.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_header.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_trending.dart';
import 'package:housizy/features/home/presentation/widgets/home/order_delivery_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/site_starter_deal_card.dart';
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
        if (!mounted) return;

        context.push(AppRoutes.addAddress);
      },
    );
  }

  void _onScroll() {
    final shouldShowLabel = _scrollController.offset <= 10;

    if (_showHelpLabel == shouldShowLabel) {
      return;
    }

    setState(() {
      _showHelpLabel = shouldShowLabel;
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    NotificationNavigation.instance.markHomeNotReady();
    super.dispose();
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
                              child: Container(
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

                                        if (context.mounted) {
                                          await context
                                              .read<CartSummaryCubit>()
                                              .refresh();
                                        }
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
                                (state.data?.latestOrder),
                              ),
                            ],
                            SizedBox(height: context.hp(2)),

                            Skeletonizer(
                              enabled: state.isBestSellersLoading,
                              child: BestSellersSection(),
                            ),

                            SizedBox(height: context.hp(1)),

                            if (state.data?.trending != null) ...[
                              SizedBox(height: context.hp(1)),

                              InkWell(
                                onTap: () async {
                                  await context.push(
                                    AppRoutes.productDetails,
                                    extra: {
                                      'productId':
                                          state.data?.trending.productId,
                                    },
                                  );

                                  if (context.mounted) {
                                    await context
                                        .read<CartSummaryCubit>()
                                        .refresh();
                                  }
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.wp(3.5),
                                  ),
                                  child: trending(
                                    context,
                                    state.data?.trending,
                                  ),
                                ),
                              ),

                              SizedBox(height: context.hp(2)),
                            ],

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
                    print(
                      'CART UI => count: ${cartState.productCount}, '
                      'subtotal: ${cartState.subTotal}',
                    );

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
        );
      },
    );
  }
}
