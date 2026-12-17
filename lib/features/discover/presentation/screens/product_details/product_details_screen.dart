import 'dart:math' as math;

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
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/productVariantSection.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';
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

class _ProductDetailsViewState extends State<_ProductDetailsView>
    with SingleTickerProviderStateMixin {
  static const double _headerTrigger = 280;
  static const int _sectionCount = 6;

  final GlobalKey<AppCartButtonState> cartKey = GlobalKey<AppCartButtonState>();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _headerProgress = ValueNotifier<double>(0);

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  /// The product currently shown (changes when a variant with its own id is picked).
  late String _activeProductId = widget.productId;

  /// attribute name -> selected index (for variants without their own id).
  final Map<String, int> _selectedVariants = {};

  bool _entranceStarted = false;
  bool _isPopping = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _scrollController.hasClients ? _scrollController.offset : 0;
    final progress = ((offset - (_headerTrigger - 80)) / 80).clamp(0.0, 1.0);
    if (progress != _headerProgress.value) {
      _headerProgress.value = progress;
    }
  }

  void _startEntranceOnce() {
    if (_entranceStarted) {
      return;
    }
    _entranceStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _entrance.forward();
      }
    });
  }

  void _popWithProductResult() {
    if (_isPopping || !mounted) {
      return;
    }

    _isPopping = true;

    final productState = context.read<ProductDetailsBloc>().state;
    final int itemCount = productState.product?.itemCount ?? 0;

    context.pop({'productId': _activeProductId, 'itemCount': itemCount});
  }

  void _reload() {
    context.read<ProductDetailsBloc>().add(
      ProductDetailsLoaded(_activeProductId),
    );
  }

  void _onVariantSelected(int index, AdditionalAttributeModel attribute) {
    setState(() {
      _selectedVariants[attribute.name] = index;
    });

    final id = attribute.productId;
    if (id != null && id.isNotEmpty && id != _activeProductId) {
      setState(() => _activeProductId = id);
      _reload();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _headerProgress.dispose();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (ModalRoute.of(context)?.isCurrent != true) return;
        _popWithProductResult();
      },
      child: BlocListener<QuantitySelectorBloc, QuantitySelectorState>(
        listenWhen: (previous, current) =>
            previous.isLoading &&
            !current.isLoading &&
            current.errorMessage == null,
        listener: (context, quantityState) {
          if (quantityState.productId == _activeProductId) {
            _reload();
          }
        },
        child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
          builder: (context, state) {
            if (state.loading && state.product == null) {
              return const _ProductSkeleton();
            }

            if (state.product == null) {
              return _NotFoundView(
                onBack: _popWithProductResult,
                onRetry: _reload,
              );
            }

            _startEntranceOnce();

            return Scaffold(
              backgroundColor: context.appTheme.background,
              bottomNavigationBar: BottomActionBar(
                cartKey: cartKey,
                productId: _activeProductId,
              ),
              body: Stack(
                children: [
                  CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Stack(
                              children: [
                                ProductImageSection(
                                  thumbnail:
                                      state.product?.product.thumbnail ?? '',
                                  images: state.product?.product.images ?? [],
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: IgnorePointer(
                                    child: Container(
                                      height:
                                          MediaQuery.paddingOf(context).top +
                                          context.hp(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withValues(
                                              alpha: 0.14,
                                            ),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            _buildSheet(context, state),
                          ],
                        ),
                      ),
                    ],
                  ),
                  _buildHeader(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context, ProductDetailsState state) {
    final horizontal = EdgeInsets.symmetric(horizontal: context.wp(4));
    final details = state.product;

    Widget section(int index, Widget child, {bool padded = true}) {
      return _Reveal(
        animation: _entrance,
        index: index,
        count: _sectionCount,
        child: padded ? Padding(padding: horizontal, child: child) : child,
      );
    }

    final unit = details?.displayUnit ?? '';
    final attributes = details?.product.additionalAttributes ?? const [];
    final hasVariants = unit.isNotEmpty || attributes.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(top: context.hp(1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          section(0, ProductInfoSection(productId: _activeProductId)),
          if (hasVariants) ...[
            SizedBox(height: context.hp(1)),
            section(
              1,
              ProductVariantSection(
                unit: unit,
                attributes: attributes,
                activeProductId: _activeProductId,
                selected: _selectedVariants,
                onSelected: _onVariantSelected,
              ),
            ),
          ],
          SizedBox(height: context.hp(1)),
          section(2, const PricingSection()),
          section(3, const BulkPricingSection(), padded: false),
          SizedBox(height: context.hp(1.2)),
          section(4, const SpecsTabSection()),
          section(
            5,
            SimilarProductsSection(products: details?.similarProducts ?? []),
            padded: false,
          ),
          SizedBox(height: context.hp(2)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = context.appTheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: _headerProgress,
        builder: (context, progress, _) {
          return Container(
            width: double.infinity,
            height: topInset + context.hp(7),
            decoration: BoxDecoration(
              color: theme.white.withValues(alpha: progress),
              border: Border(
                bottom: BorderSide(
                  color: theme.border.withValues(alpha: 0.7 * progress),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06 * progress),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: EdgeInsets.only(
              top: topInset + 5,
              left: context.wp(4),
              right: context.wp(4),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _FloatingActionButton(
                  child: AppBackButton(
                    backgroundColor: Colors.transparent,
                    onTap: _popWithProductResult,
                  ),
                ),
                Expanded(
                  child: Opacity(
                    opacity: progress,
                    child: Text(
                      'Product details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w700,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: context.wp(11)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  final int count;
  final Widget child;

  const _Reveal({
    required this.animation,
    required this.index,
    required this.count,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final start = (index / count) * 0.55;
    final curve = Interval(
      start,
      math.min(start + 0.45, 1),
      curve: Curves.easeOutCubic,
    );

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = curve.transform(animation.value);
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    final pad = EdgeInsets.symmetric(horizontal: context.wp(4));

    return Scaffold(
      backgroundColor: context.appTheme.background,
      body: SkeletonPulse(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(
                width: double.infinity,
                height: context.hp(40),
                radius: 0,
              ),
              SizedBox(height: context.hp(1.5)),
              Padding(
                padding: pad,
                child: SkeletonBox(
                  width: double.infinity,
                  height: context.hp(18),
                  radius: 20,
                ),
              ),
              SizedBox(height: context.hp(1)),
              Padding(
                padding: pad,
                child: SkeletonBox(
                  width: double.infinity,
                  height: context.hp(12),
                  radius: 20,
                ),
              ),
              SizedBox(height: context.hp(1)),
              Padding(
                padding: pad,
                child: SkeletonBox(
                  width: double.infinity,
                  height: context.hp(14),
                  radius: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotFoundView extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRetry;

  const _NotFoundView({required this.onBack, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(context.wp(4)),
              child: _FloatingActionButton(
                child: AppBackButton(
                  backgroundColor: Colors.transparent,
                  onTap: onBack,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: context.hp(24),
                      child: AppLottie(asset: AppLottieAssets.notFound),
                    ),
                    SizedBox(height: context.hp(1.5)),
                    Text(
                      'Product not available',
                      style: TextStyle(
                        fontSize: context.sp(18),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.8)),
                    Text(
                      'This product was removed or could not be loaded. Check your connection and try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(13),
                        height: 1.4,
                        color: theme.textSecondary,
                      ),
                    ),
                    SizedBox(height: context.hp(2.5)),
                    ProductPillButton(label: 'Try again', onTap: onRetry),
                  ],
                ),
              ),
            ),
          ],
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
    final theme = context.appTheme;

    return Container(
      width: context.wp(11),
      height: context.wp(11),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.white,
        shape: BoxShape.circle,
        border: Border.all(color: theme.border.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}
