import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';

class SiteStarterDealCard extends StatefulWidget {
  final List<BroadCast>? broadCastData;
  final VoidCallback? onTap;

  const SiteStarterDealCard({
    super.key,
    required this.broadCastData,
    this.onTap,
  });

  @override
  State<SiteStarterDealCard> createState() => _SiteStarterDealCardState();
}

class _SiteStarterDealCardState extends State<SiteStarterDealCard> {
  final PageController _pageController = PageController();

  int _currentIndex = 0;

  List<BroadCast> get _banners => widget.broadCastData ?? [];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: context.hp(17),
          child: PageView.builder(
            controller: _pageController,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return _buildBannerCard(context, _banners[index]);
            },
          ),
        ),

        if (_banners.length > 1) ...[
          SizedBox(height: context.hp(1.2)),
          _buildPageIndicator(context),
        ],
      ],
    );
  }

  Widget _buildBannerCard(BuildContext context, BroadCast banner) {
    final String title = banner.title.trim();
    final String body = banner.body.trim();

    final String? imageUrl = banner.images.isNotEmpty
        ? banner.images.first
        : null;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        height: context.hp(20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(22)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDDF6FF), Color(0xFFC5EDFA)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -context.wp(10),
              top: -context.hp(5),
              child: Container(
                width: context.wp(35),
                height: context.wp(35),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
            ),

            if (imageUrl != null && imageUrl.isNotEmpty)
              Positioned(
                right: context.wp(1),
                top: 0,
                bottom: 0,
                width: context.wp(48),
                child: IgnorePointer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            Positioned(
              left: context.wp(4),
              top: context.hp(2),
              bottom: context.hp(2),
              right: context.wp(48 + 1 + 0.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Container(
                      constraints: BoxConstraints(maxWidth: context.wp(38)),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.8),
                        vertical: context.hp(0.8),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107),
                        borderRadius: BorderRadius.circular(context.radius(7)),
                      ),
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(10),
                          
                          fontWeight: FontWeight.w800,
                          color: context.appTheme.black,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),

                  if (title.isNotEmpty) SizedBox(height: context.hp(1)),

                  if (body.isNotEmpty)
                    Text(
                      body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        letterSpacing: -0.2,
                        color: context.appTheme.black,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_banners.length, (index) {
        final bool isSelected = index == _currentIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.symmetric(horizontal: context.wp(0.8)),
          width: isSelected ? context.wp(5) : context.wp(1.8),
          height: context.hp(0.7),
          decoration: BoxDecoration(
            color: isSelected
                ? context.appTheme.primary
                : const Color(0xFFD0D5D9),
            borderRadius: BorderRadius.circular(context.radius(10)),
          ),
        );
      }),
    );
  }
}
