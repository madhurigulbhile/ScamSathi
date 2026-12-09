import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String localeKey = 'scam_sathi_locale';

const List<Locale> supportedAppLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('mr'),
];

/// The language currently used by the app.
final ValueNotifier<Locale> appLocale = ValueNotifier<Locale>(
  const Locale('en'),
);

/// Loads the language saved from the last visit, if any.
Future<void> loadSavedLocale() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(localeKey);

    if (code != null &&
        supportedAppLocales.any((l) => l.languageCode == code)) {
      appLocale.value = Locale(code);
    }
  } catch (_) {
    // If storage fails, the app simply stays in English.
  }
}

/// Changes the language and saves the choice.
Future<void> setAppLocale(Locale locale) async {
  appLocale.value = locale;

  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localeKey, locale.languageCode);
  } catch (_) {
    // The language still changes for this session.
  }
}