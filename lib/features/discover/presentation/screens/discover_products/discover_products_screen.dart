import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_banner_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_filter_chip.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';

class DiscoverProductsScreen extends StatelessWidget {
  final String categoryId;
  final String category;
  final String image;

  const DiscoverProductsScreen({
    super.key,
    required this.categoryId,
    required this.category,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscoverProductsBloc(sl<DiscoverProductsRepository>())
        ..add(DiscoverSubCategoriesLoaded(categoryId))
        ..add(DiscoverProductsLoaded(categoryId: categoryId)),
      child: _DiscoverProductsView(
        category: category,
        image: image,
        categoryId: categoryId,
      ),
    );
  }
}

class _DiscoverProductsView extends StatelessWidget {
  final String categoryId;
  final String category;
  final String image;

  const _DiscoverProductsView({
    required this.category,
    required this.image,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    print("Image:$image");
    return BlocConsumer<DiscoverProductsBloc, DiscoverProductsState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(title: category),
          body: state.loadingSubCategories
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(context.wp(4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      discoverBannerCard(
                        context,
                        title: category,
                        image: image,
                      ),
                      SizedBox(height: context.hp(2)),
                      SizedBox(
                        height: context.hp(5),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.subCategories.length + 1,
                          separatorBuilder: (_, __) =>
                              SizedBox(width: context.wp(2)),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return InkWell(
                                onTap: () {
                                  context.read<DiscoverProductsBloc>().add(
                                    DiscoverSubCategorySelected(
                                      selectedIndex: -1,
                                      categoryId: categoryId,
                                    ),
                                  );
                                },
                                child: discoverFilterChip(
                                  context,
                                  title: 'All',
                                  selected:
                                      state.selectedSubCategoryIndex == -1,
                                ),
                              );
                            }

                            final item = state.subCategories[index - 1];

                            return InkWell(
                              onTap: () {
                                context.read<DiscoverProductsBloc>().add(
                                  DiscoverSubCategorySelected(
                                    selectedIndex: index - 1,
                                    subCategoryId: item.id,
                                  ),
                                );
                              },
                              child: discoverFilterChip(
                                context,
                                title: item.name,
                                selected:
                                    state.selectedSubCategoryIndex == index - 1,
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: context.hp(2)),

                      if (state.loadingProducts)
                        const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (state.products.isEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: context.hp(5)),
                            child: Column(
                              children: [
                                AppLottie(
                                  asset: AppLottieAssets.notFound,
                                  height: context.hp(20),
                                ),
                                Text(
                                  'No Products Found',
                                  style: TextStyle(
                                    color: context.appTheme.textPrimary,
                                    fontSize: context.sp(18),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.products.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: context.hp(2)),
                          itemBuilder: (context, index) {
                            return discoverProductCard(
                              context,
                              state.products[index],
                            );
                          },
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
