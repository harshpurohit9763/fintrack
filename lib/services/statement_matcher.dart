import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/merchant.dart';
import '../domain/statement.dart';
import 'entry_parser.dart';

/// What a line will do when the statement is saved.
enum RowPlan { add, bill, expected, card, prepay, counted, leave }

/// One line with what the app suggests for it. The user can change it.
class StatementItem {
  StatementItem(this.line, this.print, this.name);
  final StatementLine line;
  final String print;
  String name;

  RowPlan plan = RowPlan.add;
  Category? category;
  Recurring? bill;
  ExpectedIncome? income;
  LoanView? loan;
  RepeatPrepay? prepay;
  int? cardId;

  /// Why it was suggested, in the app's words.
  String reason = '';

  /// Decided about in an earlier statement.
  bool seen = false;

  bool get into => line.amount > 0;
  int get amount => line.amount.abs();
  bool get writes => plan != RowPlan.counted && plan != RowPlan.leave;
}

/// Compares a statement with everything already in the app, so that nothing
/// is counted a second time. Each record can stand for one line only.
class StatementMatcher {
  StatementMatcher(this.store, {this.cardId});
  final FinanceStore store;

  /// Set when the statement is of a credit card.
  final int? cardId;

  late final _parser = EntryParser(store);
  final _used = <String>{};

  static final _cardWords = RegExp(
      r'credit\s?card|\bcc\s?(?:payment|bill|pay)|cred\b|card\s?(?:payment|bill)',
      caseSensitive: false);
  static final _cash =
      RegExp(r'\b(?:atm|atw|nwd|awl|cash wdl|cash withdrawal|cash wd|self cheque)\b', caseSensitive: false);
  static final _salary = RegExp(r'\bsal(?:ary)?\b|\bpayroll\b|\bwages\b', caseSensitive: false);
  static final _back = RegExp(r'\brefund|\breversal|\brev\b|\bcashback\b', caseSensitive: false);

  List<StatementItem> match(List<StatementLine> lines) {
    final earlier = {for (final r in store.statementRows) r.print: r};
    final account = cardId == null ? '' : 'card$cardId';
    final times = <String, int>{};
    final items = <StatementItem>[];
    for (final l in lines) {
      // Two truly equal lines in one file are two payments.
      final p = l.print(account), n = times[p] = (times[p] ?? 0) + 1;
      items.add(StatementItem(l, n == 1 ? p : '$p|$n', Merchant.name(l.text)));
    }
    // Exact lines first, so that a looser match never takes their place.
    final free = Map.of(earlier);
    for (final i in items) {
      final r = free.remove(i.print);
      if (r != null) _seen(i, r);
    }
    for (final i in items.where((i) => !i.seen)) {
      final near = free.values
          .where((r) =>
              r.amount == i.line.amount &&
              r.date == i.line.date &&
              r.print.startsWith('$account|') &&
              // Both with a balance and yet different: two payments.
              !(i.line.balance != null && r.print.split('|').last.contains(RegExp(r'^-?\d+$'))))
          .firstOrNull;
      if (near == null) continue;
      free.remove(near.print);
      _seen(i, near);
    }
    // Cash first: its amount says nothing about what it was spent on, so it
    // must never settle a bill or stand for a payment of the same amount.
    for (final i in items.where((i) => !i.seen && _isCash(i))) {
      i.plan = RowPlan.leave;
      i.reason = AppStrings.rowCash;
      i.category = _guess(i);
    }
    // The closest dates choose first.
    final open = items.where((i) => !i.seen).toList();
    for (final days in [0, 1, 3, AppConstants.duplicateWindowDays]) {
      for (final i in open.where((i) => i.plan == RowPlan.add)) {
        _already(i, days);
      }
    }
    for (final i in open.where((i) => i.plan == RowPlan.add)) {
      _suggest(i);
    }
    return items;
  }

  void _seen(StatementItem i, StatementRow r) {
    i.seen = true;
    i.plan = r.state == StatementRowState.left ? RowPlan.leave : RowPlan.counted;
    i.reason = AppStrings.rowSeen;
    i.category = _guess(i);
  }

