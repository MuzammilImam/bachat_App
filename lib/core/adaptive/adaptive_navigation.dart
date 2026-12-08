import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'adaptive_platform.dart';

/// Pushes a full-screen route using native iOS swipe-back transition on Apple
/// devices and Material 3 transition on Android.
Future<T?> adaptivePush<T>(BuildContext context, Widget page) {
  if (AdaptivePlatform.isApple(context)) {
    return Navigator.push<T>(
      context,
      CupertinoPageRoute<T>(builder: (_) => page),
    );
  }
  return Navigator.push<T>(
    context,
    MaterialPageRoute<T>(builder: (_) => page),
  );
}

/// Platform-native loading spinner (CupertinoActivityIndicator on iOS, CircularProgressIndicator on Android).
class AdaptiveProgressIndicator extends StatelessWidget {
  final Color? color;
  final double size;

  const AdaptiveProgressIndicator({
    super.key,
    this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    if (AdaptivePlatform.isApple(context)) {
      return CupertinoActivityIndicator(
        radius: size / 2,
        color: color ?? AppColors.primary,
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: color ?? AppColors.primary,
      ),
    );
  }
}

/// Platform-native confirmation dialog (CupertinoAlertDialog on iOS, AlertDialog on Android).
Future<bool?> adaptiveConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = false,
}) {
  if (AdaptivePlatform.isApple(context)) {
    return showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: isDestructive,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDestructive ? AppColors.negative : AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
