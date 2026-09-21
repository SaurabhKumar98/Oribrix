import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

class AppCartSummary extends StatelessWidget {
  const AppCartSummary({super.key, required this.images, required this.onTap});

  final List<String> images;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryCubit, CartSummaryState>(
      builder: (context, state) {
        return _AnimatedCartContainer(
          images: images.take(3).toList(),
          itemCount: state.productCount,
          totalPrice: state.subTotal,
          onTap: onTap,
        );
      },
    );
  }
}

class _AnimatedCartContainer extends StatefulWidget {
  const _AnimatedCartContainer({
    required this.images,
    required this.itemCount,
    required this.totalPrice,
    required this.onTap,
  });

  final List<String> images;
  final int itemCount;
  final double totalPrice;
  final VoidCallback onTap;

  @override
  State<_AnimatedCartContainer> createState() => _AnimatedCartContainerState();
}

class _AnimatedCartContainerState extends State<_AnimatedCartContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _isVisible = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      reverseDuration: const Duration(milliseconds: 550),
    );

    if (widget.itemCount > 0) {
      _isVisible = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.forward(from: 0);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedCartContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemCount == 0 && widget.itemCount > 0) {
      _showCart();
    } else if (oldWidget.itemCount > 0 && widget.itemCount == 0) {
      _hideCart();
    }
  }

  Future<void> _showCart() async {
    if (!mounted) return;

    setState(() {
      _isVisible = true;
    });

    await Future.delayed(const Duration(milliseconds: 30));

    if (!mounted) return;

    await _controller.forward(from: 0);
  }

  Future<void> _hideCart() async {
    if (!mounted) return;

    await _controller.reverse(from: _controller.value);

    if (!mounted) return;

    setState(() {
      _isVisible = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) {
      return const SizedBox.shrink();
    }

    final imageSize = context.wp(9);
    final circleSize = imageSize + context.wp(4);
    final expandedWidth = context.wp(56);

    final height = imageSize + context.hp(3.0);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final animation = Curves.easeOutCubic.transform(_controller.value);

        final width = Tween<double>(
          begin: circleSize,
          end: expandedWidth,
        ).transform(animation);

        final scale = Tween<double>(
          begin: 0.75,
          end: 1.0,
        ).transform(Curves.easeOutBack.transform(animation));

        final translateY = Tween<double>(
          begin: 30,
          end: 0,
        ).transform(Curves.easeOutCubic.transform(animation));

        final radius = Tween<double>(
          begin: circleSize / 2,
          end: context.radius(28),
        ).transform(animation);

        return Center(
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: Container(
                width: width,
                height: height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: context.appTheme.black,
                  borderRadius: BorderRadius.circular(radius),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: animation > 0.95 ? widget.onTap : null,
                    borderRadius: BorderRadius.circular(radius),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildCircle(context, imageSize, animation),
                        _buildExpanded(
                          context,
                          imageSize,
                          expandedWidth,
                          height,
                          animation,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCircle(
    BuildContext context,
    double imageSize,
    double animation,
  ) {
    final opacity = Tween<double>(
      begin: 1,
      end: 0,
    ).transform(Curves.easeIn.transform((animation * 2.2).clamp(0.0, 1.0)));

    final scale = Tween<double>(
      begin: 1,
      end: 0.7,
    ).transform(Curves.easeInBack.transform((animation * 1.8).clamp(0.0, 1.0)));

    return IgnorePointer(
      ignoring: animation > 0.1,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: SizedBox(
            width: imageSize,
            height: imageSize,
            child: _buildCircleContent(context, imageSize),
          ),
        ),
      ),
    );
  }

  Widget _buildExpanded(
    BuildContext context,
    double imageSize,
    double expandedWidth,
    double height,
    double animation,
  ) {
    final contentAnimation = Curves.easeOutCubic.transform(
      ((animation - 0.25) / 0.75).clamp(0.0, 1.0),
    );

    final scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).transform(contentAnimation);

    return IgnorePointer(
      ignoring: animation < 0.95,
      child: Opacity(
        opacity: contentAnimation,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            minWidth: expandedWidth,
            maxWidth: expandedWidth,
            minHeight: height,
            maxHeight: height,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: SizedBox(
                width: expandedWidth,
                height: height,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1.25),
                  ),
                  child: _buildExpandedRow(context, imageSize),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedRow(BuildContext context, double imageSize) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          _buildProductImages(context, imageSize),
          // SizedBox(width: context.wp(1)),
          Expanded(
            child: SizedBox(
              height: imageSize,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'View cart',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appTheme.white,
                        fontSize: context.sp(13),
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: context.hp(0.35)),
                    Text(
                      '${widget.itemCount} '
                      '${widget.itemCount == 1 ? 'item' : 'items'} • '
                      '₹${widget.totalPrice.toStringAsFixed(0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appTheme.white.withValues(alpha: 0.82),
                        fontSize: context.sp(10.5),
                        height: 1,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: context.wp(2.5)),
          Container(
            padding: EdgeInsets.all(context.radius(5)),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.white.withValues(alpha: 0.2)
            ),
            child: Icon(
              Icons.arrow_forward_ios_rounded,
              size: context.sp(14),
              color: context.appTheme.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleContent(BuildContext context, double imageSize) {
    final image = widget.images.isNotEmpty ? widget.images.first : null;

    return Container(
      width: imageSize,
      height: imageSize,
      padding: EdgeInsets.all(context.wp(0.5)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: image != null && image.isNotEmpty
            ? Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Icon(
                    Icons.shopping_cart_rounded,
                    size: context.sp(15),
                    color: context.appTheme.black,
                  );
                },
              )
            : Icon(
                Icons.shopping_cart_rounded,
                size: context.sp(15),
                color: context.appTheme.black,
              ),
      ),
    );
  }

  Widget _buildProductImages(BuildContext context, double imageSize) {
    if (widget.images.isEmpty) {
      return Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(
          color: context.appTheme.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.shopping_cart_rounded,
          size: context.sp(17),
          color: context.appTheme.white,
        ),
      );
    }

    final visibleImages = widget.images.take(3).toList();

    return SizedBox(
      width: imageSize + context.wp(4),
      height: imageSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(visibleImages.length, (index) {
          return Positioned(
            left: context.wp(3) * index,
            top: 0,
            child: Container(
              width: imageSize,
              height: imageSize,
              padding: EdgeInsets.all(context.wp(0.5)),
              decoration: BoxDecoration(
                color: context.appTheme.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.appTheme.black,
                  width: context.wp(0.5),
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  visibleImages[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      Icons.image_outlined,
                      size: context.sp(17),
                      color: context.appTheme.textSecondary,
                    );
                  },
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
