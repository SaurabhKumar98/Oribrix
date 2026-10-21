import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/review_card.dart';

class ProductReviewsScreen extends StatelessWidget {
  final String productId;

  const ProductReviewsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailsBloc>(
      create: (_) =>
          sl<ProductDetailsBloc>()
            ..add(ProductReviewsLoaded(productId: productId)),
      child: _ProductReviewsView(productId: productId),
    );
  }
}

class _ProductReviewsView extends StatefulWidget {
  final String productId;

  const _ProductReviewsView({required this.productId});

  @override
  State<_ProductReviewsView> createState() => _ProductReviewsViewState();
}

class _ProductReviewsViewState extends State<_ProductReviewsView> {
  static const int _animatedItems = 8;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<ProductDetailsBloc>();
      final state = bloc.state;

      if (state.hasMore && !state.isPaginationLoading) {
        bloc.add(ProductReviewsLoadMore(productId: widget.productId));
      }
    }
  }

  void _reload() {
    context.read<ProductDetailsBloc>().add(
      ProductReviewsLoaded(productId: widget.productId),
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
    return Scaffold(
      backgroundColor: context.appTheme.background,
      appBar: AppBar(
        backgroundColor: context.appTheme.white,
        surfaceTintColor: context.appTheme.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(context.radius(10)),
          child: const AppBackButton(),
        ),
        centerTitle: true,
        title: Text(
          'Ratings & reviews',
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.appTheme.border.withValues(alpha: 0.7),
          ),
        ),
      ),
      body: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          Widget content;

          if (state.reviewsLoading && state.reviews.isEmpty) {
            content = _buildSkeleton(context);
          } else if (state.errorMessage != null && state.reviews.isEmpty) {
            content = _buildError(context, state.errorMessage!);
          } else if (state.reviews.isEmpty) {
            content = _buildEmpty(context);
          } else {
            content = _buildList(context, state);
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: KeyedSubtree(
              key: ValueKey(
                state.reviews.isEmpty
                    ? (state.reviewsLoading
                          ? 'loading'
                          : state.errorMessage != null
                          ? 'error'
                          : 'empty')
                    : 'list',
              ),
              child: content,
            ),
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, ProductDetailsState state) {
    final bool showFooter = state.isPaginationLoading || !state.hasMore;

    return RefreshIndicator(
      color: context.appTheme.primary,
      onRefresh: () async {
        _reload();
      },
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(2),
          context.wp(4),
          context.hp(4),
        ),
        itemCount: state.reviews.length + 1 + (showFooter ? 1 : 0),
        separatorBuilder: (_, __) => SizedBox(height: context.hp(1.4)),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: EdgeInsets.only(bottom: context.hp(0.2)),
              child: ProductSectionTitle(
                title: 'What customers say',
                subtitle:
                    'Showing ${state.reviews.length}${state.hasMore ? '+' : ''} reviews',
              ),
            );
          }

          final reviewIndex = index - 1;

          if (reviewIndex >= state.reviews.length) {
            if (state.isPaginationLoading) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(1)),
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

            return Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(1)),
              child: Center(
                child: Text(
                  "You've seen all the reviews",
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ),
            );
          }

          final review = state.reviews[reviewIndex];

          final card = ReviewCard(
            name: review.name,
            rating: review.rating,
            comment: review.comment,
            profileImg: review.profileImg,
          );

          if (reviewIndex < _animatedItems) {
            return FadeSlideIn(index: reviewIndex, child: card);
          }

          return card;
        },
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return SkeletonPulse(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(context.wp(4)),
        itemCount: 5,
        separatorBuilder: (_, __) => SizedBox(height: context.hp(1.4)),
        itemBuilder: (context, index) {
          return ProductCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonBox(
                      width: context.wp(11),
                      height: context.wp(11),
                      circle: true,
                    ),
                    SizedBox(width: context.wp(3)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: context.wp(32), height: 12),
                        SizedBox(height: context.hp(0.8)),
                        SkeletonBox(width: context.wp(22), height: 10),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: context.hp(1.6)),
                const SkeletonBox(width: double.infinity, height: 11),
                SizedBox(height: context.hp(0.9)),
                SkeletonBox(width: context.wp(60), height: 11),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.wp(22),
              height: context.wp(22),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.rate_review_outlined,
                size: context.sp(34),
                color: context.appTheme.primary,
              ),
            ),
            SizedBox(height: context.hp(2)),
            Text(
              'No reviews yet',
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              'Reviews from customers who bought this product will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                height: 1.45,
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.wp(22),
              height: context.wp(22),
              decoration: BoxDecoration(
                color: context.appTheme.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: context.sp(34),
                color: context.appTheme.error,
              ),
            ),
            SizedBox(height: context.hp(2)),
            Text(
              "Couldn't load reviews",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                height: 1.45,
                color: context.appTheme.textSecondary,
              ),
            ),
            SizedBox(height: context.hp(2.5)),
            ProductPillButton(label: 'Try again', onTap: _reload),
          ],
        ),
      ),
    );
  }
}