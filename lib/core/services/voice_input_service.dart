import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../adaptive/adaptive_platform.dart';
import '../localization/app_language_provider.dart';
import '../localization/app_strings.dart';
import '../localization/bilingual_translator.dart';
import '../theme/app_colors.dart';

/// Native Zero-Bloat Voice-to-Text Helper using Android RecognizerIntent / iOS Speech.
class VoiceInputService {
  VoiceInputService._();

  static const MethodChannel _channel = MethodChannel('bachat_app/speech');

  /// Optional test override for headless widget/unit tests.
  static Future<String?> Function(String localeTag, String prompt)? testHandler;

  static Future<String?> listenOnce({
    required AppLanguage lang,
    required String prompt,
  }) async {
    final localeTag = lang == AppLanguage.urdu ? 'ur-PK' : 'en-US';
    String? rawResult;
    if (testHandler != null) {
      rawResult = await testHandler!(localeTag, prompt);
    } else {
      try {
        rawResult = await _channel.invokeMethod<String>('listenOnce', {
          'locale': localeTag,
          'prompt': prompt,
        });
      } on PlatformException {
        rethrow;
      } on MissingPluginException {
        return null;
      }
    }

    final trimmed = rawResult?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    // If Urdu mode is active and the device's voice recognizer returned Latin/English text,
    // automatically transliterate into Urdu script so Urdu fields never stay stuck in English.
    if (lang == AppLanguage.urdu && !BilingualTranslator.hasUrduScript(trimmed)) {
      return BilingualTranslator.toUrdu(trimmed);
    }
    return trimmed;
  }
}

AppLanguage _resolveAppLang(BuildContext context) {
  try {
    return context.read<AppLanguageProvider>().currentLanguage;
  } catch (_) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? AppLanguage.english
        : AppLanguage.urdu;
  }
}

/// Reusable Mic Suffix Button (+ optional inline Urdu script converter/keypad when Urdu mode is active).
class VoiceMicSuffixButton extends StatefulWidget {
  final TextEditingController controller;
  final String? prompt;
  final VoidCallback? onRecognized;
  final bool showUrduHelper;

  const VoiceMicSuffixButton({
    super.key,
    required this.controller,
    this.prompt,
    this.onRecognized,
    this.showUrduHelper = true,
  });

  @override
  State<VoiceMicSuffixButton> createState() => _VoiceMicSuffixButtonState();
}

class _VoiceMicSuffixButtonState extends State<VoiceMicSuffixButton> {
  bool _isListening = false;

  Future<void> _startListening() async {
    if (_isListening) return;
    AdaptivePlatform.tapFeedback(context);
    final lang = _resolveAppLang(context);

    setState(() => _isListening = true);
    try {
      final text = await VoiceInputService.listenOnce(
        lang: lang,
        prompt: widget.prompt ?? AppStrings.speakHintLabel(lang),
      );
      if (text != null && mounted) {
        widget.controller.text = text;
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: text.length),
        );
        widget.onRecognized?.call();
      }
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.speechUnavailableMsg(lang)),
            backgroundColor: AppColors.warmAmber,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _openUrduKeyboardOrConvert(AppLanguage lang) {
    final current = widget.controller.text.trim();
    if (current.isNotEmpty && !BilingualTranslator.hasUrduScript(current)) {
      final converted = BilingualTranslator.toUrdu(current);
      widget.controller.text = converted;
      widget.controller.selection = TextSelection.fromPosition(
        TextPosition(offset: converted.length),
      );
      widget.onRecognized?.call();
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => _UrduMiniKeypadSheet(
        controller: widget.controller,
        lang: lang,
        onChanged: widget.onRecognized,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = _resolveAppLang(context);
    final isUrdu = lang == AppLanguage.urdu;

    if (!widget.showUrduHelper || !isUrdu) {
      return IconButton(
        tooltip: AppStrings.speakHintLabel(lang),
        onPressed: _isListening ? null : _startListening,
        icon: Icon(
          _isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
          color: _isListening ? AppColors.negative : AppColors.primary,
          size: 20,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _openUrduKeyboardOrConvert(lang),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'اردو',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: AppStrings.speakHintLabel(lang),
          onPressed: _isListening ? null : _startListening,
          icon: Icon(
            _isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
            color: _isListening ? AppColors.negative : AppColors.primary,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _UrduMiniKeypadSheet extends StatelessWidget {
  final TextEditingController controller;
  final AppLanguage lang;
  final VoidCallback? onChanged;

  const _UrduMiniKeypadSheet({
    required this.controller,
    required this.lang,
    this.onChanged,
  });

  static const List<String> _urduKeys = [
    'ا', 'آ', 'ب', 'پ', 'ت', 'ٹ', 'ث', 'ج', 'چ', 'ح', 'خ', 'د', 'ڈ',
    'ذ', 'ر', 'ڑ', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف',
    'ق', 'ک', 'گ', 'ل', 'م', 'ن', 'ں', 'و', 'ہ', 'ھ', 'ی', 'ے',
  ];

  void _insertChar(String ch) {
    final text = controller.text;
    final sel = controller.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final updated = text.replaceRange(start, end, ch);
    controller.text = updated;
    controller.selection = TextSelection.collapsed(offset: start + ch.length);
    onChanged?.call();
  }

  void _backspace() {
    final text = controller.text;
    if (text.isEmpty) return;
    controller.text = text.substring(0, text.length - 1);
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.urduKeyboardTitle(lang),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppStrings.ok(lang)),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                ..._urduKeys.map(
                  (k) => InkWell(
                    onTap: () => _insertChar(k),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 34,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Text(k, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                ActionChip(
                  label: const Text('Space'),
                  onPressed: () => _insertChar(' '),
                ),
                ActionChip(
                  avatar: const Icon(Icons.backspace_outlined, size: 16),
                  label: const Text('⌫'),
                  onPressed: _backspace,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
