import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_cart_button.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bottom_action_bar.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bulk_pricing_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/pricing_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_image_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_info_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/similar_products_section.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/specs_tab_section.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductDetailsBloc(
            sl<ProductDetailsRepository>(),
            context.read<CartCubit>(),
          )..add(ProductDetailsLoaded(productId)),
        ),
        BlocProvider(create: (_) => sl<QuantitySelectorBloc>()),
      ],
      child: _ProductDetailsView(productId: productId),
    );
  }
}

class _ProductDetailsView extends StatefulWidget {
  final String productId;
  const _ProductDetailsView({required this.productId});

  @override
  State<_ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<_ProductDetailsView> {
  final GlobalKey<AppCartButtonState> cartKey = GlobalKey<AppCartButtonState>();

  final ScrollController _scrollController = ScrollController();

  bool _showSolidAppBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset > 280;

    if (shouldShow != _showSolidAppBar) {
      setState(() {
        _showSolidAppBar = shouldShow;
      });
    }
  }

  bool _isPopping = false;

  void _popWithProductResult() {
    if (_isPopping || !mounted) {
      return;
    }

    _isPopping = true;

    final productState = context.read<ProductDetailsBloc>().state;

    final product = productState.product;

    int itemCount = product?.itemCount ?? 0;

    if (productState.product?.itemCount == 0) {
      itemCount = 0;
    }

    context.pop({'productId': widget.productId, 'itemCount': itemCount});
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        _popWithProductResult();
      },

      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) =>
            previous.isLoading &&
            !current.isLoading &&
            current.errorMessage == null,
        listener: (context, quantityState) {
          if (quantityState.productId == widget.productId) {
            context.read<ProductDetailsBloc>().add(
              ProductDetailsLoaded(widget.productId),
            );
          }
        },
        child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
          builder: (context, state) {
            if (state.loading) {
              return Scaffold(
                backgroundColor: context.appTheme.background,
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            if (state.product == null) {
              return Scaffold(
                backgroundColor: context.appTheme.background,
                body: SafeArea(
                  child: Center(
                    child: AppLottie(asset: AppLottieAssets.notFound),
                  ),
                ),
              );
            }

            return Scaffold(
              backgroundColor: context.appTheme.black,
              bottomNavigationBar: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.08,
                child: BottomActionBar(
                  cartKey: cartKey,
                  productId: widget.productId,
                ),
              ),
              body: ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(context.radius(40)),
                  bottomRight: Radius.circular(context.radius(40)),
                ),
                child: Container(
                  color: context.appTheme.white,
                  child: Stack(
                    children: [
                      CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverToBoxAdapter(
                            child: ProductImageSection(
                              thumbnail: state.product?.product.thumbnail ?? '',
                              images: state.product?.product.images ?? [],
                            ),
                          ),
                          SliverList(
                            delegate: SliverChildListDelegate([
                              SizedBox(height: context.hp(2)),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(4),
                                ),
                                child: ProductInfoSection(
                                  productId: widget.productId,
                                ),
                              ),
                              SizedBox(height: context.hp(1.5)),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(4),
                                ),
                                child: const PricingSection(),
                              ),
                              SizedBox(height: context.hp(1)),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(4),
                                ),
                                child: const BulkPricingSection(),
                              ),
                              SizedBox(height: context.hp(1)),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(4),
                                ),
                                child: const SpecsTabSection(),
                              ),
                              SizedBox(height: context.hp(1.5)),
                              SimilarProductsSection(
                                products: state.product?.similarProducts ?? [],
                              ),
                              SizedBox(height: context.hp(5)),
                            ]),
                          ),
                        ],
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          top: false,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: double.infinity,
                            height:
                                MediaQuery.paddingOf(context).top +
                                context.hp(7),
                            decoration: BoxDecoration(
                              color: _showSolidAppBar
                                  ? context.appTheme.white
                                  : Colors.transparent,
                              boxShadow: _showSolidAppBar
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.06,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: MediaQuery.paddingOf(context).top + 5,
                                left: context.wp(4),
                                right: context.wp(5),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _FloatingActionButton(
                                    child: AppBackButton(
                                      backgroundColor: context.appTheme.white
                                          .withValues(alpha: 0.38),
                                      onTap: _popWithProductResult,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FloatingActionButton extends StatelessWidget {
  final Widget child;

  const _FloatingActionButton({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.wp(11),
      height: context.wp(11),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.appTheme.white.withValues(alpha: 0.96),
        shape: BoxShape.circle,
        border: Border.all(
          color: context.appTheme.border.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}
