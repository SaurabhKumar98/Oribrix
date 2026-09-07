import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

class ProductImageSection extends StatefulWidget {
  final String thumbnail;
  final List<String> images;

  const ProductImageSection({
    super.key,
    required this.thumbnail,
    required this.images,
  });

  @override
  State<ProductImageSection> createState() => _ProductImageSectionState();
}

class _ProductImageSectionState extends State<ProductImageSection> {
  late final PageController _pageController;

  int _currentIndex = 0;

  List<String> get _galleryImages {
    final thumbnail = widget.thumbnail.trim();

    final otherImages = widget.images
        .where((image) => image.trim().isNotEmpty && image.trim() != thumbnail)
        .toList();

    if (thumbnail.isEmpty) {
      return otherImages;
    }

    return [thumbnail, ...otherImages];
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openImageGallery() {
    if (_galleryImages.isEmpty) return;

    showDialog(
      context: context,
      barrierColor: context.appTheme.black.withValues(alpha: 0.94),
      barrierDismissible: true,
      builder: (_) {
        return _ImageGalleryDialog(
          images: _galleryImages,
          initialIndex: _currentIndex,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final galleryImages = _galleryImages;

    if (galleryImages.isEmpty) {
      return _ImageNotAvailable(context);
    }

    return SizedBox(
      width: double.infinity,
      height: context.hp(40),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(context.radius(40)),
          bottomRight: Radius.circular(context.radius(40)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: galleryImages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _openImageGallery,
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: AppCachedImage(
                      imageUrl: galleryImages[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),

            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        context.appTheme.black.withValues(alpha: 0.52),
                        context.appTheme.black.withValues(alpha: 0.20),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.32, 0.72],
                    ),
                  ),
                ),
              ),
            ),

            if (galleryImages.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: context.hp(1.8),
                child: _DotIndicator(
                  count: galleryImages.length,
                  selectedIndex: _currentIndex,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ImageNotAvailable(BuildContext context) {
    return Container(
      width: double.infinity,
      height: context.hp(40),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(context.radius(28)),
          bottomRight: Radius.circular(context.radius(28)),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: context.wp(22),
            height: context.wp(22),
            decoration: BoxDecoration(
              color: context.appTheme.primary.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.image_not_supported_outlined,
              size: context.sp(44),
              color: context.appTheme.primary.withValues(alpha: 0.55),
            ),
          ),
          SizedBox(height: context.hp(1.5)),
          Text(
            'Image not available',
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final int count;
  final int selectedIndex;

  const _DotIndicator({required this.count, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isSelected = index == selectedIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: EdgeInsets.symmetric(horizontal: context.wp(0.7)),
          width: isSelected ? context.wp(5.5) : context.wp(1.8),
          height: context.wp(1.8),
          decoration: BoxDecoration(
            color: isSelected
                ? context.appTheme.white
                : context.appTheme.white.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(context.radius(30)),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: context.appTheme.black.withValues(alpha: 0.25),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class _ImageGalleryDialog extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImageGalleryDialog({required this.images, required this.initialIndex});

  @override
  State<_ImageGalleryDialog> createState() => _ImageGalleryDialogState();
}

class _ImageGalleryDialogState extends State<_ImageGalleryDialog> {
  late final PageController _pageController;

  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectImage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: double.infinity,
        height: MediaQuery.sizeOf(context).height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: AppCachedImage(
                      imageUrl: widget.images[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),

            Positioned(
              top: MediaQuery.paddingOf(context).top + context.hp(1.2),
              right: context.wp(4),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: context.wp(11),
                  height: context.wp(11),
                  decoration: BoxDecoration(
                    color: context.appTheme.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appTheme.white.withValues(alpha: 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.appTheme.black.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: context.appTheme.white,
                    size: context.sp(22),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: context.hp(28),
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        context.appTheme.black.withValues(alpha: 0.85),
                        context.appTheme.black.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            if (widget.images.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomPadding + context.hp(20),
                child: _DotIndicator(
                  count: widget.images.length,
                  selectedIndex: _currentIndex,
                ),
              ),

            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + context.hp(3),
              child: SizedBox(
                height: context.wp(18),
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.images.length,
                  separatorBuilder: (_, __) {
                    return SizedBox(width: context.wp(2.5));
                  },
                  itemBuilder: (context, index) {
                    final isSelected = index == _currentIndex;

                    return GestureDetector(
                      onTap: () {
                        _selectImage(index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        width: context.wp(17),
                        height: context.wp(17),
                        padding: EdgeInsets.all(context.wp(0.7)),
                        decoration: BoxDecoration(
                          color: context.appTheme.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(
                            context.radius(13),
                          ),
                          border: Border.all(
                            color: isSelected
                                ? context.appTheme.white
                                : context.appTheme.white.withValues(
                                    alpha: 0.35,
                                  ),
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appTheme.black.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            context.radius(10),
                          ),
                          child: AppCachedImage(
                            imageUrl: widget.images[index],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
