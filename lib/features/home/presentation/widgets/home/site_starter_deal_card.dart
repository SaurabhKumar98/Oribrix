import 'dart:async';

import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_tone.dart';

class _BannerPalette {
  final Color start;
  final Color end;
  final Color chip;
  final Color chipText;
  final Color text;

  const _BannerPalette({
    required this.start,
    required this.end,
    required this.chip,
    required this.chipText,
    this.text = Colors.white,
  });

  Color cardColor(Color paper) {
    return Color.alphaBlend(start.withValues(alpha: 0.8), paper);
  }

  Color get ink => Color.lerp(start, Colors.black, 0.6)!;
}

Color? _parseHex(String? value) {
  if (value == null) {
    return null;
  }

  var hex = value.trim().replaceAll('#', '');

  if (hex.length == 6) {
    hex = 'FF$hex';
  }

  if (hex.length != 8) {
    return null;
  }

  final parsed = int.tryParse(hex, radix: 16);

  return parsed == null ? null : Color(parsed);
}

Color _onColor(Color background) {
  return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : Colors.black;
}

class SiteStarterDealCard extends StatefulWidget {
  final List<BroadCast>? broadCastData;
  final ValueChanged<BroadCast>? onBannerTap;

  const SiteStarterDealCard({
    super.key,
    required this.broadCastData,
    this.onBannerTap,
  });

  @override
  State<SiteStarterDealCard> createState() => _SiteStarterDealCardState();
}

