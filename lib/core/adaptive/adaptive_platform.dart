import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Platform & Responsive Breakpoint Utilities (Android M3 vs iOS HIG + Tablet)
class AdaptivePlatform {
  AdaptivePlatform._();

  static bool isApple(BuildContext context) {
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 600.0;
  }

  static ScrollPhysics scrollPhysics(BuildContext context) {
    return isApple(context)
        ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : const ClampingScrollPhysics();
  }

  static Future<void> tapFeedback(BuildContext context) {
    return isApple(context)
        ? HapticFeedback.selectionClick()
        : HapticFeedback.lightImpact();
  }

  static Future<T?> adaptivePush<T>(BuildContext context, Widget page) {
    if (isApple(context)) {
      return Navigator.of(context).push<T>(
        CupertinoPageRoute<T>(builder: (_) => page),
      );
    }
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }
}

/// Centers content cleanly on tablets & foldables while keeping full-bleed on phones.
class AdaptiveContentContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const AdaptiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 860.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
