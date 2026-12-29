import '../controllers/finance_store.dart';
import '../core/utils/dates.dart';
import '../data/database.dart';
import '../domain/entry_draft.dart';
import '../domain/entry_words.dart';
import '../domain/enums.dart';
import '../domain/form_words.dart';
import '../domain/loan_engine.dart';

/// Reads entries out of a chat message, such as "50 train ticket yesterday,
/// 20 on Swiggy by UPI". Plain rules rather than the AI, so an amount is
/// always one the user typed, and it is instant.
class EntryParser {
  EntryParser(this.store);
  final FinanceStore store;

  static const _unit = r'(?:k|thousand|lakhs?|lacs?|l|crores?|cr|hundred)\b';
  static const _currency = r'(?:₹|\brs\.?|\binr)\s*';
  static final _amount = RegExp(
      '($_currency)?(?<![\\d.,])(\\d[\\d,]*(?:\\.\\d{1,2})?)(?![\\d])\\s*($_unit)?'
      r'(\s*(?:rs\b\.?|rupees?\b|inr\b|₹|/-|bucks\b))?',
      caseSensitive: false);
  static final _counted = RegExp('^\\s*${EntryWords.counted}\\b', caseSensitive: false);

  static final _countedLoosely =
      RegExp('^\\s*[a-z]+\\s+${EntryWords.counted}\\b', caseSensitive: false);

  static const _months = 'jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec';
  static const _days = 'mon|tue|wed|thu|fri|sat|sun';
  static final _date = RegExp(
      r'\b(day before yesterday|yesterday|today|'
      r'(\d{4})-(\d{1,2})-(\d{1,2})|'
      r'(\d{1,2})[/\-](\d{1,2})(?:[/\-](\d{2,4}))?|'
      '(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?($_months)[a-z]*(?:,?\\s+(20\\d\\d))?|'
      '($_months)[a-z]*\\s+(\\d{1,2})(?:st|nd|rd|th)?(?!\\s*(?:rs|rupee|k|₹|/-))\\b(?:,?\\s+(20\\d\\d))?|'
      r'(\d{1,2})(?:st|nd|rd|th)|'
      '(?:last\\s+)?($_days)(?:day|sday|nesday|rsday|urday)'
      r')\b',
      caseSensitive: false);

  /// Whether [text] lists money spent or received rather than asking about it.
  bool looksLikeEntries(String text) =>
      !EntryWords.asking.hasMatch(text) && parse(text).isNotEmpty;

  List<EntryDraft> parse(String text) {
    final out = <_Clause>[];
    DateTime? headDate, carried;
    PaymentMode? headMode;
    int? headCard;
    var parts = _split(text);
    for (final (i, part) in parts.indexed) {
      final c = _read(part);
      if (c.amount != null) {
        carried = c.date ?? carried;
        c.date ??= carried ?? headDate;
        c.mode ??= headMode;
        c.cardId ??= headCard;
        out.add(c);
        continue;
      }
      if (c.date == null && c.mode == null) continue;
      if (i == parts.length - 1 && out.isNotEmpty) {
        // "..., all by UPI yesterday" speaks for everything before it.
        for (final o in out) {
          if (!o.ownDate) o.date = c.date ?? o.date;
          if (o.mode == null) {
            o.mode = c.mode;
            o.cardId = c.cardId;
          }
        }
      } else {
        // "On 25 Dec: ..." speaks for everything after it.
        if (c.date != null) {
          headDate = c.date;
          carried = null;
        }
        headMode = c.mode ?? headMode;
        headCard = c.cardId ?? headCard;
      }
    }
    return [for (final c in out) _draft(c)];
  }

