import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AppProvider extends ChangeNotifier {
  Locale _locale = const Locale('fr', 'FR');
  bool _isFirstLaunch = true;

  Locale get locale => _locale;
  bool get isFirstLaunch => _isFirstLaunch;

  AppProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    final box = Hive.box('settings');
    final savedLang = box.get('language', defaultValue: 'fr');
    _locale = Locale(savedLang);
    _isFirstLaunch = box.get('firstLaunch', defaultValue: true);
    notifyListeners();
  }

  void setLanguage(String languageCode) {
    _locale = Locale(languageCode);
    Hive.box('settings').put('language', languageCode);
    notifyListeners();
  }

  void setFirstLaunchDone() {
    _isFirstLaunch = false;
    Hive.box('settings').put('firstLaunch', false);
    notifyListeners();
  }

  bool get isRTL => _locale.languageCode == 'ar';

  String getLanguageName() {
    switch (_locale.languageCode) {
      case 'fr': return 'Français';
      case 'en': return 'English';
      case 'ar': return 'العربية';
      default: return 'Français';
    }
  }
}
