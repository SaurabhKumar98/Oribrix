import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/constants/app_colors.dart';

class WhyChooseUs extends StatefulWidget {
  const WhyChooseUs({super.key});

  @override
  State<WhyChooseUs> createState() => _WhyChooseUsState();
}

class _WhyChooseUsState extends State<WhyChooseUs> {
  static const List<(IconData, String, Color)> _items = [
    (Icons.verified_user_outlined, '100% Genuine\nProducts', AppColors.success),
    (Icons.percent_rounded, 'Best Market\nPrices', AppColors.accentOrange),
    (Icons.grid_view_rounded, 'Wide Product\nRange', AppColors.purple),
    (
      Icons.local_shipping_outlined,
      'Fast & Reliable\nDelivery',
      AppColors.accentSky,
    ),
  ];

  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _activeDot {
    if (!_controller.hasClients) return 0;
    final position = _controller.position;
    if (!position.hasContentDimensions) return 0;
    final max = position.maxScrollExtent;
    if (max <= 0) return 0;
    return _controller.offset / max > 0.5 ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final cardWidth = context.wp(27);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
          child: Row(
            children: [
              Container(
                width: 4,
                height: context.sp(20),
                decoration: BoxDecoration(
                  color: theme.purple,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: context.wp(2)),
              Text(
                'Why Choose Us?',
                style: TextStyle(
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SizedBox(
          height: context.hp(14.5),
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3.5),
              vertical: 4,
            ),
            itemCount: _items.length,
            separatorBuilder: (_, __) => SizedBox(width: context.wp(2.5)),
            itemBuilder: (context, i) {
              final item = _items[i];
              final color = item.$3;

              return Container(
                width: cardWidth,
                padding: EdgeInsets.symmetric(horizontal: context.wp(1.5)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.14),
                      color.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(context.radius(20)),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: context.wp(11),
                      height: context.wp(11),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item.$1, size: context.sp(22), color: color),
                    ),
                    SizedBox(height: context.hp(0.9)),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(9.5),
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: theme.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: context.hp(0.8)),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final active = _activeDot;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (i) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == active ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i == active
                        ? theme.purple
                        : theme.border.withValues(alpha: 0.8),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}