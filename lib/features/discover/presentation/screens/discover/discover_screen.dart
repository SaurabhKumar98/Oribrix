import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/banner_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/category_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/discover_header.dart';
import 'package:housizy/features/discover/presentation/widgets/discover/search_bar.dart';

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
        final bool isSearching = state.searchQuery.trim().isNotEmpty;

        final filteredCategories = state.categories.where((category) {
          return category.title.toLowerCase().contains(
            state.searchQuery.toLowerCase(),
          );
        }).toList();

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
                  discoverheader(context),

                  SizedBox(height: context.hp(2.2)),

                  searchBar(context),

                  SizedBox(height: context.hp(2)),
                  if (isSearching) ...[
                    Text(
                      'Search Results',
                      style: TextStyle(
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1D1D1D),
                      ),
                    ),

                    SizedBox(height: context.hp(2)),

                    ListView.separated(
                      shrinkWrap: true,

                      physics: const NeverScrollableScrollPhysics(),

                      itemCount: filteredCategories.length,

                      separatorBuilder: (_, _) =>
                          SizedBox(height: context.hp(1.5)),

                      itemBuilder: (context, index) {
                        final category = filteredCategories[index];

                        return GestureDetector(
                          onTap: () {
                            context.read<DiscoverBloc>().add(
                              DiscoverCategorySelected(index),
                            );
                            context.push(
                              AppRoutes.discoverProducts,
                              extra: {
                                'title': category.title,
                                'image': category.selectedImage,
                              },
                            );
                          },

                          child: Container(
                            padding: EdgeInsets.all(context.wp(3.5)),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(
                                context.radius(22),
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),

                            child: Row(
                              children: [
                                Container(
                                  width: context.wp(16),
                                  height: context.wp(16),

                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),

                                    borderRadius: BorderRadius.circular(
                                      context.radius(18),
                                    ),
                                    border: Border.all(
                                      color: const Color(0xFFEAEAEA),
                                    ),
                                  ),

                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      context.radius(18),
                                    ),

                                    child: Image.asset(
                                      category.image,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),

                                SizedBox(width: context.wp(3.5)),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        category.title,

                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,

                                        style: TextStyle(
                                          fontSize: context.sp(17),
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1D1D1D),
                                        ),
                                      ),

                                      SizedBox(height: context.hp(0.4)),

                                      Text(
                                        '6 brands . 12 vendors ',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: context.sp(14),
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF7B7B7B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(width: context.wp(2)),

                                Container(
                                  width: context.wp(7),
                                  height: context.wp(7),

                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 0),
                                      ),
                                    ],
                                  ),

                                  child: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppColors.white,
                                    size: context.sp(15),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ]
                  else ...[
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
                            context.push(
                              AppRoutes.discoverProducts,
                              extra: {
                                'title': category.title,
                                'image': category.selectedImage,
                              },
                            );
                          },

                          child: categoryCard(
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
                      ],
                    ),

                    SizedBox(height: context.hp(2)),

                    bannerCard(context, state),
                  ],

                  SizedBox(height: context.hp(4)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
