import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_event.dart';
import 'package:video_player/video_player.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_bloc.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_state.dart';

class SplashAnimationScreen extends StatelessWidget {
  const SplashAnimationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashVideoBloc>()..add(LoadSplashVideo()),
      child: const _SplashVideoView(),
    );
  }
}

class _SplashVideoView extends StatefulWidget {
  const _SplashVideoView();

  @override
  State<_SplashVideoView> createState() => _SplashVideoViewState();
}

class _SplashVideoViewState extends State<_SplashVideoView> {
  VideoPlayerController? _controller;

  bool _initialized = false;
  bool _navigated = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo(String? videoUrl) async {
    if (_initialized) return;

    try {
      if (videoUrl != null && videoUrl.isNotEmpty) {
        _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      } else {
        _controller = VideoPlayerController.asset("assets/video/splash.mp4");
      }

      await _controller!.initialize();

      _controller!
        ..setLooping(false)
        ..play();

      _controller!.addListener(() {
        final value = _controller!.value;

        if (!_navigated &&
            value.isInitialized &&
            value.position >= value.duration &&
            value.duration != Duration.zero) {
          _navigateNext();
        }
      });

      _initialized = true;

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Video Error : $e");

      _controller = VideoPlayerController.asset("assets/video/splash.mp4");

      await _controller!.initialize();

      _controller!
        ..setLooping(false)
        ..play();

      _controller!.addListener(() {
        final value = _controller!.value;

        if (!_navigated &&
            value.isInitialized &&
            value.position >= value.duration &&
            value.duration != Duration.zero) {
          _navigateNext();
        }
      });

      _initialized = true;

      if (mounted) {
        setState(() {});
      }
    }
  }

  void _navigateNext() {
    if (_navigated || !mounted) return;

    _navigated = true;

    final token = AppPreferences.getAccessToken();

    final bool isLoggedIn = (token != null);

    if (isLoggedIn) {
      context.go(AppRoutes.dashboard, extra: 0);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SplashVideoBloc, SplashVideoState>(
      listener: (context, state) {
        if (state.video != null) {
          _initializeVideo(state.video!.videoUrl);
        }

        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          _initializeVideo(null);
        }
      },
      builder: (context, state) {
        if (state.loading || !_initialized) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
