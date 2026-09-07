import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class AppCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    Widget image;

    if (imageUrl.trim().isEmpty) {
      image = errorWidget ?? _defaultError(context);
    } else {
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        height: height,
        width: width,
        fit: fit,
        placeholder: (_, __) => SizedBox(
          height: height,
          width: width,
          child: Container(
            color: context.appTheme.primaryContainer,
            alignment: Alignment.center,
            child: SizedBox(
              width: context.wp(6),
              height: context.wp(6),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation(context.appTheme.primary),
              ),
            ),
          ),
        ),
        errorWidget: (_, __, ___) =>
            errorWidget ??
            SizedBox(
              height: height,
              width: width,
              child: _defaultError(context),
            ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _defaultError(BuildContext context) {
    return Container(
      color: context.appTheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: context.appTheme.icon,
        size: context.sp(30),
      ),
    );
  }
}
