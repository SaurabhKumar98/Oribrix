import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bottom_action_bar.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bulk_pricing_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/pricing_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_image_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_info_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/reviews_tab_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/specs_tab_section.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailsBloc(
        sl<ProductDetailsRepository>(),
        context.read<CartCubit>(),
      )..add(ProductDetailsLoaded(productId)),
      child: const _ProductDetailsView(),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  const _ProductDetailsView();
  @override
  Widget build(BuildContext context) {
    final GlobalKey<AppCartButtonState> cartKey =
        GlobalKey<AppCartButtonState>();
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        if (state.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: context.appTheme.background,
            bottomNavigationBar: state.product == null
                ? null
                : BottomActionBar(cartKey: cartKey),
            body: Column(
              children: [
                SizedBox(height: context.hp(4)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppBackButton(),
                      InkWell(
                        onTap: () {
                          context.push(AppRoutes.cart,extra: true);
                        },
                        child: AppCartButton(key: cartKey),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.hp(1)),
                if (state.product == null) ...[
                  Center(child: AppLottie(asset: AppLottieAssets.notFound)),
                ] else
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(4),
                        vertical: context.hp(1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ProductImageSection(),
                          SizedBox(height: context.hp(2.5)),
                          const ProductInfoSection(),
                          SizedBox(height: context.hp(2.5)),
                          const PricingSection(),
                          SizedBox(height: context.hp(2)),
                          const BulkPricingSection(),
                          SizedBox(height: context.hp(2)),
                          const SpecsTabSection(),
                          SizedBox(height: context.hp(2)),
                          const ReviewsTabSection(),
                          SizedBox(height: context.hp(12)),
                        ],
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
