import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';

/// Remote images share the package's default cache, never feature-owned caches.
final class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.alignment = Alignment.center,
    this.semanticLabel,
    this.placeholder,
    this.errorWidget,
    this.cacheWidth,
    this.cacheHeight,
    super.key,
  }) : assert(cacheWidth == null || cacheWidth > 0),
       assert(cacheHeight == null || cacheHeight > 0);

  final String? url;
  final double? width, height;
  final BoxFit fit;
  final BorderRadiusGeometry borderRadius;
  final Alignment alignment;
  final String? semanticLabel;
  final Widget? placeholder, errorWidget;

  /// Optional physical-pixel decode targets, not disk-cache dimensions.
  /// Otherwise derive only the width from layout/DPR to preserve source ratio.
  final int? cacheWidth, cacheHeight;

  /// For screens that reveal remote artwork together with their loaded content.
  /// Uses the same URL validation and default cache as the shared widget.
  static ImageProvider? precacheProvider(
    String? url, {
    required int cacheWidth,
  }) {
    assert(cacheWidth > 0);
    final normalized = _normalize(url);
    if (normalized == null) return null;
    return ResizeImage(
      CachedNetworkImageProvider(normalized),
      width: cacheWidth,
    );
  }

  static final _whitespace = RegExp(r'\s');

  static String? _normalize(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty || _whitespace.hasMatch(trimmed)) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    // Preserve signed/versioned query strings exactly as supplied.
    return trimmed;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : constraints.hasBoundedHeight
            ? constraints.maxHeight * 16 / 9
            : AppMetrics.touchTarget;
        final size = constraints.constrain(
          Size(
            slotWidth,
            constraints.hasTightHeight
                ? constraints.maxHeight
                : slotWidth * 9 / 16,
          ),
        );
        if (size.isEmpty) return SizedBox.fromSize(size: size);
        final colors = Theme.of(context).colorScheme;
        final placeholderColor = colors.brightness == Brightness.dark
            ? colors.surfaceContainerHigh
            : colors.surfaceContainerLow;
        final fallback =
            errorWidget ??
            ColoredBox(
              color: placeholderColor,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ),
            );
        final normalized = _normalize(url);
        final label = semanticLabel?.trim();
        final child = SizedBox.fromSize(
          size: size,
          child: ClipRRect(
            borderRadius: borderRadius,
            child: normalized == null
                ? fallback
                : CachedNetworkImage(
                    key: ValueKey(normalized),
                    imageUrl: normalized,
                    width: size.width,
                    height: size.height,
                    fit: fit,
                    alignment: alignment,
                    memCacheWidth:
                        cacheWidth ??
                        (cacheHeight == null
                            ? (size.width *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .ceil()
                            : null),
                    memCacheHeight: cacheHeight,
                    fadeInDuration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMetrics.stateChange,
                    fadeOutDuration: Duration.zero,
                    placeholder: (_, _) =>
                        placeholder ?? ColoredBox(color: placeholderColor),
                    errorWidget: (_, _, _) => fallback,
                  ),
          ),
        );
        return Semantics(
          image: label?.isNotEmpty == true,
          label: label,
          child: ExcludeSemantics(child: child),
        );
      },
    ),
  );
}
