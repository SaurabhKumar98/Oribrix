import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:video_player/video_player.dart';

/// Crops a few pixels off every edge of the video, removing any dark
/// edge row/column the video or the GPU scaling leaves behind.
class _EdgeClipper extends CustomClipper<Rect> {
  const _EdgeClipper(this.inset);

  final double inset;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
        inset,
        inset,
        size.width - inset,
        size.height - inset,
      );

  @override
  bool shouldReclip(covariant _EdgeClipper oldClipper) =>
      oldClipper.inset != inset;
}

class SplashAnimationScreen extends StatefulWidget {
  const SplashAnimationScreen({super.key});

  @override
  State<SplashAnimationScreen> createState() => _SplashAnimationScreenState();
}

class _SplashAnimationScreenState extends State<SplashAnimationScreen> {
  static const String _localVideo = 'assets/video/Animation.mp4';

  // Must match the video's background color exactly.
  // Sample it from the first frame of Animation.mp4 if a faint edge remains.
  static const Color _bgColor = Color(0xFF00A5FF);

  // Physical pixels cut from every edge of the video. Raise to 4 or 6
  // if a line is still visible on some phones.
  static const double _edgeInsetPx = 3;

  // Set to false while testing if you want the splash to stay on screen.
  static const bool _enableNavigation = true;

  VideoPlayerController? _controller;
  Timer? _fallbackTimer;

  bool _initialized = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _bgColor,
        systemNavigationBarColor: _bgColor,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _initializeVideo();
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    if (_initialized) return;

    try {
      final controller = VideoPlayerController.asset(
        _localVideo,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _controller = controller;

      await controller.initialize();
      if (!mounted) return;
      debugPrint('SPLASH: initialized ${controller.value.size}');

      await controller.setVolume(0);
      await controller.setLooping(false);
      controller.addListener(_videoListener);

      _initialized = true;
      setState(() {});

      await controller.play();

      // Safety net: if the end-of-video event never fires, still move on.
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer(
        controller.value.duration + const Duration(seconds: 2),
        _navigateNext,
      );
    } catch (e) {
      debugPrint('SPLASH ERROR: $e');
      _navigateNext();
    }
  }

  void _videoListener() {
    final value = _controller?.value;
    if (value == null) return;

    if (value.hasError) {
      _navigateNext();
      return;
    }

    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _navigateNext();
    }
  }

  Future<void> _navigateNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;

    // Hold the last frame briefly so the end isn't cut.
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted || !_enableNavigation) return;

    final token = AppPreferences.getAccessToken();
    final bool isLoggedIn = token != null && token.isNotEmpty;

    if (isLoggedIn) {
      context.go(AppRoutes.dashboard, extra: 0);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    // Loading state: same blue, so there is no black flash.
    if (!_initialized ||
        controller == null ||
        !controller.value.isInitialized) {
      return const Scaffold(backgroundColor: _bgColor);
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: ColoredBox(
        color: _bgColor,
        child: SizedBox.expand(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final dpr = MediaQuery.devicePixelRatioOf(context);
              final videoSize = controller.value.size;

              // Same result as BoxFit.contain...
              final scaleX = constraints.maxWidth / videoSize.width;
              final scaleY = constraints.maxHeight / videoSize.height;
              final scale = scaleX < scaleY ? scaleX : scaleY;

              // ...but snapped down to whole physical pixels, so the GPU
              // never samples a fractional edge (the cause of 1px seams
              // that appear on some phones only).
              final width = (videoSize.width * scale * dpr).floorToDouble() / dpr;
              final height =
                  (videoSize.height * scale * dpr).floorToDouble() / dpr;

              return Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: ClipRect(
                    clipper: _EdgeClipper(_edgeInsetPx / dpr),
                    child: VideoPlayer(controller),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}