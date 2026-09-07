import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_bloc.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_event.dart';
import 'package:housizy/features/splash/presentation/bloc/splash_video_state.dart';
import 'package:video_player/video_player.dart';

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
  static const String _localVideo = 'assets/video/splash.mp4';

  VideoPlayerController? _controller;

  AudioSession? _audioSession;

  Timer? _audioCheckTimer;

  bool _initialized = false;
  bool _navigated = false;
  bool _fallbackAudioStarted = false;

  DateTime? _lastAudibleTime;

  @override
  void initState() {
    super.initState();
    _configureAudioSession();
  }

  @override
  void dispose() {
    _audioCheckTimer?.cancel();

    _controller?.removeListener(_videoListener);
    _controller?.dispose();

    _abandonAudioFocus();

    super.dispose();
  }

  Future<void> _configureAudioSession() async {
    try {
      _audioSession = await AudioSession.instance;

      await _audioSession!.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.playback,
          avAudioSessionCategoryOptions:
              AVAudioSessionCategoryOptions.duckOthers,
          avAudioSessionMode: AVAudioSessionMode.defaultMode,
          avAudioSessionRouteSharingPolicy:
              AVAudioSessionRouteSharingPolicy.defaultPolicy,
          avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
          androidAudioAttributes: AndroidAudioAttributes(
            contentType: AndroidAudioContentType.movie,
            usage: AndroidAudioUsage.media,
          ),
          androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
          androidWillPauseWhenDucked: false,
        ),
      );

      await _requestAudioFocus();
    } catch (e) {
      debugPrint('Audio session configuration error: $e');
    }
  }

  Future<void> _requestAudioFocus() async {
    try {
      if (_audioSession == null) return;

      final success = await _audioSession!.setActive(true);

      debugPrint('Audio focus acquired: $success');
    } catch (e) {
      debugPrint('Audio focus error: $e');
    }
  }

  Future<void> _abandonAudioFocus() async {
    try {
      if (_audioSession == null) return;

      await _audioSession!.setActive(false);
    } catch (e) {
      debugPrint('Audio focus release error: $e');
    }
  }

  Future<void> _initializeVideo(String? videoUrl) async {
    if (_initialized) return;

    try {
      await _requestAudioFocus();

      if (videoUrl != null && videoUrl.isNotEmpty) {
        debugPrint('Loading API splash video: $videoUrl');

        _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      } else {
        debugPrint('Loading local splash video');

        _controller = VideoPlayerController.asset(_localVideo);
      }

      await _controller!.initialize();

      await _controller!.setLooping(false);

      _controller!.addListener(_videoListener);

      _initialized = true;

      _startAudioMonitoring();

      await _controller!.play();

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Video initialization error: $e');

      await _loadLocalVideo();
    }
  }

  Future<void> _loadLocalVideo() async {
    try {
      if (_initialized) return;

      await _requestAudioFocus();

      await _controller?.dispose();

      _controller = VideoPlayerController.asset(_localVideo);

      await _controller!.initialize();

      await _controller!.setLooping(false);

      _controller!.addListener(_videoListener);

      _initialized = true;

      _startAudioMonitoring();

      await _controller!.play();

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Local video error: $e');

      _navigateNext();
    }
  }

  void _videoListener() {
    final controller = _controller;

    if (controller == null) return;

    final value = controller.value;

    if (!value.isInitialized) return;

    // Video completed.
    if (!_navigated &&
        value.duration != Duration.zero &&
        value.position >= value.duration) {
      _navigateNext();
    }
  }

  void _startAudioMonitoring() {
    _audioCheckTimer?.cancel();

    _lastAudibleTime = DateTime.now();

    _audioCheckTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _checkVideoAudio();
    });
  }

  void _checkVideoAudio() {
    if (!mounted || _navigated) return;

    final controller = _controller;

    if (controller == null) return;

    final value = controller.value;

    if (!value.isInitialized || !value.isPlaying) {
      return;
    }

    if (value.isPlaying) {
      _lastAudibleTime = DateTime.now();
    }

    final silentDuration = DateTime.now().difference(
      _lastAudibleTime ?? DateTime.now(),
    );

    if (silentDuration >= const Duration(seconds: 5) &&
        !_fallbackAudioStarted) {
      _playFallbackAudio();
    }
  }

  Future<void> _playFallbackAudio() async {
    if (_fallbackAudioStarted) return;

    _fallbackAudioStarted = true;

    debugPrint(
      'No splash audio detected for 5 seconds. '
      'Starting fallback local audio.',
    );
  }

  Future<void> _navigateNext() async {
    if (_navigated || !mounted) return;

    _navigated = true;

    _audioCheckTimer?.cancel();

    await _abandonAudioFocus();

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

        final controller = _controller;

        if (controller == null || !controller.value.isInitialized) {
          return const Scaffold(backgroundColor: Colors.black);
        }

        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
