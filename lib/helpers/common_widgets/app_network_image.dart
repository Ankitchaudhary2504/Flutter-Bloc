import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../app_colors/app_colors.dart';

/// Standardised [CachedNetworkImage] wrapper used everywhere an image is loaded
/// from the network.
///
/// - Shows a grey placeholder while loading.
/// - Falls back to a grey container with a gallery icon on error or empty URL.
/// - Pass [height] / [width] to constrain dimensions; omit to let the parent
///   control sizing (e.g. inside a Stack with [StackFit.expand]).
class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double iconSize;

  /// Optional tap handler. When provided the image is wrapped in a
  /// [GestureDetector]. Pass a callback that opens [AppImageViewer] for
  /// full-screen viewing, or any other tap behaviour.
  final VoidCallback? onTap;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.iconSize = 36,
    this.onTap,
  });

  Widget _fallback() {
    return Container(
      height: height,
      width: width,
      color: AppColors.greyShade200,
      child: Center(
        child: Icon(Iconsax.gallery, size: iconSize, color: AppColors.greyShade400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _fallback();

    final image = CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width ?? double.infinity,
      fit: fit,
      placeholder: (context, url) => Container(
        height: height,
        width: width,
        color: AppColors.greyShade200,
      ),
      errorWidget: (context, url, error) => _fallback(),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: image,
      );
    }
    return image;
  }
}
