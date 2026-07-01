import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/discover/domain/repository/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_state.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DiscoverBloc(sl<DiscoverRepository>())
            ..add(const DiscoverInitialLoaded()),
      child: const _DiscoverView(),
    );
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverBloc, DiscoverState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),

                  SizedBox(height: context.hp(2.2)),

                  _searchBar(context),

                  SizedBox(height: context.hp(2)),

                  Row(
                    children: [
                      Text(
                        'Did you mean ',
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6E6E6E),
                        ),
                      ),

                      Text(
                        'TMT Steel 12mm',
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2.5)),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.categories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: context.hp(1.8),
                      crossAxisSpacing: context.wp(3),
                      childAspectRatio: 0.88,
                    ),
                    itemBuilder: (context, index) {
                      final category = state.categories[index];

                      return GestureDetector(
                        onTap: () {
                          context.read<DiscoverBloc>().add(
                            DiscoverCategorySelected(index),
                          );
                        },
                        child: _categoryCard(
                          context,
                          title: category.title,
                          image: category.image,
                          isSelected: state.selectedIndex == index,
                        ),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.selectedCategory?.title ?? '',
                            style: TextStyle(
                              fontSize: context.sp(24),
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1D1D1D),
                            ),
                          ),

                          SizedBox(height: context.hp(0.3)),

                          Text(
                            'Top brands · Best vendors',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7C7C7C),
                            ),
                          ),
                        ],
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(5),
                          vertical: context.hp(1),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Explore',
                              style: TextStyle(
                                fontSize: context.sp(14),
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),

                            SizedBox(width: context.wp(1)),

                            Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: context.sp(16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),

                  _bannerCard(context, state),

                  SizedBox(height: context.hp(4)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        AppLogo(),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Browse',
                style: TextStyle(
                  fontSize: context.sp(24),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1D1D1D),
                ),
              ),

              Text(
                'Pincode 560066 · in stock',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7C7C7C),
                ),
              ),
            ],
          ),
        ),

        // Stack(
        //   children: [
        //     Icon(Icons.notifications_none_outlined, size: context.sp(28)),

        //     Positioned(right: 0, top: 0, child: _badge(context, '3')),
        //   ],
        // ),

        // SizedBox(width: context.wp(4)),

        // Stack(
        //   children: [
        //     Icon(Icons.shopping_cart_outlined, size: context.sp(28)),

        //     Positioned(right: 0, top: 0, child: _badge(context, '5')),
        //   ],
        // ),
      ],
    );
  }

  // Widget _badge(BuildContext context, String count) {
  //   return Container(
  //     width: context.wp(4.5),
  //     height: context.wp(4.5),
  //     decoration: const BoxDecoration(
  //       shape: BoxShape.circle,
  //       color: Color(0xFF1D1D1D),
  //     ),
  //     child: Center(
  //       child: Text(
  //         count,
  //         style: TextStyle(
  //           fontSize: context.sp(9),
  //           fontWeight: FontWeight.w700,
  //           color: Colors.white,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _searchBar(BuildContext context) {
    return Container(
      height: context.hp(7),
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(40)),
        border: Border.all(color: const Color(0xFFE4E4E4)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: const Color(0xFF9B9B9B),
            size: context.sp(24),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: TextField(
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText: 'Try "sariya 12mm"...',
                hintStyle: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFAAAAAA),
                ),

                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,

                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                context.read<DiscoverBloc>().add(DiscoverSearchChanged(value));
              },
            ),
          ),

          _circleIcon(context, Icons.mic_none_rounded),

          SizedBox(width: context.wp(2)),

          _circleIcon(context, Icons.center_focus_strong),
        ],
      ),
    );
  }

  Widget _circleIcon(BuildContext context, IconData icon) {
    return Container(
      width: context.wp(10),
      height: context.wp(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE3E3E3)),
      ),
      child: Icon(icon, size: context.sp(18)),
    );
  }

  Widget _categoryCard(
    BuildContext context, {
    required String title,
    required String image,
    required bool isSelected,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(
          color: isSelected ? AppColors.primary : const Color(0xFFE4E4E4),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(context.radius(24)),
              ),
              child: Image.asset(
                image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: context.hp(1)),
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1D1D1D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerCard(BuildContext context, DiscoverState state) {
    return Container(
      height: context.hp(18),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(28)),
        image: const DecorationImage(
          image: AssetImage('assets/images/home.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(context.wp(4)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(28)),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.55), Colors.transparent],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '${state.selectedCategory?.title ?? ''} · Premium',
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),

            SizedBox(height: context.hp(0.5)),

            Text(
              'Compare brands, vendors & prices',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