  bool _isCash(StatementItem i) =>
      cardId == null && !i.into && i.line.sure && _cash.hasMatch(i.line.text);

  bool _take(String key) => _used.add(key);

  /// Looks for a record in the app that is this very payment.
  void _already(StatementItem i, int days) {
    final d = i.line.date;
    bool near(DateTime x, [int most = AppConstants.statementNearDays]) =>
        daysBetween(d, x).abs() <= (days < most ? days : most);
    void found(String what) {
      i.plan = RowPlan.counted;
      i.reason = AppStrings.rowCounted(what);
      i.category = _guess(i);
    }

    final taken = {for (final r in store.statementRows) ?r.entryId};
    final kind = i.into ? EntryKind.income : EntryKind.expense;
    for (final e in store.entries) {
      if (e.kind == kind &&
          e.amount == i.amount &&
          e.cardId == cardId &&
          near(e.date) &&
          !taken.contains(e.id) &&
          _take('entry${e.id}')) {
        return found(e.note.isEmpty ? store.category(e.categoryId)?.name ?? '' : e.note);
      }
    }
    if (cardId != null) {
      if (!i.into) return;
      for (final p in store.card(cardId)?.payments ?? const <CardPayment>[]) {
        if (p.amount == i.amount && near(p.date) && _take('card${p.id}')) {
          return found(AppStrings.cardPaymentLabel);
        }
      }
      return;
    }
    for (final v in store.ious) {
      final out = v.iou.kind == IouKind.lent;
      if (v.iou.amount == i.amount && out != i.into && near(v.iou.date) && _take('iou${v.iou.id}')) {
        return found(v.iou.person);
      }
      for (final p in v.payments) {
        if (p.amount == i.amount && out == i.into && near(p.date) && _take('iouPay${p.id}')) {
          return found(v.iou.person);
        }
      }
    }
    for (final g in store.goals) {
      for (final m in g.moves) {
        if (!m.opening && m.amount == -i.line.amount && near(m.date) && _take('goal${m.id}')) {
          return found(g.goal.name.isEmpty ? AppStrings.emergencyFund : g.goal.name);
        }
      }
    }
    if (i.into) return;
    for (final l in store.loans) {
      for (final r in l.schedule.rows) {
        if ((r.emi - i.amount).abs() <= AppConstants.emiRounding &&
            near(r.paidOn ?? r.due, AppConstants.duplicateWindowDays) &&
            _take('emi${l.loan.id}.${r.number}')) {
          return found(AppStrings.rowEmi(l.loan.name, r.number));
        }
      }
      for (final e in l.events) {
        if (e.type == LoanEventType.prepayment &&
            e.amount == i.amount &&
            near(e.date) &&
            _take('event${e.id}')) {
          return found(AppStrings.rowExtra(l.loan.name));
        }
      }
    }
    for (final c in store.cards) {
      for (final p in c.payments) {
        if (p.amount == i.amount && near(p.date) && _take('card${p.id}')) return found(c.card.name);
      }
    }
  }

  /// The best guess for something the app does not know yet.
  void _suggest(StatementItem i) {
    i.category = _guess(i);
    if (!i.line.sure) {
      i.plan = RowPlan.leave;
      i.reason = AppStrings.rowUnsure;
      return;
    }
    if (cardId != null && i.into) {
      final refund = _back.hasMatch(i.line.text);
      i.plan = refund ? RowPlan.leave : RowPlan.card;
      i.cardId = refund ? null : cardId;
      i.reason = refund ? AppStrings.rowRefund : AppStrings.rowCard(store.card(cardId)?.card.name ?? '');
      return;
    }
    if (_bill(i) || _expected(i)) return;
    if (cardId != null) return;
    if (!i.into && (_prepay(i) || _card(i))) return;
    if (_ownTransfer(i)) {
      i.plan = RowPlan.leave;
      i.reason = AppStrings.rowTransfer;
    }
  }

