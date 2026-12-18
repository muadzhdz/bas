import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Header seragam berwarna biru BAS Navy (sesuai header Info) dengan
/// aksen border emas tipis & tombol aksi glass bergaya Apple.
class AppleGlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final VoidCallback? onBack;

  const AppleGlassAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBack = true,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.canPop(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: AppColors.navy,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 60,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0x40D3A62A), width: 1.0),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                if (leading != null)
                  leading!
                else if (canPop)
                  _NavyGlassIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    size: 16.5,
                    onTap: onBack ?? () => Navigator.pop(context),
                  )
                else
                  const SizedBox(width: 36),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: AppColors.white,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB3C3DC),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (actions != null && actions!.isNotEmpty)
                  Row(mainAxisSize: MainAxisSize.min, children: actions!)
                else
                  const SizedBox(width: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavyGlassIconButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _NavyGlassIconButton({
    required this.icon,
    required this.onTap,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.18),
            width: 0.8,
          ),
        ),
        child: Icon(icon, size: size, color: AppColors.white),
      ),
    );
  }
}

/// Tombol aksi bulat untuk header biru BAS Navy.
class AppleBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? color;

  const AppleBarAction({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(left: 6),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.18),
            width: 0.8,
          ),
        ),
        child: Icon(icon, size: 18, color: color ?? AppColors.white),
      ),
    );

    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

class AppleGlassNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;

  const AppleGlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
  });
}

/// Docked white bottom navigation bar (gaya bersih klasik BAS) dengan
/// animasi sliding pill yang meluncur mulus mengikuti perpindahan tab/swipe.
class AppleGlassDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<AppleGlassNavItem> items;
  final PageController? pageController;

  const AppleGlassDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
    this.pageController,
  });

  double _currentPage() {
    if (items.isEmpty) return 0.0;
    final maxIndex = (items.length - 1).toDouble();
    final controller = pageController;
    if (controller != null &&
        controller.hasClients &&
        controller.position.hasContentDimensions) {
      return (controller.page ?? selectedIndex.toDouble()).clamp(0.0, maxIndex);
    }
    return selectedIndex.toDouble().clamp(0.0, maxIndex);
  }

  Widget _buildBar(double page) {
    const double pillWidth = 54;
    const double pillHeight = 30;
    const double topInset = 8;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotWidth = constraints.maxWidth / items.length;
              final pillLeft = (page * slotWidth) + (slotWidth - pillWidth) / 2;

              return Stack(
                children: [
                  // Smooth sliding pill indicator synchronized with tab/page motion
                  Positioned(
                    top: topInset,
                    left: pillLeft,
                    width: pillWidth,
                    height: pillHeight,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.navy.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(items.length, (i) {
                      final item = items[i];
                      final closeness = (1.0 - (page - i).abs()).clamp(
                        0.0,
                        1.0,
                      );
                      final isSelected = i == selectedIndex;
                      final activeColor = Color.lerp(
                        AppColors.muted,
                        AppColors.navy,
                        closeness,
                      )!;
                      final iconData = closeness > 0.5
                          ? item.selectedIcon
                          : item.icon;

                      return Expanded(
                        child: InkWell(
                          onTap: () {
                            if (!isSelected) {
                              HapticFeedback.selectionClick();
                              onSelected(i);
                            }
                          },
                          splashColor: AppColors.navy.withValues(alpha: 0.06),
                          highlightColor: Colors.transparent,
                          child: Padding(
                            padding: const EdgeInsets.only(top: topInset),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: pillHeight,
                                  child: Center(
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Icon(
                                          iconData,
                                          size: 22,
                                          color: activeColor,
                                        ),
                                        if (item.badgeCount > 0)
                                          Positioned(
                                            top: -4,
                                            right: -8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                    vertical: 1.5,
                                                  ),
                                              decoration: const BoxDecoration(
                                                color: AppColors.gold,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                item.badgeCount > 9
                                                    ? '9+'
                                                    : '${item.badgeCount}',
                                                style: const TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: closeness > 0.5
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: activeColor,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (pageController != null) {
      return AnimatedBuilder(
        animation: pageController!,
        builder: (context, _) => _buildBar(_currentPage()),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: selectedIndex.toDouble()),
      duration: AppMotion.medium,
      curve: AppMotion.easeOut,
      builder: (context, value, _) => _buildBar(value),
    );
  }
}
