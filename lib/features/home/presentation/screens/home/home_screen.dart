import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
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
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  context.push(AppRoutes.reorderHistory);
                },
                child: Container(
                  width: context.wp(15),
                  height: context.wp(15),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    border: Border.all(color: AppColors.white, width: 2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: context.sp(25),
                  ),
                ),
              ),

              SizedBox(height: context.hp(1.5)),

              Container(
                width: context.wp(15),
                height: context.wp(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF25D366).withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.white,
                  size: context.sp(24),
                ),
              ),
            ],
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppLogo(),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivering to',
                              style: TextStyle(
                                fontSize: context.sp(13.5),
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF7B7B7B),
                              ),
                            ),
                            SizedBox(height: context.hp(0.3)),
                            Text(
                              'Site B-12 . Whitefield',
                              style: TextStyle(
                                fontSize: context.sp(16),
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                color: const Color(0xFF1D1D1D),
                              ),
                            ),
                          ],
                        ),
                      ),

                      _topIcon(
                        context,
                        icon: Icons.notifications_none_rounded,
                        count: '3',
                      ),
                    ],
                  ),

                  // SizedBox(height: context.hp(1.5)),
                  // Row(
                  //   children: [
                  //     Icon(
                  //       Icons.location_on_outlined,
                  //       color: AppColors.primary,
                  //       size: context.sp(16),
                  //     ),

                  //     SizedBox(width: context.wp(1.2)),

                  //     Text(
                  //       'Site B-12',
                  //       style: TextStyle(
                  //         fontSize: context.sp(13.5),
                  //         fontWeight: FontWeight.w700,
                  //         color: const Color(0xFF4B4B4B),
                  //       ),
                  //     ),

                  //     Text(
                  //       ' · Whitefield · Serviceable',
                  //       style: TextStyle(
                  //         fontSize: context.sp(13.5),
                  //         fontWeight: FontWeight.w500,
                  //         color: const Color(0xFF8B8B8B),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  SizedBox(height: context.hp(2.5)),
                  orderDeliveryCard(context),
                  SizedBox(height: context.hp(2)),
                  InkWell(
                    onTap: () {
                      context.push(AppRoutes.rfq);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(4),
                        vertical: context.hp(2),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.radius(28)),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7CC5F0), Color(0xFF469CD7)],
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: context.wp(14),
                            height: context.wp(14),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.local_offer_outlined,
                              color: Colors.white,
                              size: context.sp(26),
                            ),
                          ),

                          SizedBox(width: context.wp(3.5)),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bulk Saver · 18% off',
                                  style: TextStyle(
                                    fontSize: context.sp(18),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),

                                SizedBox(height: context.hp(0.3)),

                                Text(
                                  'Request a quote for BOQ > ₹1L',
                                  style: TextStyle(
                                    fontSize: context.sp(13),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            width: context.wp(10),
                            height: context.wp(10),

                            decoration: BoxDecoration(
                              color: AppColors.primary,

                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  offset: Offset(0, 0),
                                  color: AppColors.white.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                ),
                              ],
                            ),

                            child: Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColors.white,
                              size: context.sp(17),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // SizedBox(height: context.hp(3)),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     Column(
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         Text(
                  //           'Why Oribrix?',
                  //           style: TextStyle(
                  //             fontSize: context.sp(25),
                  //             fontWeight: FontWeight.w800,
                  //             color: const Color(0xFF1D1D1D),
                  //           ),
                  //         ),

                  //         SizedBox(height: context.hp(0.3)),

                  //         Text(
                  //           "Built for India's contractors",
                  //           style: TextStyle(
                  //             fontSize: context.sp(14),
                  //             fontWeight: FontWeight.w500,
                  //             color: const Color(0xFF7B7B7B),
                  //           ),
                  //         ),
                  //       ],
                  //     ),

                  //     Container(
                  //       padding: EdgeInsets.symmetric(
                  //         horizontal: context.wp(3),
                  //         vertical: context.hp(0.8),
                  //       ),
                  //       decoration: BoxDecoration(
                  //         color: const Color(0xFFF9E8EC),
                  //         borderRadius: BorderRadius.circular(
                  //           context.radius(30),
                  //         ),
                  //       ),
                  //       child: Text(
                  //         '60 min',
                  //         style: TextStyle(
                  //           fontSize: context.sp(13),
                  //           fontWeight: FontWeight.w700,
                  //           color: AppColors.primary,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // SizedBox(height: context.hp(2)),
                  // Container(
                  //   height: context.hp(28),
                  //   decoration: BoxDecoration(
                  //     borderRadius: BorderRadius.circular(context.radius(30)),
                  //     image: const DecorationImage(
                  //       image: AssetImage('assets/images/home.jpg'),
                  //       fit: BoxFit.cover,
                  //     ),
                  //   ),
                  //   child: Container(
                  //     padding: EdgeInsets.all(context.wp(4)),
                  //     decoration: BoxDecoration(
                  //       borderRadius: BorderRadius.circular(context.radius(30)),
                  //       gradient: LinearGradient(
                  //         begin: Alignment.bottomCenter,
                  //         end: Alignment.topCenter,
                  //         colors: [
                  //           Colors.black.withValues(alpha: 0.65),
                  //           Colors.transparent,
                  //         ],
                  //       ),
                  //     ),
                  //     child: Column(
                  //       mainAxisAlignment: MainAxisAlignment.end,
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         Text(
                  //           'Materials. Trust. On time.',
                  //           style: TextStyle(
                  //             fontSize: context.sp(24),
                  //             fontWeight: FontWeight.w800,
                  //             color: Colors.white,
                  //           ),
                  //         ),

                  //         SizedBox(height: context.hp(0.5)),

                  //         Text(
                  //           'Verified suppliers · Transparent pricing · Live tracking',
                  //           style: TextStyle(
                  //             fontSize: context.sp(13),
                  //             fontWeight: FontWeight.w500,
                  //             color: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  SizedBox(height: context.hp(3)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Shop by Category',
                        style: TextStyle(
                          fontSize: context.sp(18),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1D1D1D),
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
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(
                              context.radius(20),
                            ),
                            border: Border.all(color: const Color(0xFFEAEAEA)),
                          ),
                          child: Text(
                            "View All",
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),

                  GridView.builder(
                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    itemCount: state.categories.length,

                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,

                      crossAxisSpacing: context.wp(3),

                      mainAxisSpacing: context.hp(1.5),

                      childAspectRatio: 0.85,
                    ),

                    itemBuilder: (context, index) {
                      final category = state.categories[index];

                      return InkWell(
                        onTap: () {
                          context.push(
                            AppRoutes.discoverProducts,
                            extra: {
                              'title': category.title,
                              'image': category.selectedImage,
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(
                              context.radius(24),
                            ),

                            border: Border.all(color: const Color(0xFFEAEAEA)),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(context.radius(24)),
                                  ),

                                  child: Image.asset(
                                    category.image,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(2.5),
                                  vertical: context.hp(0.5),
                                ),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      category.title,

                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,

                                      style: TextStyle(
                                        fontSize: context.sp(14),
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1D1D1D),
                                      ),
                                    ),

                                    Text(
                                      '${category.brands} brands',

                                      style: TextStyle(
                                        fontSize: context.sp(11),
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8C8C8C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: context.hp(2.5)),

                  Text(
                    'Trending',
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1D1D1D),
                    ),
                  ),

                  SizedBox(height: context.hp(1.2)),

                  InkWell(
                    onTap: () {
                      context.push(
                        AppRoutes.discoverProducts,
                        extra: {
                          'title': "cement",
                          'image': "assets/images/cement_selected.png",
                        },
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: context.hp(13),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.radius(24)),
                      ),

                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              context.radius(24),
                            ),

                            child: Image.asset(
                              "assets/images/cement_selected.png",
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              context.radius(24),
                            ),

                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),

                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,

                                    colors: [
                                      Colors.black.withValues(alpha: 0.15),
                                      Colors.black.withValues(alpha: 0.15),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(4),
                              vertical: context.hp(1.5),
                            ),

                            child: Row(
                              children: [
                                Container(
                                  width: context.wp(18),
                                  height: context.wp(18),

                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),

                                    borderRadius: BorderRadius.circular(
                                      context.radius(18),
                                    ),
                                  ),

                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      context.radius(15),
                                    ),

                                    child: Image.asset(
                                      "assets/images/cement.png",
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),

                                SizedBox(width: context.wp(3.5)),

                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        "UltraTech PPC",
                                        style: TextStyle(
                                          fontSize: context.sp(20),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),

                                      SizedBox(height: context.hp(0.4)),

                                      Text(
                                        "₹385 / bag",
                                        style: TextStyle(
                                          fontSize: context.sp(16),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  width: context.wp(11),
                                  height: context.wp(11),

                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.4,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      context.radius(15),
                                    ),
                                  ),

                                  child: Icon(
                                    Icons.trending_up_rounded,
                                    color: Colors.white,
                                    size: context.sp(22),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(2)),

                  Text(
                    "Recently bought",
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D1D1D),
                    ),
                  ),

                  SizedBox(height: context.hp(1.2)),

                  Wrap(
                    spacing: context.wp(2.5),
                    runSpacing: context.hp(1),

                    children: [
                      recentChip(context, "UltraTech PPC"),
                      recentChip(context, "TMT 12mm"),
                      recentChip(context, "M-sand"),
                      recentChip(context, "Steel rods"),
                    ],
                  ),

                  SizedBox(height: context.hp(20)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _topIcon(
    BuildContext context, {
    required IconData icon,
    required String count,
  }) {
    return InkWell(
      onTap: () {
        context.push(AppRoutes.notifications);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(context.wp(2)),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: context.sp(28),
              color: const Color(0xFF1D1D1D),
            ),
          ),

          Positioned(
            right: -5,
            top: -5,
            child: Container(
              width: context.wp(5),
              height: context.wp(5),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                count,
                style: TextStyle(
                  fontSize: context.sp(9),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
