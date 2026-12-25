import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../common/generated/colors.gen.dart';

class AppImageNetworkWidget extends StatelessWidget {
  final String? imageUrl;
  final double aspectRatio;
  final double borderRadius;
  final BoxFit boxFit;
  final bool useAspectRatio;

  const AppImageNetworkWidget({
    super.key,
    this.imageUrl,
    this.aspectRatio = 16 / 9,
    this.borderRadius = 16.0,
    this.boxFit = BoxFit.cover,
    this.useAspectRatio = true,
  });

  @override
  Widget build(BuildContext context) {
    bool isValidUrl =
        imageUrl != null &&
        imageUrl!.isNotEmpty &&
        imageUrl!.startsWith('http');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget imageWidget = isValidUrl
        ? CachedNetworkImage(
            key: ValueKey(imageUrl),
            fit: boxFit,
            imageUrl: imageUrl!,
            cacheKey: imageUrl,
            fadeInDuration: const Duration(milliseconds: 200),
            fadeOutDuration: const Duration(milliseconds: 100),
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: isDark ? ColorName.backgroundDark : Colors.grey[300]!,
              highlightColor: isDark
                  ? ColorName.textBodyDark.withValues(alpha: 0.1)
                  : Colors.grey[100]!,
              child: Container(
                color: isDark
                    ? ColorName.backgroundDark
                    : ColorName.backgroundLight,
              ),
            ),
            errorWidget: (context, url, error) =>
                const Icon(Icons.image_not_supported),
          )
        : const Icon(Icons.image_not_supported);

    return GestureDetector(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: useAspectRatio
            ? AspectRatio(aspectRatio: aspectRatio, child: imageWidget)
            : imageWidget,
      ),
    );
  }
}
