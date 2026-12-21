import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Round profile photo with an initial-letter fallback.
class Avatar extends StatelessWidget {
  const Avatar({required this.size, super.key, this.url, this.name});

  final double size;
  final String? url;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initial = (name?.trim().isNotEmpty ?? false)
        ? name!.trim().characters.first.toUpperCase()
        : null;
    final fallback = Container(
      color: colors.primaryContainer,
      alignment: Alignment.center,
      child: initial == null
          ? Icon(Icons.person_rounded, size: size * 0.55, color: colors.onPrimaryContainer)
          : Text(
              initial,
              style: context.textStyles.headlineSmall?.copyWith(
                color: colors.onPrimaryContainer,
                fontSize: size * 0.42,
              ),
            ),
    );
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: url == null
              ? fallback
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}
