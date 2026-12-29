// Each language: its file fits the app, the questions the chat offers are
// understood, and the screens hold its words.
import 'dart:convert';
import 'dart:io';

import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/lang.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

const _text = r"'((?:[^'\\]|\\.)*)'";
final _slot = RegExp(r'\{\d\}');

String _plain(String s) =>
    s.replaceAll(r"\'", "'").replaceAll(r'\n', '\n').replaceAll(r'\$', r'$').replaceAll(r'\\', r'\');

Set<String> _appTexts() {
  final words = File('lib/core/constants/app_strings.dart').readAsStringSync();
  final seed = File('lib/data/seed.dart').readAsStringSync();
  return {
    for (final m in RegExp('_t\\(\\s*$_text').allMatches(words)) _plain(m[1]!),
    for (final m in RegExp('_c\\($_text').allMatches(seed)) _plain(m[1]!),
  };
}

List<String> _slots(String s) => [for (final m in _slot.allMatches(s)) m[0]!]..sort();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final others = Lang.all.keys.where((c) => c != Lang.english).toList();

  setUp(() => Lang.use(Lang.english));
  tearDown(() async {
    Fmt.currency = Fmt.rupee;
    await Lang.use(Lang.english);
  });

  test('something losing value is not said to grow', () {
    expect(AppStrings.changesBy(-12), 'Falls 12% a year');
    expect(AppStrings.changesBy(5), 'Grows 5% a year');
    expect(AppStrings.gain(-7320000), '−₹73,200');
    expect(AppStrings.gain(34000000), '+₹3,40,000');
  });

  test('ten languages, each with a file for the app and one for the widget', () {
    expect(Lang.all, hasLength(10));
    final files = {
      for (final f in Directory('assets/lang').listSync()) f.uri.pathSegments.last.split('.').first
    };
    expect(files, others.toSet());
    final names = RegExp('name="(\\w+)"');
    final sample = RegExp('^widget_sample_(?!label)');
    Set<String> native(String folder) => {
          for (final m in names.allMatches(
              File('android/app/src/main/res/$folder/strings.xml').readAsStringSync()))
            if (!sample.hasMatch(m[1]!)) m[1]!
        };
    for (final c in others) {
      expect(native('values-$c'), native('values'), reason: c);
    }
  });

  for (final c in others) {
    test('$c has the texts of the app, with their gaps', () {
      final app = _appTexts();
      final words =
          (jsonDecode(File('assets/lang/$c.json').readAsStringSync()) as Map).cast<String, String>();
      expect(words.keys.where((k) => !app.contains(k)), isEmpty);
      for (final MapEntry(:key, :value) in words.entries) {
        expect(_slots(value), _slots(key), reason: key);
        expect('**'.allMatches(value).length, '**'.allMatches(key).length, reason: key);
        expect(value.trim(), isNotEmpty, reason: key);
      }
      // Same in every language, tax rules shown in rupees only, or examples to type.
      final missing = app.where((k) => !words.containsKey(k)).length;
      expect(missing, lessThan(60), reason: '$missing texts are not translated');
    });

    test('$c questions lead back to the English ones', () async {
      List<String> offered() => [
            ...AppStrings.prompts,
            AppStrings.askCompare,
            AppStrings.askSafe,
            AppStrings.askOverspent,
            for (final m in [500000, 1000000, 12345600]) ...[
              AppStrings.askExtra(Fmt.money(m)),
              AppStrings.askOnce(Fmt.money(m)),
            ],
          ];
      for (final money in ['INR', 'USD', 'EUR', 'AED']) {
        Fmt.currency = money;
        await Lang.use(Lang.english);
        final english = offered();
        await Lang.use(c);
        expect(Lang.code, c);
        final said = offered();
        expect(said, isNot(english));
        expect(said.map(Lang.source), english);
        expect(Lang.inEnglish(offered), english);
      }
      expect(Lang.source('250 lunch by UPI'), '250 lunch by UPI');
    });

    test('$c writes dates with plain digits', () async {
      await Lang.use(c);
      final day = Fmt.day(dateOf(2026, 12, 29));
      expect(day, contains('29'));
      expect(day, contains('2026'));
      expect(Lang.tr('Food'), isNot('Food'));
    });
  }

  test('a language that is no longer offered falls back', () async {
    expect(Lang.all.containsKey(Lang.resolve('xx')), isTrue);
    await Lang.use('xx');
    expect(Lang.code, Lang.english);
  });

  test('every currency is read back from what it writes', () {
    expect(Fmt.currencies, hasLength(27));
    for (final c in Fmt.currencies.keys) {
      Fmt.currency = c;
      final s = Fmt.money(123456700);
      expect(Fmt.amount.firstMatch('x $s y')?[0], s, reason: c);
    }
    Fmt.currency = 'INR';
    expect(Fmt.money(123456700), '₹12,34,567');
    Fmt.currency = 'USD';
    expect(Fmt.money(123456700), r'$1,234,567');
  });
}