  /// Amounts in [s] with where they stand, dates and counts left out.
  List<(int start, int end, int paise)> amounts(String s) {
    final hidden = s.replaceAllMapped(_date, (m) => '~' * m[0]!.length);
    final marked = <(int, int, int)>[], bare = <(int, int, int)>[];
    for (final m in _amount.allMatches(hidden)) {
      if (m.start > 0 && RegExp(r'[a-z]', caseSensitive: false).hasMatch(hidden[m.start - 1])) {
        continue;
      }
      final v = double.tryParse(m[2]!.replaceAll(',', ''));
      if (v == null || v == 0) continue;
      final times = switch (m[3]?.toLowerCase()) {
        null => 1,
        'k' || 'thousand' => 1000,
        'hundred' => 100,
        final u when u.startsWith('c') => 10000000,
        _ => 100000,
      };
      final paise = (v * times * 100).round();
      if (paise > 1e14) continue;
      final item = (m.start, m.end, paise);
      if (m[1] != null || m[4] != null || m[3] != null) {
        marked.add(item);
      } else if (!_counted.hasMatch(hidden.substring(m.end))) {
        bare.add(item);
      }
    }
    // "2 movie tickets 600": the small number is the count.
    for (final b in [...bare]) {
      if (bare.length > 1 &&
          b.$3 <= 1000 &&
          _countedLoosely.hasMatch(hidden.substring(b.$2))) {
        bare.remove(b);
      }
    }
    // Next to as many marked amounts, a bare number is taken as a count.
    return marked.isNotEmpty && bare.length < marked.length
        ? ([...marked, ...bare]..sort((a, b) => a.$1.compareTo(b.$1)))
        : marked.isNotEmpty
            ? marked
            : bare;
  }

  List<String> _split(String text) {
    final rough = text
        .split(RegExp(r'\n|;|:(?!\d)|\+|,(?!\d)|(?<!\d),|(?<=\D),|,(?=\d{1,2}\D)|(?<!\brs)\.(?=\s|$)|•',
            caseSensitive: false))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final parts = <String>[];
    for (final r in rough) {
      // "and" parts two entries only when both sides have an amount.
      final sides = r.split(RegExp(r'\s+(?:and|then|&)\s+', caseSensitive: false));
      var held = '';
      for (final s in sides) {
        final joined = held.isEmpty ? s : '$held and $s';
        final found = amounts(joined).length;
        if (amounts(s).isNotEmpty && held.isNotEmpty && amounts(held).isNotEmpty) {
          parts.add(held);
          held = s;
        } else {
          held = found >= 0 ? joined : s;
        }
      }
      parts.add(held);
    }
    // Dictated messages have no commas: cut at each amount.
    final cut = <String>[for (final p in parts) ..._cut(p)];
    // Words cut off by a comma belong to the entry next to them.
    final out = <String>[];
    var waiting = '';
    for (final p in cut) {
      final c = _read(p);
      if (c.amount != null || c.date != null || c.mode != null) {
        out.add(waiting.isEmpty ? p : '$waiting, $p');
        waiting = '';
      } else if (out.isNotEmpty && _startsWithAmount(out.last) && _clean(p).isNotEmpty) {
        out.last = '${out.last}, $p';
      } else {
        waiting = waiting.isEmpty ? p : '$waiting, $p';
      }
    }
    return out;
  }

  bool _startsWithAmount(String s) {
    final a = amounts(s);
    return a.isNotEmpty && _clean(s.substring(0, a.first.$1)).isEmpty;
  }

  List<String> _cut(String s) {
    final a = amounts(s);
    if (a.length < 2) return [s];
    if (_startsWithAmount(s)) {
      return [
        for (var i = 0; i < a.length; i++)
          s.substring(i == 0 ? 0 : a[i].$1, i + 1 < a.length ? a[i + 1].$1 : s.length)
      ];
    }
    return [
      for (var i = 0; i < a.length; i++)
        s.substring(i == 0 ? 0 : a[i - 1].$2, i + 1 < a.length ? a[i].$2 : s.length)
    ];
  }

  _Clause _read(String s) {
    final c = _Clause();
    var rest = s;
    final a = amounts(s);
    if (a.isNotEmpty) {
      c.amount = a.first.$3;
      rest = '${s.substring(0, a.first.$1)} ${s.substring(a.first.$2)}';
    }
    final d = _date.firstMatch(rest);
    if (d != null) {
      c.date = _toDate(d);
      c.ownDate = c.date != null;
      if (c.date != null) rest = rest.replaceRange(d.start, d.end, ' ');
    }
    c.words = rest.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (!_isCardBill(rest)) {
      for (final v in store.cards) {
        final at = rest.toLowerCase().indexOf(v.card.name.toLowerCase());
        if (at < 0) continue;
        c.mode = PaymentMode.creditCard;
        c.cardId = v.card.id;
        rest = rest.replaceRange(at, at + v.card.name.length, ' ');
        break;
      }
      for (final (r, m) in EntryWords.modes) {
        final hit = r.firstMatch(rest);
        if (hit == null) continue;
        c.mode ??= m;
        rest = rest.replaceRange(hit.start, hit.end, ' ');
        break;
      }
    }
    c.note = _clean(rest);
    return c;
  }

