import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';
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
        categoryId: categoryId,
        category: category,
        image: image,
      ),
    );
  }
}

class _DiscoverProductsView extends StatefulWidget {
  final String categoryId;
  final String category;
  final String image;

  const _DiscoverProductsView({
    required this.categoryId,
    required this.category,
    required this.image,
  });

  @override
  State<_DiscoverProductsView> createState() => _DiscoverProductsViewState();
}

class _DiscoverProductsViewState extends State<_DiscoverProductsView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<DiscoverProductsBloc>();
      final state = bloc.state;

      if (state.hasMore && !state.isPaginationLoading) {
        bloc.add(
          DiscoverProductsLoadMore(
            categoryId: widget.categoryId,
            subCategoryId: _getSelectedSubCategoryId(),
          ),
        );
      }
    }
  }

  String? _getSelectedSubCategoryId() {
    final state = context.read<DiscoverProductsBloc>().state;

    if (state.selectedSubCategoryIndex == -1) {
      return null;
    }

    final index = state.selectedSubCategoryIndex;

    if (index < 0 || index >= state.subCategories.length) {
      return null;
    }

    return state.subCategories[index].id;
  }

  void _selectSubCategory({required int index, String? subCategoryId}) {
    context.read<DiscoverProductsBloc>().add(
      DiscoverSubCategorySelected(
        selectedIndex: index,
        categoryId: widget.categoryId,
        subCategoryId: subCategoryId,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DiscoverProductsBloc, DiscoverProductsState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: context.appTheme.background,
          
            appBar: AppAppBar(title: widget.category),
          
            body: state.loadingSubCategories
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // discoverBannerCard(
                        //   context,
                        //   title: widget.category,
                        //   image: widget.image,
                        // ),
          
                        // SizedBox(height: context.hp(2)),
                        SizedBox(
                          height: context.hp(4),
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: state.subCategories.length + 1,
                            separatorBuilder: (_, __) {
                              return SizedBox(width: context.wp(2));
                            },
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return InkWell(
                                  borderRadius: BorderRadius.circular(
                                    context.radius(20),
                                  ),
                                  onTap: () {
                                    _selectSubCategory(index: -1);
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
                                borderRadius: BorderRadius.circular(
                                  context.radius(20),
                                ),
                                onTap: () {
                                  _selectSubCategory(
                                    index: index - 1,
                                    subCategoryId: item.id,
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
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: context.hp(8),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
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
          
                                  SizedBox(height: context.hp(1)),
          
                                  Text(
                                    'No Products Found',
                                    style: TextStyle(
                                      color: context.appTheme.textPrimary,
                                      fontSize: context.sp(18),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (
                                      int index = 0;
                                      index < state.products.length;
                                      index += 2
                                    ) ...[
                                      discoverProductCard(
                                        context,
                                        state.products[index],
                                      ),
          
                                      if (index + 2 < state.products.length)
                                        SizedBox(height: context.hp(1.5)),
                                    ],
                                  ],
                                ),
                              ),
          
                              SizedBox(width: context.wp(3.5)),
          
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(top: context.hp(3.5)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      for (
                                        int index = 1;
                                        index < state.products.length;
                                        index += 2
                                      ) ...[
                                        discoverProductCard(
                                          context,
                                          state.products[index],
                                        ),
          
                                        if (index + 2 < state.products.length)
                                          SizedBox(height: context.hp(2.2)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
          
                        if (state.isPaginationLoading)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: context.hp(2),
                            ),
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
          
                        SizedBox(height: context.hp(2)),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
