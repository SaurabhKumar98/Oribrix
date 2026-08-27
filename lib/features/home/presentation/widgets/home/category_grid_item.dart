import 'package:flutter/widgets.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_shop_by_categories.dart';

class CategoryGridItem extends StatefulWidget {
  const CategoryGridItem({required this.category, required this.onTap});

  final HomeCategory category;
  final VoidCallback onTap;

  @override
  State<CategoryGridItem> createState() => _CategoryGridItemState();
}

class _CategoryGridItemState extends State<CategoryGridItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _isPressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _isPressed = false;
          });

          widget.onTap();
        },
        onTapCancel: () {
          setState(() {
            _isPressed = false;
          });
        },
        child: shopByCategory(context, widget.category),
      ),
    );
  }
}
