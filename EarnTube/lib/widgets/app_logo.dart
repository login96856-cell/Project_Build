// dart, flutter, lib/widgets/app_logo.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double width;

  const AppLogo({super.key, this.width = 220});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_wordmark.png',
      width: width,
      fit: BoxFit.contain,
      semanticLabel: 'EarnTube',
    );
  }
}

/// Cropped app icon used in the Home, Earn, and You headers.
class EarnTubeMark extends StatelessWidget {
  final double size;
  const EarnTubeMark({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.27),
      child: Transform.scale(
        scale: 1.12,
        child: Image.asset(
          'assets/images/icon_square.png',
          width: size,
          height: size,
          cacheWidth: (size * 4).round(),
          cacheHeight: (size * 4).round(),
          fit: BoxFit.cover,
          semanticLabel: 'EarnTube',
        ),
      ),
    );
  }
}

/// Two-tone "EarnTube" wordmark text, as used beside [EarnTubeMark].
class EarnTubeWordmark extends StatelessWidget {
  final double fontSize;
  const EarnTubeWordmark({super.key, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        children: [
          TextSpan(text: 'Earn', style: TextStyle(color: EarnTubeBrand.orange)),
          TextSpan(text: 'Tube', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? EarnTubeBrand.redDark : EarnTubeBrand.red)),
        ],
      ),
    );
  }
}
