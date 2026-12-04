import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

enum AppleToastTone { info, success, error }

/// Notifikasi floating capsule di bagian bawah layar (di atas bottom nav,
/// tidak menghalangi header) dengan desain Apple frosted glass & palet BAS.
class AppleToast {
  AppleToast._();

  static OverlayEntry? _activeEntry;
  static Timer? _timer;

  static void show(
    BuildContext context, {
    required String title,
    String? description,
    AppleToastTone tone = AppleToastTone.info,
    Duration duration = const Duration(milliseconds: 2200),
  }) {
    dismiss();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    if (tone == AppleToastTone.success) {
      HapticFeedback.lightImpact();
    } else if (tone == AppleToastTone.error) {
      HapticFeedback.mediumImpact();
    }

    final entry = OverlayEntry(
      builder: (ctx) => _AppleToastPill(
        title: title,
        description: description,
        tone: tone,
        onDismiss: dismiss,
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    _timer = Timer(duration, dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}

class _AppleToastPill extends StatefulWidget {
  final String title;
  final String? description;
  final AppleToastTone tone;
  final VoidCallback onDismiss;

  const _AppleToastPill({
    required this.title,
    this.description,
    required this.tone,
    required this.onDismiss,
  });

  @override
  State<_AppleToastPill> createState() => _AppleToastPillState();
}

class _AppleToastPillState extends State<_AppleToastPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.normal)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomOffset = MediaQuery.of(context).padding.bottom + 88;
    final (IconData icon, Color iconCol, Color iconBg) = switch (widget.tone) {
      AppleToastTone.success => (
        Icons.check_circle_rounded,
        AppColors.success,
        AppColors.successSoft,
      ),
      AppleToastTone.error => (
        Icons.error_rounded,
        AppColors.danger,
        AppColors.dangerSoft,
      ),
      AppleToastTone.info => (
        Icons.info_rounded,
        AppColors.navy,
        AppColors.navySoft,
      ),
    };

    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );

    return Positioned(
      bottom: bottomOffset,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Dismissible(
          key: ValueKey(
            '${widget.title}_${DateTime.now().microsecondsSinceEpoch}',
          ),
          direction: DismissDirection.down,
          onDismissed: (_) => widget.onDismiss(),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.35),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.navy.withValues(alpha: 0.14),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: 0.16),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: iconBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 17, color: iconCol),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.15,
                                    color: AppColors.navyDark,
                                  ),
                                ),
                                if (widget.description != null &&
                                    widget.description!.isNotEmpty) ...[
                                  const SizedBox(height: 1),
                                  Text(
                                    widget.description!,
                                    style: AppText.caption,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
