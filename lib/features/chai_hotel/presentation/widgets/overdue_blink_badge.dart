import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Pulses smoothly in bright red when a customer's Udhaar is 20+ days overdue.
class OverdueRedBlinkCard extends StatefulWidget {
  final bool isOverdue;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const OverdueRedBlinkCard({
    super.key,
    required this.isOverdue,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  State<OverdueRedBlinkCard> createState() => _OverdueRedBlinkCardState();
}

class _OverdueRedBlinkCardState extends State<OverdueRedBlinkCard> with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant OverdueRedBlinkCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOverdue != widget.isOverdue) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.isOverdue) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOverdue) {
      return Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final bg = Color.lerp(AppColors.surfaceCard, AppColors.negativeLight, t * 0.65)!;
        final border = Color.lerp(AppColors.negative.withAlpha(110), AppColors.negative, t)!;
        return Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.5 + t * 0.8),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Animated blinking red overdue warning pill shown on 20+ day unpaid Udhaar records.
class OverdueBlinkBadge extends StatefulWidget {
  final String label;

  const OverdueBlinkBadge({super.key, required this.label});

  @override
  State<OverdueBlinkBadge> createState() => _OverdueBlinkBadgeState();
}

class _OverdueBlinkBadgeState extends State<OverdueBlinkBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1.0).animate(_controller),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.negative,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
