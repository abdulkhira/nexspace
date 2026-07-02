import 'package:flutter/material.dart';
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/core/app_design_system.dart';

/// Circular avatar widget — powered by GlideCircle.
/// Drops in as a replacement for the old CachedNetworkImage + CircularProfileAvatar stack.
/// Shows shimmer while loading, falls back to initials on error or empty URL.
class CustomRoundedImage extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final double borderWidth;
  final Color borderColor;
  final bool showUserChar;
  final String userChar;
  final String userName;
  final Color? backgroundColor;
  final bool isFromMap;

  const CustomRoundedImage({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.borderWidth = 0,
    this.borderColor = Colors.transparent,
    this.showUserChar = false,
    this.userChar = '',
    this.backgroundColor,
    required this.userName,
    this.isFromMap = false,
  });

  @override
  Widget build(BuildContext context) {
    final cleanName = (userName == 'null' || userName.isEmpty) ? '' : userName;
    final cleanUrl = (imageUrl == 'null' ||
            imageUrl.isEmpty ||
            imageUrl.contains('profile_pic.jpeg'))
        ? ''
        : imageUrl;

    return GlideCircle(
      imageUrl: cleanUrl,
      radius: radius,
      name: cleanName,
      borderWidth: borderWidth,
      borderColor: borderColor,
      initialsBackgroundColor: backgroundColor ?? const Color(0xFFD9D9D9),
      initialsTextColor: LColors.teal,
      shimmerBaseColor: const Color(0xFFE0E0E0),
      shimmerHighlightColor: const Color(0xFFF5F5F5),
    );
  }
}

/// Rectangular image widget — powered by GlideImage.
/// Supports network URLs, asset paths, SVGs, and file paths automatically.
class CustomImageView extends StatelessWidget {
  final String imageUrl;
  final double borderWidth;
  final Color borderColor;
  final bool showUserChar;
  final String userChar;
  final double? height;
  final double? width;
  final BoxFit? fit;

  const CustomImageView(
    this.imageUrl, {
    super.key,
    this.borderWidth = 0,
    this.borderColor = Colors.black38,
    this.showUserChar = false,
    this.userChar = '',
    this.height,
    this.width,
    this.fit,
  });

  @override
  Widget build(BuildContext context) {
    if (showUserChar) {
      return Center(
        child: Text(
          userChar,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: LColors.teal,
          ),
        ),
      );
    }

    return GlideImage(
      imageUrl,
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      shimmerBaseColor: const Color(0xFFE0E0E0),
      shimmerHighlightColor: const Color(0xFFF5F5F5),
      errorWidget: SizedBox(
        height: height,
        width: width,
        child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
      ),
    );
  }
}
