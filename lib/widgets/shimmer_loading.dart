import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Skeleton shimmer box untuk loading state modern tanpa package eksternal.
class ShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + (t * 3.0), -0.3),
              end: Alignment(-0.5 + (t * 3.0), 0.3),
              colors: const [
                Color(0xFFE9EDF3),
                Color(0xFFF5F7FA),
                Color(0xFFE9EDF3),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Template skeleton loading untuk halaman berbasis list/kartu.
class ShimmerListPlaceholder extends StatelessWidget {
  final int itemCount;
  final double cardHeight;

  const ShimmerListPlaceholder({
    super.key,
    this.itemCount = 4,
    this.cardHeight = 96,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        const ShimmerBox(height: 112, borderRadius: 18),
        const SizedBox(height: 16),
        for (int i = 0; i < itemCount; i++) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    ShimmerBox(width: 90, height: 14, borderRadius: 6),
                    Spacer(),
                    ShimmerBox(width: 60, height: 14, borderRadius: 6),
                  ],
                ),
                const SizedBox(height: 10),
                ShimmerBox(
                  height: (cardHeight - 54).clamp(16, 80),
                  borderRadius: 10,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
