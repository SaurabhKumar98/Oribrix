import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:video_player/video_player.dart';

class SplashAnimationScreen extends StatefulWidget {
  const SplashAnimationScreen({super.key});

  @override
  State<SplashAnimationScreen> createState() => _SplashAnimationScreenState();
}

class _SplashAnimationScreenState extends State<SplashAnimationScreen> {
  static const String _localVideo = 'assets/video/Animation.mp4';

  static const Color _bgColor = Color(0xFF00A5FF);

  VideoPlayerController? _controller;

  bool _initialized = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _bgColor,
        systemNavigationBarColor: _bgColor,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    if (_initialized) return;

    try {
      _controller = VideoPlayerController.asset(
        _localVideo,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

      await _controller!.initialize();
      debugPrint('SPLASH: initialized ${_controller!.value.size}');

      await _controller!.setVolume(0); // no sound
      await _controller!.setLooping(false);
      _controller!.addListener(_videoListener);

      _initialized = true;
      if (mounted) setState(() {});

      await _controller!.play();
    } catch (e) {
      debugPrint('SPLASH ERROR: $e');
      _navigateNext();
    }
  }

  void _videoListener() {
    final value = _controller?.value;
    if (value == null || !value.isInitialized) return;

    if (!_navigated &&
        value.duration != Duration.zero &&
        value.position >= value.duration) {
      _navigateNext();
    }
  }

  Future<void> _navigateNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;

    // Hold the last frame briefly so the end isn't cut.
    await Future.delayed(const Duration(milliseconds: 500));

    final token = AppPreferences.getAccessToken();
    final bool isLoggedIn = token != null && token.isNotEmpty;

    if (!mounted) return;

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
    if (!_initialized || controller == null || !controller.value.isInitialized) {
      return const Scaffold(backgroundColor: _bgColor);
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        ),
      ),
    );
  }
}