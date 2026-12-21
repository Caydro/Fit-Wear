import 'package:cached_network_image/cached_network_image.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Cached network image decoded at the size it is shown (saves memory), with a
/// shimmer while loading and a quiet icon if it fails.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({required this.url, super.key, this.fit = BoxFit.cover, this.decodeWidth});

  final String? url;
  final BoxFit fit;

  /// Logical width the image is drawn at; used to size the decoded bitmap.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.colors.surfaceContainerHigh,
      child: Center(child: Icon(Icons.checkroom_outlined, color: context.colors.outline)),
    );
    if (url == null) return placeholder;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      memCacheWidth: decodeWidth == null ? null : (decodeWidth! * dpr).round(),
      fadeInDuration: AppMotion.fast,
      placeholder: (_, _) => const Skeleton(child: SkeletonBox(radius: 0)),
      errorWidget: (_, _, _) => placeholder,
    );
  }
}
