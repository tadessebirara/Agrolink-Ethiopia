// Agricultural Image Widget
// Handles loading, caching, placeholders, and fallbacks for network images

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';


class AgriImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final int? memCacheWidth;
  final int? memCacheHeight;

  const AgriImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.fadeOutDuration = const Duration(milliseconds: 100),
    this.memCacheWidth,
    this.memCacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fadeInDuration: fadeInDuration,
      fadeOutDuration: fadeOutDuration,
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(),
      errorWidget: (context, url, error) => errorWidget ?? _defaultErrorWidget(),
    );

    if (borderRadius != null) {
      image = ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    return image;
  }

  Widget _defaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE7F5E9),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(Color(0xFF23834A)),
        ),
      ),
    );
  }

  Widget _defaultErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE7F5E9),
      child: const Icon(
        Icons.agriculture_outlined,
        size: 36,
        color: Color(0xFF23834A),
      ),
    );
  }
}

// Specialized image widgets for common use cases

class AgriProductImage extends StatelessWidget {
  final String imageUrl;
  final double size;
  final BorderRadius borderRadius;

  const AgriProductImage({
    super.key,
    required this.imageUrl,
    this.size = 88,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  Widget build(BuildContext context) {
    return AgriImage(
      imageUrl: imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      borderRadius: borderRadius,
      memCacheWidth: (size * 2).round(),
      memCacheHeight: (size * 2).round(),
    );
  }
}

class AgriBackgroundImage extends StatelessWidget {
  final String imageUrl;
  final Widget child;
  final BoxFit fit;
  final ColorFilter? colorFilter;
  final double? height;

  const AgriBackgroundImage({
    super.key,
    required this.imageUrl,
    required this.child,
    this.fit = BoxFit.cover,
    this.colorFilter,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      fit: StackFit.expand,
      children: [
        AgriImage(
          imageUrl: imageUrl,
          fit: fit,
        ),
        if (colorFilter != null)
          IgnorePointer(
            child: ColoredBox(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      Colors.black.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),
        child,
      ],
    );

    if (height != null) {
      return SizedBox(height: height, child: content);
    }
    return content;
  }
}

class AgriHeroImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final BorderRadius? borderRadius;
  final Widget? overlay;

  const AgriHeroImage({
    super.key,
    required this.imageUrl,
    this.height = 200,
    this.borderRadius,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    return AgriImage(
      imageUrl: imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      borderRadius: borderRadius,
      memCacheHeight: (height * 2).round(),
    );
  }
}

class AgriAvatarImage extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final BorderRadius borderRadius;

  const AgriAvatarImage({
    super.key,
    required this.imageUrl,
    this.radius = 32,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
  });

  @override
  Widget build(BuildContext context) {
    return AgriImage(
      imageUrl: imageUrl,
      width: radius * 2,
      height: radius * 2,
      fit: BoxFit.cover,
      borderRadius: borderRadius,
      memCacheWidth: (radius * 4).round(),
      memCacheHeight: (radius * 4).round(),
    );
  }
}

class AgriCategoryImage extends StatelessWidget {
  final String imageUrl;
  final String label;
  final double height;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  const AgriCategoryImage({
    super.key,
    required this.imageUrl,
    required this.label,
    this.height = 120,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: const Color(0xFFE4EAE5)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AgriImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                borderRadius: borderRadius,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.8),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AgriEmptyStateImage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double imageSize;

  const AgriEmptyStateImage({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.imageSize = 160,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AgriImage(
              imageUrl: imageUrl,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(20),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1B3325),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF68776D),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}