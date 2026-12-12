import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Disk-cached network image tailored for Supabase Storage signed URLs.
///
/// Uses the URL path (without the rotating `?token=` query parameter) as the
/// cache key so re-signed URLs for the same image still hit the local disk
/// cache.
class EditorialNetworkImage extends StatelessWidget {
  const EditorialNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.placeholder,
    this.errorWidget,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final Widget? placeholder;
  final Widget? errorWidget;

  static String? _stableCacheKey(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.path.isEmpty) return rawUrl;
    return uri.path;
  }

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      cacheKey: _stableCacheKey(url),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: placeholder != null ? (_, _) => placeholder! : null,
      errorWidget: errorWidget != null ? (_, _, _) => errorWidget! : null,
    );
  }
}