  /// Words of a name long enough to mean something.
  static Set<String> _words(String s) => {
        for (final w in s.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
          if (w.length > 2) w
      };

  bool _bill(StatementItem i) {
    final kind = i.into ? EntryKind.income : EntryKind.expense;
    final text = i.line.text.toLowerCase();
    for (final r in store.recurrings) {
      if (r.kind != kind || r.cardId != cardId) continue;
      if (daysBetween(r.nextDate, i.line.date).abs() > AppConstants.statementBillDays) continue;
      final named = _words(store.billName(r)).any(text.contains);
      if (!(r.varies ? named : r.amount == i.amount)) continue;
      if (!_take('bill${r.id}')) continue;
      i
        ..plan = RowPlan.bill
        ..bill = r
        ..category = store.category(r.categoryId)
        ..reason = AppStrings.rowBill(store.billName(r));
      return true;
    }
    return false;
  }

  bool _expected(StatementItem i) {
    if (!i.into || cardId != null) return false;
    for (final e in store.expected) {
      if (e.amount == i.amount &&
          daysBetween(e.date, i.line.date).abs() <= AppConstants.statementExpectedDays &&
          _take('expected${e.id}')) {
        i
          ..plan = RowPlan.expected
          ..income = e
          ..category = store.category(e.categoryId)
          ..reason = AppStrings.rowExpected(store.expectedName(e));
        return true;
      }
    }
    return false;
  }

  bool _prepay(StatementItem i) {
    for (final l in store.loans) {
      for (final p in l.openPrepays) {
        if (l.prepayAmount(p) == i.amount &&
            daysBetween(p.nextDate, i.line.date).abs() <= AppConstants.statementBillDays &&
            _take('plan${p.id}')) {
          i
            ..plan = RowPlan.prepay
            ..loan = l
            ..prepay = p
            ..reason = AppStrings.rowPrepay(l.loan.name);
          return true;
        }
      }
    }
    return false;
  }

  bool _card(StatementItem i) {
    if (store.cards.isEmpty) return false;
    final text = i.line.text.toLowerCase(), words = _cardWords.hasMatch(text);
    final named = [
      for (final c in store.cards)
        if (_words(c.card.name).any((w) => w != 'card' && w != 'credit' && w != 'bank' && text.contains(w))) c
    ];
    final owed = [for (final c in store.cards) if (c.bill.toPay == i.amount) c];
    final c = words
        ? owed.firstOrNull ?? named.firstOrNull ?? (store.cards.length == 1 ? store.cards.first : null)
        : owed.where(named.contains).firstOrNull;
    if (c == null) return false;
    i
      ..plan = RowPlan.card
      ..cardId = c.card.id
      ..reason = AppStrings.rowCard(c.card.name);
    return true;
  }

  /// The other side of the same money, in a statement of another account.
  bool _ownTransfer(StatementItem i) {
    for (final r in store.statementRows) {
      if (r.amount == -i.line.amount &&
          daysBetween(r.date, i.line.date).abs() <= 1 &&
          !_back.hasMatch(i.line.text) &&
          _take('other${r.id}')) {
        return true;
      }
    }
    return false;
  }

  /// What the user chose for the same name before, or what its words say.
  Category? _guess(StatementItem i) {
    final kind = i.into ? EntryKind.income : EntryKind.expense;
    final key = i.name.toLowerCase();
    for (final r in store.statementRows.reversed) {
      if (r.entryId == null || Merchant.key(r.narration) != key) continue;
      final e = store.entries.where((e) => e.id == r.entryId).firstOrNull;
      final c = e == null ? null : store.category(e.categoryId);
      if (c != null && c.kind == kind) return c;
    }
    if (i.into) {
      final salary = _salary.hasMatch(i.line.text);
      return store
              .categoriesOf(kind)
              .where((c) => c.locked && c.icon == (salary ? 'salary' : 'oneTime'))
              .firstOrNull ??
          store.categoriesOf(kind).firstOrNull;
    }
    return _parser.categoryFor(i.line.text.replaceAll(RegExp(r'[^A-Za-z ]+'), ' '), kind) ??
        store.categoriesOf(kind).firstOrNull;
  }
}

extension StatementAdvice on StatementFile {
  /// What the user should know before trusting the lines.
  String get advice => !hasBalance
      ? AppStrings.noBalance
      : checked
          ? AppStrings.addsUp(Fmt.day(lines.first.date), Fmt.day(lines.last.date))
          : AppStrings.notAddsUp(unsure + unread);
}
