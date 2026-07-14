import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bottom_action_bar.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/delivery_tile.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/pricing_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_image_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_info_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_tab_bar.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/seller_card.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/specs_tab_section.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productName;
  const ProductDetailsScreen({super.key, required this.productName});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductDetailsBloc(sl<ProductDetailsRepository>())
            ..add(ProductDetailsLoaded(productName)),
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
        if (state.loading || state.product == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: context.appTheme.background,

            bottomNavigationBar: BottomActionBar(cartKey: cartKey),
            body: Column(
              children: [
                SizedBox(height: context.hp(4)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      AppBackButton(),

                      InkWell(
                        onTap: () {
                          context.push(AppRoutes.dashboard, extra: 2);
                        },
                        child: AppCartButton(key: cartKey),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: context.hp(1)),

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
                        const DeliveryTile(),
                        SizedBox(height: context.hp(2)),
                        const ProductTabBar(),
                        SizedBox(height: context.hp(2)),
                        const SpecsTabSection(),
                        SizedBox(height: context.hp(2)),
                        const SellerCard(),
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
