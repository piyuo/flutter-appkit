// ===============================================
// File: locale_notifier.dart
// Overview: Notifier for managing app locale
//
// Sections:
//   - Imports
//   - Provider Declaration
//   - LocaleNotifier Class
//     - Initialization & Loading
//     - Preference Persistence
//     - State Management
// ===============================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/locale.dart';
import '../preferences.dart';

part 'locale_notifier.g.dart';

abstract interface class LocaleController {}

/// Notifier for managing the app's locale.
///
/// Loads the locale from preferences on initialization, allows updating,
/// and persists changes. Also updates [Intl.defaultLocale].
@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier implements LocaleController {
  bool _hasBeenExplicitlySet = false;

  @override
  Locale? build() {
    _load();
    return null;
  }

  /// Loads the locale from preferences asynchronously.
  /// Returns null if no locale is saved.
  Future<Locale?> _loadFromPref() async {
    final languageCode = await prefGetString(kLanguageCodeInPreferences);
    final countryCode = await prefGetString(kCountryCodeInPreferences);
    if (languageCode != null && languageCode.trim().isNotEmpty) {
      return Locale(languageCode, countryCode?.isNotEmpty == true ? countryCode : null);
    }
    return null;
  }

  /// Loads the locale and updates state and Intl.defaultLocale.
  /// Only updates state if it hasn't been explicitly set by the user.
  void _load() async {
    final locale = await _loadFromPref();
    // Only set state from preferences if it hasn't been explicitly set
    if (!_hasBeenExplicitlySet) {
      state = locale;
      Intl.defaultLocale = locale?.toString();
    }
  }

  /// Saves the locale to preferences. Removes keys if locale is null or matches system locale.
  Future<void> _saveToPref(Locale? locale) async {
    if (locale == null || locale.languageCode.trim().isEmpty || locale.toString() == Intl.systemLocale) {
      await prefRemoveKey(kLanguageCodeInPreferences);
      await prefRemoveKey(kCountryCodeInPreferences);
    } else {
      await prefSetString(kLanguageCodeInPreferences, locale.languageCode);
      if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
        await prefSetString(kCountryCodeInPreferences, locale.countryCode!);
      } else {
        await prefRemoveKey(kCountryCodeInPreferences);
      }
    }
  }

  /// Sets a new locale, updates state, Intl.defaultLocale, and persists the change.
  Future<void> set(Locale? newLocale) async {
    _hasBeenExplicitlySet = true;
    state = newLocale;
    Intl.defaultLocale = newLocale?.toString();
    await _saveToPref(newLocale);
  }
}