class _SiteStarterDealCardState extends State<SiteStarterDealCard> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  Timer? _timer;

  int _currentIndex = 0;

  List<BroadCast> get _banners => widget.broadCastData ?? [];

  List<_BannerPalette> _fallbackPalettes(BuildContext context) {
    final theme = context.appTheme;

    return [
      _BannerPalette(
        start: theme.primary,
        end: Color.lerp(theme.primary, Colors.black, 0.4)!,
        chip: const Color(0xFFFFC107),
        chipText: Colors.black,
      ),
      const _BannerPalette(
        start: Color(0xFF2563EB),
        end: Color(0xFF1E1B4B),
        chip: Color(0xFF38BDF8),
        chipText: Color(0xFF0C1A3D),
      ),
      const _BannerPalette(
        start: Color(0xFFF97316),
        end: Color(0xFF9A3412),
        chip: Color(0xFFFFFFFF),
        chipText: Color(0xFF9A3412),
      ),
      const _BannerPalette(
        start: Color(0xFF7C3AED),
        end: Color(0xFF3B0764),
        chip: Color(0xFFFDE047),
        chipText: Color(0xFF3B0764),
      ),
      const _BannerPalette(
        start: Color(0xFF0D9488),
        end: Color(0xFF134E4A),
        chip: Color(0xFFFCD34D),
        chipText: Color(0xFF134E4A),
      ),
      const _BannerPalette(
        start: Color(0xFFE11D48),
        end: Color(0xFF881337),
        chip: Color(0xFFFFE4E6),
        chipText: Color(0xFF881337),
      ),
    ];
  }

  _BannerPalette _paletteFor(
    BuildContext context,
    BroadCast banner,
    int index,
  ) {
    final fallbacks = _fallbackPalettes(context);
    final fallback = fallbacks[index % fallbacks.length];

    final base = _parseHex(banner.color);

    if (base == null) {
      return fallback;
    }

    return _BannerPalette(
      start: base,
      end: Color.lerp(base, Colors.black, 0.4)!,
      chip: base,
      chipText: _onColor(base),
    );
  }

  String _signature(List<BroadCast>? list) {
    return (list ?? [])
        .map((b) => '${b.id}|${b.color}|${b.updatedAt}')
        .join(',');
  }

  void _publishTone() {
    if (!mounted) {
      return;
    }

    if (_banners.isEmpty) {
      HomeTone.notifier.value = null;
      return;
    }

    final index = _currentIndex.clamp(0, _banners.length - 1);
    final palette = _paletteFor(context, _banners[index], index);

    HomeTone.notifier.value = HomeTone(start: palette.start, end: palette.end);
  }

  void _publishToneAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _publishTone());
  }

  void _jumpToLoopStart() {
    if (!mounted || !_pageController.hasClients || _banners.length <= 1) {
      return;
    }

    _currentIndex = 0;
    _pageController.jumpToPage(_banners.length * 1000);
  }

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
    _publishToneAfterFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToLoopStart());
  }

  @override
  void didUpdateWidget(covariant SiteStarterDealCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_signature(oldWidget.broadCastData) !=
        _signature(widget.broadCastData)) {
      if (_currentIndex >= _banners.length) {
        _currentIndex = 0;
      }
      _startAutoPlay();
      _publishToneAfterFrame();
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToLoopStart());
    }
  }

  void _startAutoPlay() {
    _timer?.cancel();

    if (_banners.length <= 1) {
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients || !TickerMode.of(context)) {
        return;
      }

      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentIndex = _currentIndex.clamp(0, _banners.length - 1);
    final currentPalette = _paletteFor(
      context,
      _banners[currentIndex],
      currentIndex,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: context.hp(22),
          child: PageView.builder(
            controller: _pageController,
            clipBehavior: Clip.none,
            itemCount: _banners.length > 1 ? null : 1,
            onPageChanged: (page) {
              setState(() {
                _currentIndex = page % _banners.length;
              });
              _publishTone();
            },
            itemBuilder: (context, page) {
              final index = page % _banners.length;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(1.2)),
                child: _buildBannerCard(
                  context,
                  _banners[index],
                  _paletteFor(context, _banners[index], index),
                ),
              );
            },
          ),
        ),
        if (_banners.length > 1) ...[
          SizedBox(height: context.hp(1.2)),
          _buildPageIndicator(context, currentPalette.start),
        ],
      ],
    );
  }

  Widget _buildBannerCard(
    BuildContext context,
    BroadCast banner,
    _BannerPalette palette,
  ) {
    final String title = banner.title.trim();
    final String body = banner.body.trim();

    final String? imageUrl = banner.images.isNotEmpty
        ? banner.images.first
        : null;

    final bool tappable = widget.onBannerTap != null && banner.hasAction;
    final bool hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: tappable ? () => widget.onBannerTap!(banner) : null,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.cardColor(context.appTheme.white),
          borderRadius: BorderRadius.circular(context.radius(20)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(1.5),
                  context.wp(2),
                  context.hp(1.5),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (title.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(2.6),
                                vertical: context.hp(0.5),
                              ),
                              decoration: BoxDecoration(
                                color: palette.chip,
                                borderRadius: BorderRadius.circular(
                                  context.radius(20),
                                ),
                              ),
                              child: Text(
                                title.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(10),
                                  fontWeight: FontWeight.w900,
                                  color: palette.chipText,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          if (title.isNotEmpty)
                            SizedBox(height: context.hp(1.4)),
                          if (body.isNotEmpty)
                            Text(
                              body,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: context.sp(13),
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                                color: palette.ink,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (hasImage)
              Padding(
                padding: EdgeInsets.only(
                  right: context.wp(3),
                  top: context.hp(1.5),
                  bottom: context.hp(1.5),
                ),
                child: Container(
                  width: context.wp(30),
                  height: context.wp(30),
                  padding: EdgeInsets.all(context.wp(1.5)),
                
                  child: IgnorePointer(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      cacheHeight: 400,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(BuildContext context, Color activeColor) {
    final theme = context.appTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_banners.length, (index) {
        final bool isSelected = index == _currentIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: EdgeInsets.symmetric(horizontal: context.wp(0.8)),
          width: isSelected ? context.wp(6) : context.wp(1.8),
          height: context.wp(1.8),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor
                : theme.border.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(context.radius(10)),
          ),
        );
      }),
    );
  }
}