  bool _isCardBill(String s) =>
      EntryWords.cardBill.hasMatch(s) ||
      (EntryWords.billWord.hasMatch(s) && store.cards.any((v) => _has(s, v.card.name)));

  /// Without the small words around what was bought.
  String _clean(String s) {
    final w = s
        .replaceAll(RegExp(r'''[^\p{L}\p{M}\p{N}\s&'/\-]''', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((x) => x.isNotEmpty && RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(x))
        .toList();
    while (w.isNotEmpty && EntryWords.filler.contains(w.first.toLowerCase())) {
      w.removeAt(0);
    }
    while (w.isNotEmpty && EntryWords.filler.contains(w.last.toLowerCase())) {
      w.removeLast();
    }
    final t = w.join(' ');
    return t.isEmpty ? '' : t[0].toUpperCase() + t.substring(1);
  }

  DateTime? _toDate(RegExpMatch m) {
    final now = store.now, all = m[0]!.toLowerCase();
    if (all == 'today') return now;
    if (all == 'yesterday') return dateOf(now.year, now.month, now.day - 1);
    if (all.startsWith('day before')) return dateOf(now.year, now.month, now.day - 2);
    int month(String s) => _months.split('|').indexOf(s.toLowerCase()) + 1;
    DateTime? of(int? y, int mo, int d) {
      if (mo < 1 || mo > 12 || d < 1) return null;
      final year = y == null ? now.year : y < 100 ? 2000 + y : y;
      if (d > daysInMonth(year, mo)) return null;
      final v = dateOf(year, mo, d);
      if (!v.isAfter(now)) return v;
      return y == null ? dateOf(year - 1, mo, d) : now;
    }

    if (m[2] != null) return of(int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!));
    if (m[5] != null) {
      return of(m[7] == null ? null : int.parse(m[7]!), int.parse(m[6]!), int.parse(m[5]!));
    }
    if (m[8] != null) {
      return of(m[10] == null ? null : int.parse(m[10]!), month(m[9]!), int.parse(m[8]!));
    }
    if (m[11] != null) {
      return of(m[13] == null ? null : int.parse(m[13]!), month(m[11]!), int.parse(m[12]!));
    }
    if (m[14] != null) {
      final d = int.parse(m[14]!);
      final from = d > now.day ? addMonths(now.monthStart, -1) : now;
      return d < 1 || d > daysInMonth(from.year, from.month)
          ? null
          : dateOf(from.year, from.month, d);
    }
    if (m[15] != null) {
      final back = (now.weekday - 1 - _days.split('|').indexOf(m[15]!.toLowerCase())) % 7;
      return dateOf(now.year, now.month, now.day - (back == 0 && all.startsWith('last') ? 7 : back));
    }
    return null;
  }

  static bool _has(String text, String word) =>
      RegExp('\\b${RegExp.escape(word)}\\b', caseSensitive: false).hasMatch(text);

  /// The built-in category whose longest word is in [text].
  Category? _guess(String text, Map<String, List<String>> words, EntryKind kind) {
    String? icon;
    var best = 0;
    words.forEach((key, list) {
      for (final w in list) {
        if (w.length > best && _has(text, w)) {
          best = w.length;
          icon = key;
        }
      }
    });
    return icon == null ? null : _builtIn(icon!, kind);
  }

  Category? categoryFor(String text, EntryKind kind) =>
      _guess(text, kind == EntryKind.income ? EntryWords.income : EntryWords.categories, kind) ??
      _builtIn('other', kind);

  Category? _builtIn(String icon, EntryKind kind) =>
      store.categoriesOf(kind).where((c) => c.locked && c.icon == icon).firstOrNull;

  /// The open loan [text] is about. Null when it could be more than one.
  int? loanFor(String text, [int? amount]) {
    final open = store.activeLoans;
    if (open.length <= 1) return open.firstOrNull?.loan.id;
    int score(LoanView v) {
      final names = '${v.loan.name} ${v.loan.lender} ${v.loan.category.name}'.toLowerCase();
      var s = v.schedule.next?.emi == amount ? 2 : 0;
      for (final w in text.toLowerCase().split(RegExp(r'\W+'))) {
        if (w.length > 2 && w != 'emi' && w != 'loan' && _has(names, w)) s += 3;
      }
      return s;
    }

    final ranked = [for (final v in open) (score(v), v.loan.id)]
      ..sort((a, b) => b.$1.compareTo(a.$1));
    // Two that fit equally well are the user's to choose between.
    return ranked[0].$1 > ranked[1].$1 ? ranked[0].$2 : null;
  }

  EntryDraft _draft(_Clause c) {
    final date = c.date ?? store.now, text = c.words, amount = c.amount!;
    if ((EntryWords.emi.hasMatch(text) ||
            (FormWords.loan.hasMatch(text) && !EntryWords.loanFee.hasMatch(text))) &&
        store.activeLoans.isNotEmpty) {
      return EntryDraft(
          kind: DraftKind.emi, amount: amount, date: date, loanId: loanFor(text, amount));
    }
    final onlyCard = c.mode == PaymentMode.creditCard && c.note.isEmpty;
    if (store.cards.isNotEmpty && (_isCardBill(text) || onlyCard)) {
      final named = store.cards.where((v) => _has(text, v.card.name)).firstOrNull;
      return EntryDraft(
          kind: DraftKind.cardBill,
          amount: amount,
          date: date,
          cardId: named?.card.id ??
              c.cardId ??
              (store.cards.length == 1 ? store.cards.first.card.id : null));
    }
    final income = _guess(text, EntryWords.income, EntryKind.income);
    final kind = income == null ? EntryKind.expense : EntryKind.income;
    final past = c.note.isEmpty
        ? null
        : store.entries
            .where((e) => e.kind == kind && e.note.toLowerCase() == c.note.toLowerCase())
            .firstOrNull;
    // The user's own categories win over the built-in words.
    final named = store
        .categoriesOf(kind)
        .where((x) => _has(text, x.name))
        .fold<Category?>(null, (a, x) => a == null || (a.locked && !x.locked) ? x : a);
    final category = store.category(past?.categoryId ?? -1) ??
        (named != null && !(named.locked && named.icon == 'card' && c.note.isNotEmpty) ? named : null) ??
        income ??
        (onlyCard ? _builtIn('card', kind) : null) ??
        _guess(c.note, EntryWords.categories, kind) ??
        _builtIn('other', kind);
    final mode = kind == EntryKind.income || onlyCard ? null : c.mode ?? past?.mode;
    return EntryDraft(
      kind: kind == EntryKind.income ? DraftKind.income : DraftKind.expense,
      amount: amount,
      date: date,
      note: c.note == category?.name ? '' : c.note,
      categoryId: category?.id,
      mode: mode,
      cardId: mode != PaymentMode.creditCard
          ? null
          : c.cardId ??
              store.card(past?.cardId)?.card.id ??
              (store.cards.length == 1 ? store.cards.first.card.id : null),
    );
  }

  /// Whether [d] has everything it needs to be added.
  bool isComplete(EntryDraft d) => d.amount > 0 && !d.date.isAfter(store.now) &&
      switch (d.kind) {
        DraftKind.emi => store.loan(d.loanId ?? -1) != null && openEmi(d) != null,
        DraftKind.cardBill => store.card(d.cardId) != null,
        _ => store.category(d.categoryId ?? -1)?.kind == d.direction &&
            (d.mode != PaymentMode.creditCard || store.cards.isEmpty || store.card(d.cardId) != null),
      };

  /// The EMI a draft would mark as paid: the oldest one still open.
  Instalment? openEmi(EntryDraft d) {
    final s = store.loan(d.loanId ?? -1)?.schedule;
    return s?.overdue.firstOrNull ?? s?.next;
  }

}

class _Clause {
  int? amount;
  DateTime? date;
  bool ownDate = false;
  PaymentMode? mode;
  int? cardId;
  String note = '';
  String words = '';
}
