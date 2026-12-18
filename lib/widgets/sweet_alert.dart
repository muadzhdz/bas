import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../ui/apple_components.dart';

/// Modal alert & konfirmasi bergaya Apple iOS dengan palet BAS Navy & Gold.
class SweetAlert {
  SweetAlert._();

  static Future<void> success({
    required BuildContext context,
    required String title,
    required String message,
    Duration autoCloseDuration = const Duration(milliseconds: 1800),
  }) async {
    Timer? timer;
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: AppColors.navyDark.withValues(alpha: 0.36),
      transitionDuration: AppMotion.normal,
      pageBuilder: (dialogContext, _, _) {
        timer ??= Timer(autoCloseDuration, () {
          if (dialogContext.mounted && Navigator.canPop(dialogContext)) {
            Navigator.pop(dialogContext);
          }
        });
        return _AppleAlertCard(
          icon: Icons.check_rounded,
          iconColor: AppColors.success,
          iconBg: AppColors.successSoft,
          title: title,
          message: message,
        );
      },
      transitionBuilder: (_, animation, _, child) =>
          _appleDialogTransition(animation, child),
    );
    timer?.cancel();
  }

  static Future<void> error({
    required BuildContext context,
    required String title,
    required String message,
    String buttonText = 'Mengerti',
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: AppColors.navyDark.withValues(alpha: 0.38),
      transitionDuration: AppMotion.normal,
      pageBuilder: (dialogContext, _, _) {
        return _AppleAlertCard(
          icon: Icons.priority_high_rounded,
          iconColor: AppColors.danger,
          iconBg: AppColors.dangerSoft,
          title: title,
          message: message,
          actions: [
            AppleButton(
              label: buttonText,
              style: AppleButtonStyle.filled,
              height: 44,
              capsule: true,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        );
      },
      transitionBuilder: (_, animation, _, child) =>
          _appleDialogTransition(animation, child),
    );
  }

  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Ya, Lanjutkan',
    String cancelText = 'Batal',
    bool isDestructive = true,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: AppColors.navyDark.withValues(alpha: 0.38),
      transitionDuration: AppMotion.normal,
      pageBuilder: (dialogContext, _, _) {
        return _AppleAlertCard(
          icon: isDestructive
              ? Icons.logout_rounded
              : Icons.help_outline_rounded,
          iconColor: isDestructive ? AppColors.danger : AppColors.navy,
          iconBg: isDestructive ? AppColors.dangerSoft : AppColors.navySoft,
          title: title,
          message: message,
          actions: [
            Row(
              children: [
                Expanded(
                  child: AppleButton(
                    label: cancelText,
                    style: AppleButtonStyle.tinted,
                    height: 44,
                    capsule: true,
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppleButton(
                    label: confirmText,
                    style: isDestructive
                        ? AppleButtonStyle.destructive
                        : AppleButtonStyle.filled,
                    height: 44,
                    capsule: true,
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
              ],
            ),
          ],
        );
      },
      transitionBuilder: (_, animation, _, child) =>
          _appleDialogTransition(animation, child),
    );
    return result ?? false;
  }

  static Widget _appleDialogTransition(
    Animation<double> animation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.easeOut);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}

class _AppleAlertCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String message;
  final List<Widget>? actions;

  const _AppleAlertCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.message,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyDark.withValues(alpha: 0.22),
                  blurRadius: 34,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.navyDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    fontSize: 13.5,
                    color: AppColors.muted,
                  ),
                ),
                if (actions != null && actions!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ...actions!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
