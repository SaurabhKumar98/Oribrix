import 'package:flutter/material.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class HomeTone {
  final Color start;
  final Color end;

  const HomeTone({required this.start, required this.end});

  static final ValueNotifier<HomeTone?> notifier = ValueNotifier<HomeTone?>(
    null,
  );

  factory HomeTone.fallback(Color base) {
    return HomeTone(start: base, end: Color.lerp(base, Colors.black, 0.4)!);
  }

  static HomeTone lerp(HomeTone a, HomeTone b, double t) {
    return HomeTone(
      start: Color.lerp(a.start, b.start, t)!,
      end: Color.lerp(a.end, b.end, t)!,
    );
  }

  /// Softer tint than before (0.22 -> 0.12) so the background is not so blue.
  Color tint(Color background, {double strength = 0.12}) {
    return Color.alphaBlend(start.withValues(alpha: strength), background);
  }

  @override
  bool operator ==(Object other) =>
      other is HomeTone && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

class _HomeToneTween extends Tween<HomeTone> {
  _HomeToneTween({super.begin, super.end});

  @override
  HomeTone lerp(double t) => HomeTone.lerp(begin ?? end!, end!, t);
}

class HomeToneBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, HomeTone tone) builder;

  const HomeToneBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    // Fallback is purple instead of the primary blue.
    final fallback = HomeTone.fallback(context.appTheme.purple);

    return ValueListenableBuilder<HomeTone?>(
      valueListenable: HomeTone.notifier,
      builder: (context, tone, _) {
        return TweenAnimationBuilder<HomeTone>(
          tween: _HomeToneTween(end: tone ?? fallback),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          builder: (context, value, _) => builder(context, value),
        );
      },
    );
  }
}