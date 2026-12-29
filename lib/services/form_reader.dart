import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/dates.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import '../domain/form_words.dart';
import 'entry_parser.dart';

/// Reads loans, assets, bills, cards and money lent out of a chat message, so
/// the right form opens with what was said filled in. Plain rules, like the
/// entry reader: a figure is always one the user typed.
class FormReader {
  FormReader(this.parser);
  final EntryParser parser;
  FinanceStore get store => parser.store;

  static RegExp _r(String s) => RegExp(s, caseSensitive: false);

  bool wantsRules(String text) => FormWords.rules.any((r) => r.hasMatch(text));

  /// The forms [text] asks for, and what is left of it to read as entries.
  ({List<FormDraft> forms, String rest}) read(String text) {
    final said = _plain(text);
    if (said == null) return (forms: const [], rest: text);
    final parts = <(FormKind?, String)>[];
    for (final line in said.split(RegExp(r'\n|;'))) {
      if (line.trim().isEmpty) continue;
      final kind = _kind(line);
      final last = parts.lastOrNull;
      if (kind == null &&
          last != null &&
          const {FormKind.loan, FormKind.asset, FormKind.bill, FormKind.card, FormKind.iou}
              .contains(last.$1) &&
          FormWords.detail.hasMatch(line)) {
        parts.last = (last.$1, '${last.$2}, $line');
      } else if ((kind == FormKind.iou || kind == null) &&
          FormWords.iou.hasMatch(line) &&
          parser.amounts(line).length > 1) {
        for (final p in line.split(_r(r',(?!\d)|\s+and\s+(?=.*\d)'))) {
          if (p.trim().isNotEmpty) parts.add((_kind(p), p));
        }
      } else {
        parts.add((kind, line));
      }
    }
    return (
      forms: [for (final (k, s) in parts) if (k != null) of(k, s)],
      rest: [for (final (k, s) in parts) if (k == null) s].join('\n'),
    );
  }

  /// The message without its polite start. Null when it asks something.
  String? _plain(String text) {
    var bare = text;
    while (FormWords.polite.hasMatch(bare)) {
      bare = bare.replaceFirst(FormWords.polite, '');
    }
    if (FormWords.startsAdd.hasMatch(bare)) {
      return _r(r'\bwhat (?:if|happens|will|would)\b|\bhow (?:much|long)\b').hasMatch(bare) ? null : bare;
    }
    bare = text;
    while (FormWords.courtesy.hasMatch(bare)) {
      bare = bare.replaceFirst(FormWords.courtesy, '');
    }
    return FormWords.asking.hasMatch(bare) ? null : bare;
  }

  FormKind? _kind(String s) {
    final add = FormWords.startsAdd.hasMatch(s);
    final amount = parser.amounts(_withoutTerms(s)).isNotEmpty;
    final rate = _rate.hasMatch(s), term = _tenure(s) != null;
    if (store.activeLoans.isNotEmpty) {
      if (FormWords.prepaid.hasMatch(s) &&
          !FormWords.notLoanPrepaid.hasMatch(s) &&
          (amount || add) &&
          (FormWords.loan.hasMatch(s) || _namesLoan(s) || add)) {
        return FormKind.prepay;
      }
      if (FormWords.rateWord.hasMatch(s) && FormWords.changed.hasMatch(s) && rate && !term) {
        return FormKind.rate;
      }
    }
    final loan = FormWords.loan.hasMatch(s);
    if (loan && FormWords.emi.hasMatch(s) && !rate && !term) return null;
    if (loan && FormWords.paid.hasMatch(s) && !add && !rate) return null;
    if (loan && (add || rate || term || FormWords.took.hasMatch(s)) &&
        !(FormWords.iou.hasMatch(s) && !rate && _bank(s) == null)) {
      return FormKind.loan;
    }
    if (FormWords.iou.hasMatch(s)) return amount || add ? FormKind.iou : null;
    if (FormWords.newCard.hasMatch(s) && !FormWords.paid.hasMatch(s)) return FormKind.card;
    if (FormWords.blankEntry.hasMatch(s)) return FormKind.entry;
    final every = _every(s), repeats = every != null || FormWords.repeating.hasMatch(s);
    if (FormWords.income.hasMatch(s) &&
        amount &&
        (repeats || FormWords.coming.hasMatch(s))) {
      return FormKind.entry;
    }
    if (repeats && amount && (add || FormWords.billish.hasMatch(s))) return FormKind.bill;
    if (add && !amount && FormWords.blankBill.hasMatch(s)) return FormKind.bill;
    if (FormWords.assetWord.hasMatch(s) && (add || amount)) return FormKind.asset;
    if (!FormWords.notAsset.hasMatch(s) && FormWords.assets.any((a) => a.$1.hasMatch(s))) {
      final said = FormWords.worth.hasMatch(s) && amount;
      if (said || (FormWords.owning.hasMatch(s) && !FormWords.everyday.hasMatch(s))) {
        return FormKind.asset;
      }
    }
    return null;
  }

