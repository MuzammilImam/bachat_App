import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../typography/app_fonts.dart';

/// Supported application languages
enum AppLanguage {
  urdu,
  english,
}

/// Central Language & Localization State Provider
class AppLanguageProvider extends ChangeNotifier {
  static const String _prefKey = 'selected_language';

  Locale _locale = const Locale('ur');
  Locale get locale => _locale;

  AppLanguage _currentLanguage = AppLanguage.urdu;
  AppLanguage get currentLanguage => _currentLanguage;

  bool _isLanguageSelected = false;
  bool get isLanguageSelected => _isLanguageSelected;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool get isUrdu => _currentLanguage == AppLanguage.urdu;
  bool get isEnglish => _currentLanguage == AppLanguage.english;

  TextDirection get textDirection =>
      isUrdu ? TextDirection.rtl : TextDirection.ltr;

  AppLanguageProvider() {
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLang = prefs.getString(_prefKey);

      if (savedLang != null) {
        _isLanguageSelected = true;
        if (savedLang == 'en') {
          _currentLanguage = AppLanguage.english;
          _locale = const Locale('en');
          AppFonts.isUrdu = false;
        } else {
          _currentLanguage = AppLanguage.urdu;
          _locale = const Locale('ur');
          AppFonts.isUrdu = true;
        }
      } else {
        _isLanguageSelected = false;
        // Default to Urdu for initial presentation until user chooses
        _currentLanguage = AppLanguage.urdu;
        _locale = const Locale('ur');
        AppFonts.isUrdu = true;
      }
    } catch (_) {
      _isLanguageSelected = false;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Change language and persist preference
  Future<void> setLanguage(AppLanguage language) async {
    _currentLanguage = language;
    _locale = language == AppLanguage.english
        ? const Locale('en')
        : const Locale('ur');
    AppFonts.isUrdu = language == AppLanguage.urdu;
    _isLanguageSelected = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, language == AppLanguage.english ? 'en' : 'ur');
    } catch (_) {}
  }

  /// Quick 1-tap toggle between Urdu and English
  Future<void> toggleLanguage() async {
    if (isUrdu) {
      await setLanguage(AppLanguage.english);
    } else {
      await setLanguage(AppLanguage.urdu);
    }
  }

  /// Allows navigating back from onboarding step 1 to change language selection
  void reopenLanguageSelection() {
    _isLanguageSelected = false;
    notifyListeners();
  }
}
