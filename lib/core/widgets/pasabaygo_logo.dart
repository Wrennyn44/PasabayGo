import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Clean brand mark for PASABAYGO used on Splash and Authentication screens.
class PasabayGoLogo extends StatelessWidget {
  const PasabayGoLogo({
    super.key,
    this.size = 76,
    this.lightMode = false,
    this.showTitle = true,
  });

  final double size;
  final bool lightMode;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final badgeBg = lightMode ? Colors.white : AppColors.primaryPurple;
    final titleColor = lightMode ? Colors.white : AppColors.primaryText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(
                  alpha: lightMode ? 0.15 : 0.25,
                ),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.28),
            child: Image.asset(
              'assets/pasabaygo_logo.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: titleColor,
              ),
              children: const [
                TextSpan(text: 'PASABAY'),
                TextSpan(
                  text: 'GO',
                  style: TextStyle(color: AppColors.accentOrange),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: lightMode
                  ? Colors.white.withValues(alpha: 0.88)
                  : AppColors.secondaryText,
            ),
          ),
        ],
      ],
    );
  }
}
