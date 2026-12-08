import 'package:flutter/services.dart';

/// Native Share & WhatsApp Launcher with clean Clipboard fallback.
/// Designed by Ali & implemented by Hammad so tests and devices without WhatsApp never crash.
class ShareService {
  ShareService._();

  static const MethodChannel _channel = MethodChannel('bachat_app/share');

  /// Converts a Pakistani mobile `03XXXXXXXXX` into international `923XXXXXXXXX` format for wa.me links.
  static String normalizePakistanWhatsAppPhone(String? rawPhone) {
    if (rawPhone == null) return '';
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('03') && digits.length == 11) {
      return '92${digits.substring(1)}';
    }
    if (digits.startsWith('923') && digits.length == 12) {
      return digits;
    }
    return digits;
  }

  /// Attempts to launch WhatsApp with pre-filled message; falls back to copying text to Clipboard.
  static Future<bool> sendViaWhatsApp({
    required String text,
    String? phone,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    final normalizedPhone = normalizePakistanWhatsAppPhone(phone);
    try {
      final launched = await _channel.invokeMethod<bool>('openWhatsApp', {
        'phone': normalizedPhone,
        'text': text,
      });
      return launched ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Attempts to open the system Share Sheet with text; also copies text to Clipboard as backup.
  static Future<bool> shareText({
    required String text,
    String title = 'Statement',
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    try {
      final launched = await _channel.invokeMethod<bool>('shareText', {
        'title': title,
        'text': text,
      });
      return launched ?? false;
    } catch (_) {
      return false;
    }
  }
}
