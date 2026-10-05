import 'dart:async';

import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

class TrendingProductsCarousel extends StatefulWidget {
  const TrendingProductsCarousel({
    super.key,
    required this.products,
    required this.onProductTap,
  });

  final List<TrendingProduct> products;
  final Future<void> Function(String productId) onProductTap;

  @override
  State<TrendingProductsCarousel> createState() =>
      _TrendingProductsCarouselState();
}

class _TrendingProductsCarouselState extends State<TrendingProductsCarousel> {
  late final PageController _pageController;
  Timer? _autoScrollTimer;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(viewportFraction: 0.7);

    _startAutoScroll();
  }

  void _startAutoScroll() {
    if (widget.products.length <= 1) {
      return;
    }

    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) {
        return;
      }

      _pageController.animateToPage(
        _currentIndex + 1,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.products;

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: context.hp(16),
        child: PageView.builder(
          controller: _pageController,
          itemCount: products.length > 1 ? 10000 : 1,
          padEnds: true,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (index) {
            if (!mounted) {
              return;
            }

            setState(() {
              _currentIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final productIndex = index % products.length;
            final product = products[productIndex];

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(1.5)),
              child: _buildProductCard(context, product, productIndex),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    TrendingProduct product,
    int index,
  ) {
    final isDarkContent = _isDarkContent(index);

    final primaryTextColor = isDarkContent
        ? context.appTheme.black
        : context.appTheme.white;

    final buttonBackground = isDarkContent
        ? context.appTheme.black
        : context.appTheme.white;

    final buttonTextColor = isDarkContent
        ? context.appTheme.white
        : context.appTheme.black;

    final iconBackground = isDarkContent
        ? context.appTheme.black.withValues(alpha: 0.10)
        : context.appTheme.white.withValues(alpha: 0.18);

    return GestureDetector(
      onTap: () {
        widget.onProductTap(product.productId);
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: _getCardGradient(index),
          borderRadius: BorderRadius.circular(context.radius(15)),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.black.withValues(alpha: 0.08),
              blurRadius: context.radius(7),
              offset: Offset(0, context.hp(0.35)),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildProductImage(context, product),
            Expanded(
              child: _buildProductDetails(
                context,
                product,
                primaryTextColor,
                buttonBackground,
                buttonTextColor,
                iconBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context, TrendingProduct product) {
    final double imageBoxSize = context.hp(10);

    return Padding(
      padding: EdgeInsets.only(left: context.wp(2.5)),
      child: Container(
        width: imageBoxSize,
        height: imageBoxSize,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(10)),
        ),
        child: AppCachedImage(
          imageUrl: product.image,
          width: imageBoxSize,
          height: imageBoxSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildProductDetails(
    BuildContext context,
    TrendingProduct product,
    Color textColor,
    Color buttonBackground,
    Color buttonTextColor,
    Color iconBackground,
  ) {
    return Padding(
      padding: EdgeInsets.only(
        left: context.wp(2.5),
        right: context.wp(2.5),
        top: context.hp(1),
        bottom: context.hp(1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: context.hp(0.5)),
                Text(
                  '₹${product.sellingPrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Row(
            children: [
              SizedBox(
                height: context.hp(3),
                child: ElevatedButton(
                  onPressed: () {
                    widget.onProductTap(product.productId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonBackground,
                    foregroundColor: buttonTextColor,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: context.wp(2.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(7)),
                    ),
                  ),
                  child: Text(
                    'Shop Now',
                    style: TextStyle(
                      color: buttonTextColor,
                      fontSize: context.sp(9.5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const Spacer(),

              Container(
                width: context.wp(7),
                height: context.wp(7),
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: textColor,
                  size: context.sp(16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isDarkContent(int index) {
    const darkContentCards = {0, 1, 3, 4, 7};

    return darkContentCards.contains(index % 8);
  }

  LinearGradient _getCardGradient(int index) {
    const gradients = [
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE0A3), Color(0xFFE87500)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF3A6), Color(0xFFE5A900)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB9E7FF), Color(0xFF2878C8)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFC8F3C5), Color(0xFF3D9B45)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEACCF4), Color(0xFF9147A8)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFC8C8), Color(0xFFD94A4A)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD0D9FF), Color(0xFF5367C9)],
      ),

      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFD7B8), Color(0xFFE66A32)],
      ),
    ];

    return gradients[index % gradients.length];
  }
}
