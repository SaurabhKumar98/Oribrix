import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_toast.dart';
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

class _DiscoverView extends StatefulWidget {
  const _DiscoverView();

  @override
  State<_DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<_DiscoverView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<DiscoverBloc>().add(const DiscoverLoadMore());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DiscoverBloc, DiscoverState>(
      listener: (context, state) {
        if (state.status == DiscoverStatus.failure &&
            (state.errorMessage?.isNotEmpty ?? false)) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.status == DiscoverStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == DiscoverStatus.failure &&
            state.categories.isEmpty) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: context.appTheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context.read<DiscoverBloc>().add(
                        const DiscoverInitialLoaded(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final bool isSearching = state.searchQuery.trim().isNotEmpty;
        final filteredCategories = state.categories;
        return Scaffold(
          backgroundColor: context.appTheme.background,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1),
              ),
              child: Column(
                children: [
                  discoverheader(context),
                  SizedBox(height: context.hp(1)),
                  DiscoverSearchBar(),
                  SizedBox(height: context.hp(1)),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.hp(1.5)),
                          if (isSearching) ...[
                            Text(
                              'Search Results',
                              style: TextStyle(
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.w700,
                                color: context.appTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: context.hp(2)),
                            if (filteredCategories.isEmpty) ...[
                              AppLottie(asset: AppLottieAssets.notFound),
                            ] else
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
                                          'categoryId': category.id,
                                          'title': category.name,
                                          'image': category.image,
                                        },
                                      );
                                    },

                                    child: Container(
                                      margin: EdgeInsets.symmetric(
                                        horizontal: context.radius(5),
                                      ),
                                      padding: EdgeInsets.all(context.wp(3.5)),

                                      decoration: BoxDecoration(
                                        color: context.appTheme.white,

                                        borderRadius: BorderRadius.circular(
                                          context.radius(22),
                                        ),

                                        boxShadow: [
                                          BoxShadow(
                                            color: context.appTheme.shadow,
                                            blurRadius: 5,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),

                                      child: Row(
                                        children: [
                                          Container(
                                            width: context.wp(16),
                                            height: context.wp(16),

                                            decoration: BoxDecoration(
                                              color: context.appTheme.white,

                                              borderRadius:
                                                  BorderRadius.circular(
                                                    context.radius(18),
                                                  ),
                                              border: Border.all(
                                                color: context.appTheme.border,
                                              ),
                                            ),

                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    context.radius(18),
                                                  ),

                                              child: AppCachedImage(
                                                imageUrl: category.image,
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
                                                  category.name,

                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,

                                                  style: TextStyle(
                                                    fontSize: context.sp(17),
                                                    fontWeight: FontWeight.bold,
                                                    color: context
                                                        .appTheme
                                                        .textPrimary,
                                                  ),
                                                ),

                                                // SizedBox(height: context.hp(0.4)),

                                                // Text(
                                                //   '6 brands . 12 vendors ',
                                                //   maxLines: 1,
                                                //   overflow: TextOverflow.ellipsis,
                                                //   style: TextStyle(
                                                //     fontSize: context.sp(14),
                                                //     fontWeight: FontWeight.w600,
                                                //     color: context.appTheme.textSecondary,
                                                //   ),
                                                // ),
                                              ],
                                            ),
                                          ),

                                          SizedBox(width: context.wp(2)),

                                          Container(
                                            width: context.wp(7),
                                            height: context.wp(7),

                                            decoration: BoxDecoration(
                                              color: context.appTheme.primary,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: context
                                                      .appTheme
                                                      .primary
                                                      .withValues(alpha: 0.5),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 0),
                                                ),
                                              ],
                                            ),

                                            child: Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: context.appTheme.white,
                                              size: context.sp(15),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ] else ...[
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: state.categories.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    mainAxisSpacing: context.hp(1.8),
                                    crossAxisSpacing: context.wp(3),
                                    childAspectRatio: 0.78,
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
                                        'categoryId': category.id,
                                        'title': category.name,
                                        'image': category.image,
                                      },
                                    );
                                  },

                                  child: categoryCard(
                                    context,
                                    title: category.name,
                                    image: category.image,
                                    isSelected: state.selectedIndex == index,
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: context.hp(2.5)),
                            if (state.isPaginationLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: context.hp(2),
                                ),
                                child: SizedBox(
                                  width: context.wp(6),
                                  height: context.wp(6),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: context.appTheme.primary,
                                  ),
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,

                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      state.selectedCategory?.name ?? '',

                                      style: TextStyle(
                                        fontSize: context.sp(24),
                                        fontWeight: FontWeight.w700,
                                        color: context.appTheme.textPrimary,
                                      ),
                                    ),

                                    SizedBox(height: context.hp(0.3)),

                                    Text(
                                      'Top brands · Best vendors',

                                      style: TextStyle(
                                        fontSize: context.sp(14),
                                        fontWeight: FontWeight.w500,
                                        color: context.appTheme.textSecondary,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
