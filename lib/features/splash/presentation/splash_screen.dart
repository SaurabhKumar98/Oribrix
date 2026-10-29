import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:housizy/core/router/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  static const Color _background = Color(0xFF00A3FF);


  static const double _edgeCropScale = 1.08;

  late final VideoPlayerController _controller;
  Timer? _fallbackTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/video/Animation.mp4',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      await _controller.setLooping(false);
      await _controller.setVolume(0);
      _controller.addListener(_onVideoUpdate);
      setState(() {});
      await _controller.play();
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer(
        _controller.value.duration + const Duration(seconds: 2),
        _goNext,
      );
    } catch (_) {
      _goNext();
    }
  }

  void _onVideoUpdate() {
    final value = _controller.value;
    if (value.hasError) {
      _goNext();
      return;
    }
    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _goNext();
    }
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.go(AppRoutes.dashboard, extra: 0);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeListener(_onVideoUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: ColoredBox(
        color: _background,
        child: SizedBox.expand(
          child: _controller.value.isInitialized
              ? ClipRect(
                  child: Transform.scale(
                    scale: _edgeCropScale,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: _controller.value.size.width,
                        height: _controller.value.size.height,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}