  /// Reads [text] as a [kind], whatever it looks like.
  FormDraft of(FormKind kind, String text) => switch (kind) {
        FormKind.loan => _loan(text),
        FormKind.asset => _asset(text),
        FormKind.bill => _bill(text),
        FormKind.iou => _iou(text),
        FormKind.card => _card(text),
        FormKind.entry => _entry(text),
        FormKind.prepay => FormDraft(kind,
            amount: _amount(_noDates(_withoutTerms(text))),
            every: _every(text),
            date: _dates(text).firstOrNull?.past,
            refId: parser.loanFor(text)),
        FormKind.rate => FormDraft(kind,
            rate: _lastRate(text),
            date: _dates(text).firstOrNull?.past,
            refId: parser.loanFor(text)),
        FormKind.rules => FormDraft(kind),
      };

  bool _namesLoan(String s) => store.activeLoans.any((l) =>
      s.toLowerCase().contains(l.loan.name.toLowerCase()) ||
      s.toLowerCase().contains(l.loan.lender.toLowerCase()));

  // Pieces of a message

  static final _rate = _r(r'(\d{1,2}(?:\.\d+)?)\s*(?:%|per\s?cent\b|p\.?a\.?\b)');
  static double? _lastRate(String s) => double.tryParse(_rate.allMatches(s).lastOrNull?[1] ?? '');

  static final _years = _r(r'(\d{1,2}(?:\.\d+)?)\s*-?\s*(?:years?|yrs?)\b');
  static final _months = _r(r'(\d{1,3})\s*-?\s*(?:months?|mos?|emis|instal?lments)\b');
  static int? _tenure(String s) {
    final bare = _every(s) == null ? s : FormWords.every.fold(s, (t, e) => t.replaceAll(e.$1, ' '));
    final y = _years.firstMatch(bare), m = _months.firstMatch(bare);
    if (y == null && m == null) return null;
    final n = ((double.tryParse(y?[1] ?? '') ?? 0) * 12).round() + (int.tryParse(m?[1] ?? '') ?? 0);
    return n > 0 && n <= AppConstants.maxTenureMonths ? n : null;
  }

  static final _emiAfter = _r(r'\bemi\b[\s:=]*(?:of|is|amount|will be)?[\s:=]*(?:₹|rs\.?|inr)?\s*(\d[\d,]{2,})');
  static final _emiBefore = _r(r'(?:₹|rs\.?|inr)?\s*(\d[\d,]{2,})\s*(?:/-|rs\.?|rupees)?\s*(?:as\s+)?emi\b');

  static int? _every(String s) {
    for (final (r, n) in FormWords.every) {
      if (r.hasMatch(s)) return n;
    }
    return null;
  }

  static String _hide(String s, RegExp r) => s.replaceAllMapped(r, (m) => ' ' * m[0]!.length);
  static String _withoutTerms(String s) => [
        _rate,
        for (final e in FormWords.every) e.$1,
        _years,
        _months,
      ].fold(s, _hide);
  String _noDates(String s) => _hide(s, _date);

  int? _amount(String s) => parser.amounts(s).firstOrNull?.$3;

  static const _mon =
      '(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sept?(?:ember)?|'
      'oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)';
  static final _date = _r(r'\b(?:(day before yesterday|yesterday|today|tomorrow)|'
      r'(\d{4})-(\d{1,2})-(\d{1,2})|'
      r'(\d{1,2})[/\-](\d{1,2})(?:[/\-](\d{4}|\d{2}))?|'
      '(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?$_mon\\b(?:,?\\s+(20\\d\\d|19\\d\\d)\\b)?|'
      '$_mon\\s+(\\d{1,2})(?:st|nd|rd|th)?\\b(?:,?\\s+(20\\d\\d|19\\d\\d)\\b)?|'
      r'(\d{1,2})(?:st|nd|rd|th))(?![\d,]*\d)');

