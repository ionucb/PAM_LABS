import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Imagine din retea cu placeholder la incarcare si la eroare.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final Widget image = url.isEmpty
        ? _placeholder(loading: false)
        : Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : _placeholder(loading: true),
            errorBuilder: (context, error, stackTrace) =>
                _placeholder(loading: false),
          );

    final radius = borderRadius;
    return radius == null
        ? image
        : ClipRRect(borderRadius: radius, child: image);
  }

  Widget _placeholder({required bool loading}) {
    return SizedBox(
      width: width,
      height: height,
      child: ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: loading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.image_not_supported_outlined,
                  color: AppColors.grey),
        ),
      ),
    );
  }
}
