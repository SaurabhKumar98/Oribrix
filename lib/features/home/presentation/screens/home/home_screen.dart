import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_banner.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_error_view.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_header.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_shop_by_categories.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_trending.dart';
import 'package:housizy/features/home/presentation/widgets/home/order_delivery_card.dart';
import 'package:housizy/features/home/presentation/widgets/home/recent_chip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeBloc(sl<HomeRepository>())..add(const HomeInitialLoaded()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (state.data == null) {
          return HomeErrorView(
            onRefresh: () {
              context.read<HomeBloc>().add(const HomeRefreshed());
            },
          );
        }
        final recentItems = state.data?.recentlyBought ?? [];
        return Scaffold(
          backgroundColor: context.appTheme.background,
          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: context.wp(13),
                height: context.wp(13),
                decoration: BoxDecoration(
                  color: context.appTheme.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.appTheme.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: context.appTheme.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset("assets/images/social.png"),
              ),
            ],
          ),

          body: SafeArea(
            top: false,
            child: Column(
              children: [
                homeHeader(
                  context,
                  address:
                      "${state.data?.siteAddress.siteName} • ${state.data?.siteAddress.pinCode}",
                  notificationCount: "3",
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: context.appTheme.primary,
                    backgroundColor: context.appTheme.background,
                    onRefresh: () async {
                      context.read<HomeBloc>().add(const HomeRefreshed());
                    },
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(4.5),
                        vertical: context.hp(1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state.data?.latestOrder != null &&
                              (state.data?.latestOrder.id ?? '')
                                  .isNotEmpty) ...[
                            orderDeliveryCard(
                              context,
                              (state.data?.latestOrder),
                            ),
                            SizedBox(height: context.hp(1.5)),
                          ],

                          if (state.data?.banner != null) ...[
                            homeBanner(context, state.data?.banner),
                            SizedBox(height: context.hp(2)),
                          ],

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Categories',
                                style: TextStyle(
                                  fontSize: context.sp(20),
                                  fontWeight: FontWeight.bold,
                                  color: context.appTheme.textPrimary,
                                ),
                              ),

                              InkWell(
                                onTap: () {
                                  context.read<DashboardCubit>().changeTab(1);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.wp(3),
                                    vertical: context.hp(0.4),
                                  ),
                                  child: Text(
                                    "See All",
                                    style: TextStyle(
                                      fontSize: context.sp(13),
                                      fontWeight: FontWeight.w700,
                                      color: context.appTheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.hp(1.5)),

                          Container(
                            width: double.infinity,
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: state.categories.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: context.wp(5),
                                    mainAxisSpacing: context.hp(1.8),
                                    childAspectRatio: 0.98,
                                  ),
                              itemBuilder: (context, index) {
                                final category = state.categories[index];

                                return _CategoryGridItem(
                                  category: category,
                                  onTap: () {
                                    context.push(
                                      AppRoutes.discoverProducts,
                                      extra: {
                                        'categoryId': category.categoryId,
                                        'title': category.name,
                                        'image': category.image,
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),

                          SizedBox(height: context.hp(2.5)),

                          if (state.data?.trending != null) ...[
                            Text(
                              'Trending',
                              style: TextStyle(
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.bold,
                                color: context.appTheme.textPrimary,
                              ),
                            ),

                            SizedBox(height: context.hp(1.2)),

                            InkWell(
                              onTap: () {
                                context.push(
                                  AppRoutes.productDetails,
                                  extra: {
                                    'productId': state.data?.trending.productId,
                                  },
                                );
                              },
                              child: trending(context, state.data?.trending),
                            ),

                            SizedBox(height: context.hp(2)),
                          ],

                          Text(
                            "Recently bought",
                            style: TextStyle(
                              fontSize: context.sp(20),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.textPrimary,
                            ),
                          ),

                          SizedBox(height: context.hp(1.2)),

                          recentItems.isEmpty
                              ? Center(
                                  child: Column(
                                    children: [
                                      SizedBox(height: context.hp(1)),
                                      Container(
                                        padding: EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: context.appTheme.white,
                                          borderRadius: BorderRadius.circular(
                                            context.radius(10),
                                          ),
                                          border: Border.all(
                                            color: context.appTheme.border,
                                          ),
                                        ),
                                        child: Text(
                                          "No recent purchases",
                                          style: TextStyle(
                                            fontSize: context.sp(14),
                                            fontWeight: FontWeight.w500,
                                            color:
                                                context.appTheme.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Wrap(
                                  spacing: context.wp(2.5),
                                  runSpacing: context.hp(1),
                                  children: recentItems.map((item) {
                                    return InkWell(
                                      onTap: () {
                                        context.push(
                                          AppRoutes.productDetails,
                                          extra: {'productId': item.productId},
                                        );
                                      },
                                      child: recentChip(context, item.name),
                                    );
                                  }).toList(),
                                ),

                          SizedBox(height: context.hp(8)),
                        ],
                      ),
                    ),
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

class _CategoryGridItem extends StatefulWidget {
  const _CategoryGridItem({required this.category, required this.onTap});

  final HomeCategory category;
  final VoidCallback onTap;

  @override
  State<_CategoryGridItem> createState() => _CategoryGridItemState();
}

class _CategoryGridItemState extends State<_CategoryGridItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _isPressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _isPressed = false;
          });

          widget.onTap();
        },
        onTapCancel: () {
          setState(() {
            _isPressed = false;
          });
        },
        child: shopByCategory(context, widget.category),
      ),
    );
  }
}