  List<_Day> _dates(String s) => [for (final m in _date.allMatches(s)) ?_day(m)];

  _Day? _day(RegExpMatch m) {
    final now = store.now;
    _Day exact(DateTime d) => _Day(m.start, m.end, d, d);
    if (m[1] != null) {
      final back = switch (m[1]!.toLowerCase()) {
        'today' => 0,
        'yesterday' => 1,
        'tomorrow' => -1,
        _ => 2,
      };
      return exact(dateOf(now.year, now.month, now.day - back));
    }
    _Day? of(String? year, int month, int day) {
      if (month < 1 || month > 12 || day < 1) return null;
      if (year != null) {
        final y = int.parse(year), full = y < 100 ? 2000 + y : y;
        return day > daysInMonth(full, month) ? null : exact(dateOf(full, month, day));
      }
      if (day > daysInMonth(now.year, month)) return null;
      final d = dateOf(now.year, month, day);
      return _Day(m.start, m.end, d.isAfter(now) ? addMonths(d, -12) : d,
          d.isBefore(now) ? addMonths(d, 12) : d);
    }

    int month(String s) => 'janfebmaraprmayjunjulaugsepoctnovdec'
            .indexOf(s.substring(0, 3).toLowerCase()) ~/
        3 +
        1;
    if (m[2] != null) return of(m[2], int.parse(m[3]!), int.parse(m[4]!));
    if (m[5] != null) return of(m[7], int.parse(m[6]!), int.parse(m[5]!));
    if (m[8] != null) return of(m[10], month(m[9]!), int.parse(m[8]!));
    if (m[11] != null) return of(m[13], month(m[11]!), int.parse(m[12]!));
    final day = int.parse(m[14]!);
    if (day < 1 || day > 31) return null;
    final d = addMonths(now.monthStart, 0, anchorDay: day);
    return _Day(m.start, m.end, d.isAfter(now) ? addMonths(d, -1, anchorDay: day) : d,
        d.isBefore(now) ? addMonths(d, 1, anchorDay: day) : d);
  }

  /// The words just before a date, which say what it is for.
  static String _before(String s, List<_Day> all, int i) =>
      s.substring(i == 0 ? 0 : all[i - 1].end, all[i].start);

  static String? _bank(String s) {
    for (final (r, name) in FormWords.banks) {
      if (r.hasMatch(s)) return name;
    }
    final m = _r(r'\b(?:from|with|lender|bank)\s*(?:is|:)?\s+((?:[a-z]+\s+){0,2}(?:bank|finance|finserv|capital))\b')
        .firstMatch(s);
    return m == null ? null : _title(m[1]!);
  }

  static String _title(String s) => s
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');

