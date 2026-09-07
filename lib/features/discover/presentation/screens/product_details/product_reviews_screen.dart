import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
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

        leading: Padding(
          padding: EdgeInsets.all(context.radius(10)),
          child: const AppBackButton(),
        ),

        centerTitle: true,

        title: Text(
          'Reviews',
          style: TextStyle(
            fontSize: context.sp(19),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
      ),

      body: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          if (state.reviewsLoading && state.reviews.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.reviews.isEmpty) {
            return _buildError(context, state.errorMessage!);
          }

          if (state.reviews.isEmpty) {
            return _buildEmpty(context);
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductDetailsBloc>().add(
                ProductReviewsLoaded(productId: widget.productId),
              );
            },

            child: ListView.separated(
              controller: _scrollController,

              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),

              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(2),
                context.wp(5),
                context.hp(3),
              ),

              itemCount:
                  state.reviews.length + (state.isPaginationLoading ? 1 : 0),

              separatorBuilder: (_, __) {
                return SizedBox(height: context.hp(1.5));
              },

              itemBuilder: (context, index) {
                if (index >= state.reviews.length) {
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

                final review = state.reviews[index];

                return ReviewCard(
                  name: review.name,
                  rating: review.rating,
                  comment: review.comment,
                  profileImg: review.profileImg,
                );
              },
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
              width: context.wp(20),
              height: context.wp(20),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.rate_review_outlined,
                size: context.sp(32),
                color: context.appTheme.primary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            Text(
              'No Reviews Yet',
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.8)),

            Text(
              'This product has not received any reviews yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
                height: 1.4,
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
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(45),
              color: context.appTheme.error,
            ),

            SizedBox(height: context.hp(1.5)),

            Text(
              'Unable to load reviews',
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.7)),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
