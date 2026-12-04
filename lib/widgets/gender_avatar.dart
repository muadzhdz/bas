import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GenderAvatar extends StatelessWidget {
  final bool isFemale;
  final double size;
  final bool showBorder;
  final Color? borderColor;

  const GenderAvatar({
    super.key,
    required this.isFemale,
    this.size = 56,
    this.showBorder = true,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final List<Color> gradientColors = isFemale
        ? const [Color(0xFF9D174D), Color(0xFFDB2777)]
        : const [AppColors.navy, Color(0xFF2563EB)];

    final IconData avatarIcon = isFemale
        ? Icons.face_3_rounded
        : Icons.face_6_rounded;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: showBorder
            ? Border.all(color: borderColor ?? AppColors.gold, width: 1.8)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(avatarIcon, size: size * 0.56, color: AppColors.white),
      ),
    );
  }
}
