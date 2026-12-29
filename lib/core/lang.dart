import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// The languages of the app. Every word is looked up by its English text, so a
/// text that is not translated yet shows in English and never as a gap.
abstract final class Lang {
  static const english = 'en', phone = 'phone';

  /// Each language under its own name.
  static const all = {
    english: 'English',
    'hi': 'हिन्दी',
    'mr': 'मराठी',
    'gu': 'ગુજરાતી',
    'bn': 'বাংলা',
    'ta': 'தமிழ்',
    'es': 'Español',
    'fr': 'Français',
    'pt': 'Português',
    'de': 'Deutsch',
  };

  static const _englishNames = {
    'hi': 'Hindi', 'mr': 'Marathi', 'gu': 'Gujarati', 'bn': 'Bengali', 'ta': 'Tamil',
    'es': 'Spanish', 'fr': 'French', 'pt': 'Portuguese', 'de': 'German',
  };
  static String get nameInEnglish => _englishNames[code] ?? 'English';

  static String code = english;
  static Map<String, String> _words = const {};
  static final _slot = RegExp(r'\{(\d)\}');

  static Locale get locale => Locale(code);
  static List<Locale> get locales => [for (final c in all.keys) Locale(c)];

  /// PDF files can draw these. The other scripts need shaping they do not have.
  static bool get prints => const {'en', 'es', 'fr', 'pt', 'de'}.contains(code);
  static bool get isEnglish => code == english;

  /// The language to use for what is stored: one of [all], or the phone's own.
  static String resolve(String? wanted) {
    if (all.containsKey(wanted)) return wanted!;
    for (final l in PlatformDispatcher.instance.locales) {
      if (all.containsKey(l.languageCode)) return l.languageCode;
    }
    return english;
  }

  static Future<void> use(String wanted) async {
    if (!_datesReady) {
      await initializeDateFormatting();
      all.keys.forEach(_plainDigits);
      _datesReady = true;
    }
    var words = const <String, String>{};
    if (wanted != english) {
      try {
        words = (jsonDecode(await rootBundle.loadString('assets/lang/$wanted.json')) as Map)
            .cast<String, String>();
      } catch (e) {
        debugPrint('Language $wanted did not load: $e');
        wanted = english;
      }
    }
    _words = words;
    code = wanted;
    Intl.defaultLocale = wanted;
  }

  static bool _datesReady = false;
  static bool get ready => _datesReady;

  /// Amounts use 0 to 9 in every language, so dates do too.
  static void _plainDigits(String l) => DateFormat.useNativeDigitsByDefaultFor(l, false);

  static String tr(String s, [List<Object?> args = const []]) {
    final t = _words[s] ?? s;
    return args.isEmpty ? t : t.replaceAllMapped(_slot, (m) => '${args[int.parse(m[1]!)]}');
  }

  /// The English of a question the app offered in another language. Anything
  /// else comes back as it is.
  static String source(String text) {
    for (final MapEntry(key: en, value: said) in _words.entries) {
      if (said == text) return en;
      if (!en.endsWith('?') || !_slot.hasMatch(said)) continue;
      final slots = [for (final m in _slot.allMatches(said)) m[1]!];
      final found = RegExp(
              '^${said.split(_slot).map(RegExp.escape).join('(.+?)')}\$')
          .firstMatch(text);
      if (found == null) continue;
      return en.replaceAllMapped(_slot, (m) {
        final i = slots.indexOf(m[1]!);
        return i < 0 ? m[0]! : found[i + 1]!;
      });
    }
    return text;
  }

  /// Runs [f] with English words, for text that is read by the app or the AI.
  static T inEnglish<T>(T Function() f) {
    final words = _words, was = code;
    _words = const {};
    code = english;
    Intl.defaultLocale = english;
    try {
      return f();
    } finally {
      _words = words;
      code = was;
      Intl.defaultLocale = was;
    }
  }
}