  /// What is left of [s] once amounts, dates and joining words are taken out.
  String? _name(String s) {
    var t = _noDates(_withoutTerms(s));
    for (final a in parser.amounts(t).reversed) {
      t = t.replaceRange(a.$1, a.$2, ' ');
    }
    t = t
        .replaceAll(FormWords.nameNoise, ' ')
        .replaceAll(RegExp(r"[^\p{L}\p{M}\p{N}\s&'\-]", unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return RegExp(r'\p{L}', unicode: true).hasMatch(t) ? t[0].toUpperCase() + t.substring(1) : null;
  }

  // One reader for each form

  FormDraft _loan(String s) {
    final days = _dates(s);
    DateTime? start, first;
    for (final (i, d) in days.indexed) {
      final said = _before(s, days, i);
      if (FormWords.emi.hasMatch(said) && !_emiAfter.hasMatch(said) || _r(r'\bfirst\b').hasMatch(said)) {
        first ??= d.future;
      } else {
        start ??= d.past;
      }
    }
    var t = _noDates(s);
    final emi = _emiAfter.firstMatch(t) ?? _emiBefore.firstMatch(t);
    if (emi != null) t = t.replaceRange(emi.start, emi.end, ' ' * (emi.end - emi.start));
    // The first EMI follows the start, so one with no year is worked out from it.
    if (first != null && start != null) {
      while (addMonths(first!, -12).isAfter(start)) {
        first = addMonths(first, -12);
      }
    }
    return FormDraft(FormKind.loan,
        sub: FormWords.loanTypes
            .where((x) => x.$1.hasMatch(s.replaceAll(FormWords.flat, ' '))).firstOrNull?.$2.name,
        party: _bank(s),
        amount: _amount(_withoutTerms(t)),
        rate: double.tryParse(_rate.firstMatch(s)?[1] ?? ''),
        months: _tenure(s),
        emi: emi == null ? null : int.parse(emi[1]!.replaceAll(',', '')) * 100,
        date: start,
        next: first,
        flat: FormWords.flat.hasMatch(s));
  }

  FormDraft _asset(String s) {
    final type = FormWords.assets.where((x) => x.$1.hasMatch(s)).firstOrNull?.$2;
    return FormDraft(FormKind.asset,
        sub: (type ?? AssetType.other).name,
        name: _name(s),
        amount: _amount(_noDates(_withoutTerms(s))),
        rate: _lastRate(s),
        date: _dates(s).firstOrNull?.past);
  }

  FormDraft _bill(String s) {
    final days = _dates(s);
    DateTime? last, next;
    for (final (i, d) in days.indexed) {
      _r(r'\b(?:last|paid)\b').hasMatch(_before(s, days, i)) ? last ??= d.past : next ??= d.future;
    }
    return FormDraft(FormKind.bill,
        name: _name(s),
        amount: _amount(_noDates(_withoutTerms(s))),
        every: _every(s),
        date: last,
        next: next,
        refId: parser.categoryFor(s, EntryKind.expense)?.id);
  }

  FormDraft _entry(String s) {
    final income = FormWords.income.hasMatch(s), later = FormWords.coming.hasMatch(s);
    final kind = income ? EntryKind.income : EntryKind.expense;
    final amount = _amount(_noDates(_withoutTerms(s)));
    final day = _dates(s).firstOrNull;
    return FormDraft(FormKind.entry,
        sub: kind.name,
        amount: amount,
        every: _every(s),
        date: later ? day?.future : day?.past,
        later: later && _every(s) == null,
        refId: amount == null && !_r(r'\bsalary\b').hasMatch(s) ? null : parser.categoryFor(s, kind)?.id);
  }

  FormDraft _iou(String s) {
    final days = _dates(s);
    DateTime? on, due;
    for (final (i, d) in days.indexed) {
      _r(r'\b(?:due|return\w*|back|repay|before|by)\b').hasMatch(_before(s, days, i))
          ? due ??= d.future
          : on ??= d.past;
    }
    final mine = FormWords.borrowed.hasMatch(s) && !FormWords.fromMe.hasMatch(s);
    return FormDraft(FormKind.iou,
        sub: (mine ? IouKind.borrowed : IouKind.lent).name,
        party: _person(s),
        amount: _amount(_noDates(_withoutTerms(s))),
        date: on,
        next: due);
  }

  String? _person(String s) {
    String? pick(String? words) {
      final out = <String>[];
      for (final w in (words ?? '').split(RegExp(r'\s+'))) {
        if (w.isEmpty) continue;
        if (FormWords.notPerson.contains(w.toLowerCase()) || out.length == 2) break;
        out.add(w);
      }
      return out.isEmpty ? null : _title(out.join(' '));
    }

    final bare = _noDates(s);
    for (final r in [
      r"\b(?:to|from)\s+(?!me\b)([a-z][a-z'\s]*)",
      r"\b(?:lent|loaned|i owe)\s+([a-z][a-z'\s]*)",
      r"\b([a-z]+)\s+(?:borrowed|owes)\b",
    ]) {
      final p = pick(_r(r).firstMatch(bare)?[1]);
      if (p != null) return p;
    }
    return null;
  }

  FormDraft _card(String s) {
    int? day(String words) {
      final n = int.tryParse(_r('\\b$words\\b\\D{0,24}?(\\d{1,2})(?!\\d|,\\d)').firstMatch(s)?[1] ?? '');
      return n == null || n < 1 || n > 31 ? null : n;
    }

    final owed = _r(r'\b(?:owe|owed|outstanding|balance)\b(.*)').firstMatch(_noDates(s))?[1];
    final label = s
        .split(_r(r',|\b(?:statement|bill|billing|due|owe|owed|outstanding|balance|limit|with)\b'))
        .first
        .replaceAll(FormWords.cardNoise, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return FormDraft(FormKind.card,
        name: label.isEmpty ? null : _title(label),
        amount: owed == null ? null : _amount(owed),
        day: day('(?:statement|billing|bill)'),
        dueDay: day('due'));
  }
}

class _Day {
  const _Day(this.start, this.end, this.past, this.future);
  final int start, end;

  /// The same when the year was given; else the latest one gone by, and the
  /// next to come.
  final DateTime past, future;
}
