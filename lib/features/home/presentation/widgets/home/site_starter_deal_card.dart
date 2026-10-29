import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_tone.dart';

Color? _parseHex(String? value) {
  if (value == null) return null;

  var hex = value.trim().replaceAll('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;

  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? null : Color(parsed);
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
  static const Duration _autoPlayInterval = Duration(seconds: 4);
  static const Duration _slideDuration = Duration(milliseconds: 450);
  static const int _loopMultiplier = 1000;

  static const LinearGradient _overlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x1F000000), Color(0x59000000), Color(0xC7000000)],
    stops: [0, 0.45, 1],
  );

  late final PageController _pageController;
  final ValueNotifier<int> _indexNotifier = ValueNotifier<int>(0);
  Timer? _timer;

  List<BroadCast> get _banners => widget.broadCastData ?? const [];

  Color _colorFor(BroadCast banner) =>
      _parseHex(banner.color) ?? context.appTheme.primary;

  String _signature(List<BroadCast>? list) {
    return (list ?? const [])
        .map((b) => '${b.id}|${b.color}|${b.updatedAt}')
        .join(',');
  }

  @override
  void initState() {
    super.initState();
    final count = _banners.length;
    final initialPage = count > 1 ? count * _loopMultiplier : 0;
    _pageController = PageController(initialPage: initialPage);
    _startAutoPlay();
    WidgetsBinding.instance.addPostFrameCallback((_) => _publishTone());
  }

  @override
  void didUpdateWidget(covariant SiteStarterDealCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_signature(oldWidget.broadCastData) ==
        _signature(widget.broadCastData)) {
      return;
    }

    _indexNotifier.value = 0;
    _startAutoPlay();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_pageController.hasClients && _banners.length > 1) {
        _pageController.jumpToPage(_banners.length * _loopMultiplier);
      }
      _publishTone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _indexNotifier.dispose();
    super.dispose();
  }

  void _publishTone() {
    if (!mounted) return;

    if (_banners.isEmpty) {
      HomeTone.notifier.value = null;
      return;
    }

    final index = _indexNotifier.value.clamp(0, _banners.length - 1);
    final color = _colorFor(_banners[index]);
    HomeTone.notifier.value = HomeTone(start: color, end: color);
  }

  void _startAutoPlay() {
    _timer?.cancel();
    if (_banners.length <= 1) return;

    _timer = Timer.periodic(_autoPlayInterval, (_) {
      if (!mounted || !_pageController.hasClients || !TickerMode.of(context)) {
        return;
      }
      _pageController.nextPage(
        duration: _slideDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _timer?.cancel();
    } else if (notification is ScrollEndNotification) {
      _startAutoPlay();
    }
    return false;
  }

  void _onPageChanged(int page) {
    _indexNotifier.value = page % _banners.length;
    _publishTone();
  }

  @override
  Widget build(BuildContext context) {
    final banners = _banners;
    if (banners.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: width / 2.1,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              controller: _pageController,
              itemCount: banners.length > 1 ? null : 1,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, page) {
                final banner = banners[page % banners.length];

                return RepaintBoundary(
                  child: _BannerCard(
                    key: ValueKey(banner.id),
                    banner: banner,
                    color: _colorFor(banner),
                    cacheWidth: cacheWidth,
                    overlay: _overlayGradient,
                    onTap: widget.onBannerTap,
                  ),
                );
              },
            ),
          ),
        ),
        if (banners.length > 1) ...[
          SizedBox(height: context.hp(1.2)),
          _PageIndicator(
            count: banners.length,
            indexListenable: _indexNotifier,
            activeColorOf: (i) => _colorFor(banners[i]),
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  final BroadCast banner;
  final Color color;
  final int cacheWidth;
  final LinearGradient overlay;
  final ValueChanged<BroadCast>? onTap;

  const _BannerCard({
    super.key,
    required this.banner,
    required this.color,
    required this.cacheWidth,
    required this.overlay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final title = banner.title.trim();
    final body = banner.body.trim();
    final imageUrl = banner.images.isNotEmpty ? banner.images.first : '';
    final hasImage = imageUrl.isNotEmpty;
    final tappable = onTap != null && banner.hasAction;

    return GestureDetector(
      onTap: tappable ? () => onTap!(banner) : null,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(context.radius(20)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                gaplessPlayback: true,
                filterQuality: FilterQuality.low,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            DecoratedBox(decoration: BoxDecoration(gradient: overlay)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1.6),
                context.wp(4),
                context.hp(1.8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title.isNotEmpty)
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(9.5),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        if (title.isNotEmpty && body.isNotEmpty)
                          SizedBox(height: context.hp(0.6)),
                        if (body.isNotEmpty)
                          Text(
                            body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(16),
                              fontWeight: FontWeight.w400,
                              height: 1.15,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (tappable) ...[
                    SizedBox(width: context.wp(3)),
                    Container(
                      width: context.wp(11),
                      height: context.wp(11),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.north_east_rounded,
                        size: context.sp(18),
                        color: theme.navy,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final ValueListenable<int> indexListenable;
  final Color Function(int index) activeColorOf;

  const _PageIndicator({
    required this.count,
    required this.indexListenable,
    required this.activeColorOf,
  });

  @override
  Widget build(BuildContext context) {
    final inactive = context.appTheme.border.withValues(alpha: 0.9);
    final radius = BorderRadius.circular(context.radius(10));
    final dotSize = context.wp(1.8);
    final activeWidth = context.wp(6);
    final margin = EdgeInsets.symmetric(horizontal: context.wp(0.8));

    return ValueListenableBuilder<int>(
      valueListenable: indexListenable,
      builder: (context, current, _) {
        final activeColor = activeColorOf(current.clamp(0, count - 1));

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final selected = index == current;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              margin: margin,
              width: selected ? activeWidth : dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: selected ? activeColor : inactive,
                borderRadius: radius,
              ),
            );
          }),
        );
      },
    );
  }
}